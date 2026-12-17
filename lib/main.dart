import 'dart:async';
import 'dart:developer';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/firebase_options.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/repositories/auth_repository.dart';
import 'package:tattoo/repositories/course_repository.dart';
import 'package:tattoo/repositories/language_repository.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/router/app_router.dart';
import 'package:tattoo/screens/main/course_table/course_table_export.dart';
import 'package:tattoo/screens/main/profile/preference_providers.dart';
import 'package:tattoo/services/course_widget_platform.dart';
import 'package:tattoo/services/demo_mode.dart';
import 'package:tattoo/services/firebase_service.dart';
import 'package:tattoo/services/update_service.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/network_error.dart';

enum ErrorType {
  flutter,
  async,
  unknown,
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Noto Sans TC'], license);
  });

  // TODO: Remove orientation restriction after responsive layouts are complete.
  await SystemChrome.setPreferredOrientations([
    .portraitUp,
  ]);

  if (useFirebase) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      log(e.toString(), name: 'Firebase Initialization');
    }
  }

  final startupPortalLogin = Completer<bool>();
  final container = ProviderContainer(
    overrides: [
      startupPortalLoginProvider.overrideWithValue(startupPortalLogin.future),
    ],
  );
  final pendingWidgetRoute = await container
      .read(courseWidgetPlatformProvider)
      .takePendingRoute();
  container.read(pendingAppRouteProvider.notifier).set(pendingWidgetRoute);

  void showErrorDialog(
    Object error, {
    ErrorType type = .unknown,
    StackTrace? stackTrace,
  }) {
    final rootContext = rootNavigatorKey.currentContext;
    if (rootContext == null) return;
    final errorMessage = error.toString();
    final copyText = [
      errorMessage,
      if (stackTrace != null) stackTrace.toString(),
    ].join('\n');
    final errorTitle = switch (type) {
      .flutter => t.errors.flutterError.spaced,
      .async => t.errors.asyncError,
      .unknown => t.errors.occurred,
    };

    showDialog(
      context: rootContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(errorTitle),
        // TODO: Remove technical details from user-facing error messages
        content: SelectableText(errorMessage),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: copyText));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              rootScaffoldMessengerKey.currentState?.showSnackBar(
                SnackBar(content: Text(t.general.copied)),
              );
            },
            child: Text(t.general.copy),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t.general.ok),
          ),
        ],
      ),
    );
  }

  void showErrorSnackBar(Object error) {
    final message = isNetworkError(error)
        ? t.errors.networkError
        : t.errors.unexpected;

    rootScaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  Future<bool> shouldShowErrorDialog() async {
    try {
      return await container
          .read(preferencesRepositoryProvider)
          .get(.showErrorDialog);
    } catch (e) {
      log('Failed to resolve error display preference: $e');
      return PrefKey.showErrorDialog.defaultValue;
    }
  }

  Future<void> handleUncaughtError(
    Object error, {
    ErrorType type = .unknown,
    StackTrace? stackTrace,
  }) async {
    final showDialog = await shouldShowErrorDialog();

    if (showDialog) {
      showErrorDialog(error, type: type, stackTrace: stackTrace);
    } else {
      showErrorSnackBar(error);
    }
  }

  // Network failures are expected when the device cannot reach an external
  // service and should not be reported as Crashlytics fatal errors.
  FlutterError.onError = (details) {
    if (shouldReportToCrashlytics(details.exception)) {
      firebaseService.crashlytics?.recordFlutterFatalError(details);
    }
    FlutterError.dumpErrorToConsole(details);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleUncaughtError(
        details.exception,
        type: .flutter,
        stackTrace: details.stack,
      );
    });
  };

  // Pass unexpected uncaught asynchronous errors to Crashlytics.
  PlatformDispatcher.instance.onError = (error, stack) {
    if (shouldReportToCrashlytics(error)) {
      firebaseService.crashlytics?.recordError(error, stack, fatal: true);
    }
    log('Uncaught asynchronous error: $error', stackTrace: stack);
    handleUncaughtError(error, type: .async, stackTrace: stack);
    return true;
  };

  firebaseService.analytics?.logAppOpen();

  // Restore the platform language selection before mounting the app.
  await container.read(languageRepositoryProvider).restore();

  // Load local Remote Config values and preference defaults without fetching.
  final preferencesRepository = container.read(preferencesRepositoryProvider);
  await preferencesRepository.init();

  // Check cached update config before any background fetch can activate values.
  await UpdateService.init(container);

  final database = container.read(databaseProvider);
  var user = await database.select(database.users).getSingleOrNull();
  var hadStoredLogin = false;
  if (user == null) {
    final restoration = await container
        .read(authRepositoryProvider)
        .restoreSession();
    user = restoration.user;
    hadStoredLogin = restoration.hadStoredLogin;
  }
  if (user != null) {
    // Restore demo mode if the stored user is the demo account
    if (user.studentId == demoUsername) {
      container.read(isDemoProvider.notifier).set(true);
    }
    // Idempotent: restoreSession's login already created the session.
    container.read(sessionProvider.notifier).create();
  }
  // Prewarm the dependency graph before widgets subscribe. Riverpod cannot
  // invalidate its root scope while Flutter is mounting the initial frame.
  container.read(courseRepositoryProvider);
  final landingLocation = await resolveLandingLocation(
    preferencesRepository,
  );
  final authenticatedInitialLocation = user == null
      ? landingLocation
      : container.read(pendingAppRouteProvider) ?? landingLocation;
  final initialLocation = switch ((user, hadStoredLogin)) {
    (final User _, _) => authenticatedInitialLocation,
    (null, true) => AppRoutes.login,
    (null, false) => AppRoutes.intro,
  };
  final router = createAppRouter(
    initialLocation: initialLocation,
    landingLocation: authenticatedInitialLocation,
    container: container,
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: TranslationProvider(
        child: MyApp(router: router),
      ),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    unawaited(firebaseService.startBackgroundUpdates());
    var passwordExpired = false;
    try {
      // restoreSession already logged in if it returned a user.
      if (user != null &&
          user.studentId != demoUsername &&
          !hadStoredLogin &&
          container.read(sessionProvider)) {
        passwordExpired = await container
            .read(authRepositoryProvider)
            .refreshPortalSession();
      }
    } catch (error, stackTrace) {
      log(
        'Startup portal login ended with ${error.runtimeType}',
        name: 'AuthRepository',
        stackTrace: stackTrace,
      );
    } finally {
      startupPortalLogin.complete(passwordExpired);
    }
    if (!passwordExpired ||
        !container.read(sessionProvider) ||
        router.state.matchedLocation == AppRoutes.changePassword) {
      return;
    }

    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger.clearSnackBars();
    final snackbar = messenger.showSnackBar(
      SnackBar(
        content: Text(t.profile.passwordExpiry.expired),
        action: SnackBarAction(
          label: t.profile.passwordExpiry.action,
          onPressed: () {
            if (container.read(sessionProvider)) {
              router.push(AppRoutes.changePassword);
            }
          },
        ),
      ),
    );
    final subscription = container.listen(sessionProvider, (_, signedIn) {
      if (!signedIn) messenger.clearSnackBars();
    });
    unawaited(snackbar.closed.then((_) => subscription.close()));
  });
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key, required this.router});

  final GoRouter router;

  static const themeColor = Color(0xFF4B709B);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lightColorScheme = ColorScheme.fromSeed(seedColor: themeColor);
    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: themeColor,
      brightness: .dark,
    );
    return MaterialApp.router(
      title: t.general.appTitle,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: lightColorScheme,
        bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: lightColorScheme.surfaceContainerLowest,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: darkColorScheme,
        bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: darkColorScheme.surfaceContainerLowest,
        ),
      ),
      themeMode: switch (ref.pref(PrefKey.themeMode)) {
        'light' => .light,
        'dark' => .dark,
        _ => .system,
      },
      builder: (context, child) {
        // TODO: Remove after dependencies stop importing Flutter's design libraries.
        // ignore: deprecated_member_use
        final content = MaterialUiCompatibilityBridge(child: child!);
        if (!kIsWeb && defaultTargetPlatform == .android) {
          return CourseWidgetRenderHost(
            lightColorScheme: lightColorScheme,
            darkColorScheme: darkColorScheme,
            child: content,
          );
        }
        return content;
      },
      routerConfig: router,
    );
  }
}
