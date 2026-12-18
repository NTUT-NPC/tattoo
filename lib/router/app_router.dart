import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tattoo/repositories/auth_repository.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/router/app_links.dart';
import 'package:tattoo/router/deep_link_handler.dart';
import 'package:tattoo/router/screen_tracking.dart';
import 'package:tattoo/screens/main/calendar/calendar_screen.dart';
import 'package:tattoo/screens/main/course_table/course_table_screen.dart';
import 'package:tattoo/screens/main/home/home_screen.dart';
import 'package:tattoo/screens/main/home/student_union_screen.dart';
import 'package:tattoo/screens/main/home_screen.dart';
import 'package:tattoo/screens/main/map/campus_map_screen.dart';
import 'package:tattoo/screens/main/portal/portal_screen.dart';
import 'package:tattoo/screens/main/profile/about_screen.dart';
import 'package:tattoo/screens/main/profile/ntut_wifi_screen.dart';
import 'package:tattoo/screens/main/profile/preference_detail_screen.dart';
import 'package:tattoo/screens/main/profile/preferences_screen.dart';
import 'package:tattoo/screens/main/profile/profile_screen.dart';
import 'package:tattoo/screens/main/profile/regedit_screen.dart';
import 'package:tattoo/screens/main/scanner/scanner_screen.dart';
import 'package:tattoo/screens/main/score/score_screen.dart';
import 'package:tattoo/screens/update_screen.dart';
import 'package:tattoo/screens/welcome/change_password_screen.dart';
import 'package:tattoo/screens/welcome/intro_screen.dart';
import 'package:tattoo/screens/welcome/login_screen.dart';
import 'package:tattoo/screens/whats_new_screen.dart';
import 'package:tattoo/services/firebase_service.dart';
import 'package:tattoo/services/update_service.dart';
import 'package:tattoo/shells/animated_shell_container.dart';
import 'package:tattoo/shells/centered_max_width_frame.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

abstract class AppRoutes {
  static const home = '/';
  static const courseTable = '/course-table';
  static const score = '/score';
  static const portal = '/portal';
  static const calendar = '/calendar';
  static const campusMap = AppLinks.campusMapPath;
  static const profile = '/profile';
  static const preferences = '/preferences';
  static const language = '/preferences/language';
  static const themeMode = '/preferences/theme';
  static const intro = '/intro';
  static const login = '/login';
  static const about = '/about';
  static const scanner = '/scanner';
  static const ntutWifi = '/ntut-8021x';
  static const regedit = '/regedit';
  static const changePassword = '/change-password';
  static const update = '/update';
  static const whatsNew = '/whats-new';
  static const studentUnion = '/student-union';

  /// Builds a map location that searches a classroom name or number on opening.
  ///
  /// For example, `context.push(AppRoutes.campusMapForRoom('A1T101'))` locates
  /// the room immediately if the query has a unique complete match.
  static String campusMapForRoom(String classroom) => Uri(
    path: campusMap,
    queryParameters: {'room': classroom},
  ).toString();
}

/// Holds the one internal widget destination until an auth gate can consume it.
class PendingAppRouteNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? route) {
    if (route == AppRoutes.courseTable) state = route;
  }

  String? take() {
    final route = state;
    state = null;
    return route;
  }
}

final pendingAppRouteProvider =
    NotifierProvider<PendingAppRouteNotifier, String?>(
      PendingAppRouteNotifier.new,
    );

/// Resolves the landing route used after authentication.
///
/// Falls back to home if preferences cannot be read so a storage failure does
/// not block app startup or a successful login.
Future<String> resolveLandingLocation(
  PreferencesRepository preferencesRepository,
) async {
  try {
    final startWithCourseTable = await preferencesRepository.get(
      PrefKey.startWithCourseTable,
    );
    return switch (startWithCourseTable) {
      true => AppRoutes.courseTable,
      false => AppRoutes.home,
    };
  } catch (error) {
    debugPrint('Failed to resolve authenticated landing preference: $error');
    return AppRoutes.home;
  }
}

Widget _framed(Widget child) => CenteredMaxWidthFrame(child: child);

/// Bridges [sessionProvider] to a [Listenable] for [GoRouter.refreshListenable].
class _SessionRefreshListenable extends ChangeNotifier {
  _SessionRefreshListenable(ProviderContainer container) {
    container.listen(sessionProvider, (_, _) => notifyListeners());
  }
}

/// Routes that don't require authentication.
const _publicRoutes = {
  AppRoutes.intro,
  AppRoutes.login,
  AppRoutes.about,
  AppRoutes.whatsNew,
  AppRoutes.changePassword,
  AppRoutes.update,
};

/// Creates a configured [GoRouter] starting at [initialLocation].
///
/// Watches [sessionProvider] via
/// [GoRouter.new]'s `refreshListenable`. Redirects to
/// [AppRoutes.update] when a *forced* update is pending (highest
/// priority), and to [AppRoutes.login] when the session is inactive.
/// Optional updates are surfaced as a dismissible banner instead.
GoRouter createAppRouter({
  required String initialLocation,
  required String landingLocation,
  required ProviderContainer container,
}) {
  final deepLinks = DeepLinkHandler(paths: {AppRoutes.campusMap});
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: _SessionRefreshListenable(container),
    redirect: (context, state) {
      // Force-update gate: block all navigation when a forced update is pending.
      final updateConfig = container.read(updateConfigProvider);
      final isForcedUpdate = updateConfig?.isForcedUpdate == true;
      final hasSession = container.read(sessionProvider);
      switch (deepLinks.handle(
        state.uri,
        canOpen: hasSession && !isForcedUpdate,
      )) {
        case .accepted:
          return null;
        case .rejected:
          return AppRoutes.home;
        case .ignored:
        case .deferred:
          break;
      }
      if (isForcedUpdate) {
        if (state.matchedLocation == AppRoutes.update) return null;
        return AppRoutes.update;
      }

      if (deepLinks.pendingLocation case final link? when hasSession) {
        return link;
      }

      // Escape: forced update cleared remotely while user is on the gate screen.
      // Also kicks the user out if they manually navigated to the update screen
      // but no update is actually available.
      if (state.matchedLocation == AppRoutes.update && updateConfig == null) {
        if (!hasSession) return AppRoutes.intro;
        return container.read(pendingAppRouteProvider) ?? landingLocation;
      }

      // Auth gate: redirect unauthenticated users to login. An authenticated
      // internal destination is consumed only once its route is reached.
      if (hasSession) {
        final pendingRoute = container.read(pendingAppRouteProvider);
        if (pendingRoute == null) return null;
        if (state.matchedLocation == pendingRoute) {
          // Redirect runs while the widget tree builds, where modifying a
          // provider throws, so release the destination once this frame
          // settles. Repeat redirects before then are harmless: they resolve
          // to this same already-reached route.
          Future(() => container.read(pendingAppRouteProvider.notifier).take());
          return null;
        }
        return pendingRoute;
      }
      if (_publicRoutes.contains(state.matchedLocation)) return null;
      return AppRoutes.login;
    },
    routes: [
      GoRoute(
        path: AppRoutes.whatsNew,
        builder: (context, state) => _framed(const WhatsNewScreen()),
      ),
      GoRoute(
        path: AppRoutes.update,
        builder: (context, state) => const UpdateScreen(),
      ),
      GoRoute(
        path: AppRoutes.intro,
        builder: (context, state) => _framed(const IntroScreen()),
      ),
      GoRoute(
        path: AppRoutes.studentUnion,
        builder: (context, state) => _framed(const StudentUnionScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => _framed(const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        redirect: (context, state) =>
            container.read(sessionProvider) || state.extra is String
            ? null
            : AppRoutes.login,
        builder: (context, state) => _framed(
          ChangePasswordScreen(
            loginUsername: switch (state.extra) {
              final String username => username,
              _ => null,
            },
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => _framed(const AboutScreen()),
      ),
      GoRoute(
        path: AppRoutes.scanner,
        builder: (context, state) => const ScannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.regedit,
        builder: (context, state) => _framed(const RegeditScreen()),
      ),
      GoRoute(
        path: AppRoutes.preferences,
        builder: (context, state) => _framed(const PreferencesScreen()),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => _framed(
          const PreferenceDetailScreen(id: .language),
        ),
      ),
      GoRoute(
        path: AppRoutes.themeMode,
        builder: (context, state) => _framed(
          const PreferenceDetailScreen(id: .themeMode),
        ),
      ),
      GoRoute(
        path: AppRoutes.portal,
        builder: (context, state) => _framed(const PortalScreen()),
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (context, state) => _framed(const CalendarScreen()),
      ),
      GoRoute(
        path: AppRoutes.ntutWifi,
        builder: (context, state) => _framed(const NtutWifiScreen()),
      ),
      GoRoute(
        path: AppRoutes.campusMap,
        builder: (context, state) {
          final query = state.uri.queryParameters['room'];
          final space =
              state.uri.queryParameters[AppLinks.campusMapSpaceParameter];
          return CampusMapScreen(
            key: ValueKey((query, space)),
            initialQuery: query,
            initialSpace: space,
            onExit: () => context.go(AppRoutes.home),
          );
        },
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            HomeScreen(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) {
          return AnimatedShellContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) =>
                    NoTransitionPage(child: _framed(const MainHomeScreen())),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.courseTable,
                pageBuilder: (context, state) =>
                    NoTransitionPage(child: _framed(const CourseTableScreen())),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.score,
                pageBuilder: (context, state) =>
                    NoTransitionPage(child: _framed(const ScoreScreen())),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                pageBuilder: (context, state) =>
                    NoTransitionPage(child: _framed(const ProfileScreen())),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  if (firebaseService.analytics case final analytics?) {
    trackScreenViews(
      router,
      onScreenView: (screenName) {
        analytics
            .logScreenView(screenName: screenName)
            .catchError(
              (Object error) => debugPrint('Failed to log screen view: $error'),
              test: (Object error) => error is PlatformException,
            );
      },
    );
  }
  return router;
}
