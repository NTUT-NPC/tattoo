import 'dart:async';
import 'dart:convert' show jsonDecode;
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod/riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/models/login_exception.dart';
import 'package:tattoo/services/campus_wifi/ntut8021x_auto_reprovision.dart';
import 'package:tattoo/services/course_widget_sync.dart';
import 'package:tattoo/services/demo_mode.dart';
import 'package:tattoo/services/portal/portal_service.dart';
import 'package:tattoo/services/student_query/student_query_service.dart';
import 'package:tattoo/utils/http.dart';

/// Thrown when the avatar image exceeds [AuthRepository.maxAvatarSize].
class AvatarTooLargeException implements Exception {
  final int size;
  final int limit;

  AvatarTooLargeException({required this.size, required this.limit});

  @override
  String toString() =>
      'AvatarTooLargeException: '
      'Image size ${size ~/ 1024 ~/ 1024} MB exceeds '
      'limit of ${limit ~/ 1024 ~/ 1024} MB.';
}

/// Internal signal used by [AuthRepository._reauthenticate] to indicate that
/// re-authentication failed due to missing or rejected credentials.
/// The session is already destroyed before this is thrown.
class _AuthFailedException implements Exception {
  const _AuthFailedException();
}

const _secureStorage = FlutterSecureStorage();

void _logCampusWifi(String message) {
  log(message, name: 'CampusWifi');
  debugPrint('[CampusWifi] $message');
}

/// Whether the user has an active authenticated session.
///
/// `true` after login, `false` after logout or auth failure. The router guard
/// watches this to redirect unauthenticated users to the login screen.
/// Session-scoped providers `ref.watch(sessionProvider)` to be recreated with
/// fresh state when the session ends.
class SessionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void create() => state = true;

  void destroy([LoginException? exception]) {
    ref.read(loginExceptionProvider.notifier).set(exception);
    ref.read(isDemoProvider.notifier).set(false);
    state = false;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, bool>(
  SessionNotifier.new,
);

/// Holds the [LoginException] that caused the most recent session destruction,
/// or `null` for voluntary logout.
///
/// Read once by the login screen to show a contextual message, then cleared.
class LoginExceptionNotifier extends Notifier<LoginException?> {
  @override
  LoginException? build() => null;

  void set(LoginException? exception) => state = exception;
}

final loginExceptionProvider =
    NotifierProvider<LoginExceptionNotifier, LoginException?>(
      LoginExceptionNotifier.new,
    );

/// Whether the startup Portal login detected an expired password.
final startupPortalLoginProvider = Provider<Future<bool>>(
  (ref) => Future.value(false),
);

/// Provides the [AuthRepository] instance.
final Provider<AuthRepository> authRepositoryProvider = Provider((ref) {
  return AuthRepository(
    portalService: ref.watch(portalServiceProvider),
    studentQueryService: ref.watch(studentQueryServiceProvider),
    database: ref.watch(databaseProvider),
    secureStorage: _secureStorage,
    isDemo: ref.watch(isDemoProvider),
    clearCourseWidget: () =>
        ref.read(courseWidgetSyncControllerProvider).stopAndClear(),
    onSessionCreated: () {
      ref.read(sessionProvider.notifier).create();
    },
    onSessionDestroyed: ([exception]) {
      ref.read(sessionProvider.notifier).destroy(exception);
    },
    onCredentialsUpdated:
        ({
          required username,
          required password,
          previousUsername,
          previousPassword,
        }) async {
          await ref
              .read(ntut8021xAutoReprovisionProvider)
              .reprovisionIfEnabled(
                identity: username,
                password: password,
                previousIdentity: previousUsername,
                previousPassword: previousPassword,
              );
        },
  );
});

/// Manages user authentication and profile data.
///
/// ```dart
/// final auth = ref.watch(authRepositoryProvider);
///
/// // Login
/// final user = await auth.login('111360109', 'password');
///
/// // Observe user profile (auto-refreshes when stale)
/// final stream = auth.watchUser();
///
/// // Force refresh (for pull-to-refresh)
/// await auth.refreshUser();
/// ```
class AuthRepository {
  final PortalService _portalService;
  final StudentQueryService _studentQueryService;
  final AppDatabase _database;
  final FlutterSecureStorage _secureStorage;
  final bool _isDemo;
  final void Function() _onSessionCreated;
  final Future<void> Function() _clearCourseWidget;
  final void Function([LoginException?]) _onSessionDestroyed;
  final Future<void> Function({
    required String username,
    required String password,
    String? previousUsername,
    String? previousPassword,
  })?
  _onCredentialsUpdated;

  final _ssoCache = <PortalServiceCode>{};
  final _ssoInFlight = <PortalServiceCode, Completer<void>>{};
  Future<UserDto>? _reauthenticateInFlight;
  final _userRefreshes = <int, Future<void>>{};

  static const _usernameKey = 'username';
  static const _passwordKey = 'password';
  static const _legacyUserDataKey = 'UserDataJsonKey';

  /// Upper bound for the startup login in [restoreSession], which runs before
  /// the first frame. NTUT requests have no Dio-level timeout, so without this
  /// a black-holed connection would hold the app on the splash screen.
  static const _restoreLoginTimeout = Duration(seconds: 20);

  AuthRepository({
    required this._portalService,
    required this._studentQueryService,
    required this._database,
    required this._secureStorage,
    required this._isDemo,
    required this._clearCourseWidget,
    required this._onSessionCreated,
    required this._onSessionDestroyed,
    this._onCredentialsUpdated,
  });

  /// Restores a session when the database no longer contains a user row.
  ///
  /// Secure credentials take precedence over legacy old TAT credentials.
  /// `hadStoredLogin` remains true when stored data is unusable or cannot be
  /// verified because of a transient failure, allowing startup to skip the
  /// intro.
  ///
  /// Never throws and never blocks longer than [_restoreLoginTimeout]: this
  /// runs before `runApp`, so a storage failure, a malformed portal response,
  /// or a stalled connection must degrade to "open the login screen" instead
  /// of leaving the app without any UI.
  Future<({User? user, bool hadStoredLogin})> restoreSession() async {
    var hadStoredLogin = false;
    String? username;
    String? password;

    try {
      final secureUsername = await _secureStorage.read(key: _usernameKey);
      final securePassword = await _secureStorage.read(key: _passwordKey);
      if (secureUsername != null || securePassword != null) {
        hadStoredLogin = true;
        if (secureUsername?.isNotEmpty == true &&
            securePassword?.isNotEmpty == true) {
          username = secureUsername;
          password = securePassword;
        } else {
          await _clearSecureCredentials();
        }
      }
    } catch (error) {
      log('Failed to read stored credentials: $error', name: 'AuthRepository');
    }

    if (username == null || password == null) {
      try {
        final preferences = await SharedPreferences.getInstance();
        final legacyUserData = preferences.get(_legacyUserDataKey);
        if (legacyUserData != null) {
          hadStoredLogin = true;
          try {
            final decoded = switch (legacyUserData) {
              final String value => jsonDecode(value),
              _ => null,
            };
            if (decoded
                case {
                  'account': final String account,
                  'password': final String legacyPassword,
                }
                when account.isNotEmpty && legacyPassword.isNotEmpty) {
              username = account;
              password = legacyPassword;
            } else {
              await _clearLegacyCredentials(preferences);
            }
          } on FormatException {
            await _clearLegacyCredentials(preferences);
          }
        }
      } catch (error) {
        log(
          'Failed to read legacy credentials: $error',
          name: 'AuthRepository',
        );
      }
    }

    if (username == null || password == null) {
      if (hadStoredLogin) {
        _onSessionDestroyed(const LoginException(.credentialsMissing));
      }
      return (user: null, hadStoredLogin: hadStoredLogin);
    }

    try {
      final user = await login(
        username,
        password,
      ).timeout(_restoreLoginTimeout);
      return (user: user, hadStoredLogin: true);
    } on LoginException catch (exception) {
      if (exception.failure != .passwordExpired) {
        await _clearCredentials();
        _onSessionDestroyed(exception);
      }
      return (user: null, hadStoredLogin: true);
    } catch (error) {
      // Everything else is treated as transient — a network failure, a stalled
      // connection, or a captive portal answering `login.do` with HTML that
      // fails to parse. Keep the credentials and let the user retry from the
      // login screen rather than aborting startup.
      log('Failed to restore session: $error', name: 'AuthRepository');
      return (user: null, hadStoredLogin: true);
    }
  }

  /// Authenticates with NTUT Portal and saves the user profile.
  ///
  /// Throws [LoginException] if login is rejected (wrong credentials, account
  /// locked, password expired, etc.). Throws [DioException] on network failure.
  /// On success, credentials are stored securely for auto-login.
  Future<User> login(String username, String password) async {
    final isDemo = isDemoCredentials(username, password);
    final ({String username, String password})? previousCredentials = isDemo
        ? null
        : await getStoredCredentials();

    final UserDto userDto;
    if (isDemo) {
      if (isDemoPasswordExpired(username, password)) {
        throw const LoginException(LoginFailure.passwordExpired);
      }
      // Demo mode: skip real portal, use hardcoded data
      userDto = (
        name: '王大同',
        avatarFilename: null,
        email: 't$demoUsername@ntut.edu.tw',
        passwordExpiresInDays: null,
      );
    } else {
      userDto = await _portalService.login(username, password);
    }

    // Save credentials for auto-login.
    //
    // Demo mode deliberately skips secure storage: demo sessions persist
    // across restarts via the DB user row instead:
    // - main.dart restores isDemoProvider by matching studentId == demoUsername
    // - _reauthenticate() falls back to the demo username when secure
    //   storage is empty and _isDemo is true (mock ignores password)
    if (!isDemo) {
      await _secureStorage.write(key: _usernameKey, value: username);
      await _secureStorage.write(key: _passwordKey, value: password);
      // Secure storage now holds the credentials, so old TAT's plaintext copy
      // is redundant. Demo logins keep it: they store nothing, and dropping it
      // would strand a returning user's only migratable credentials.
      await _clearLegacyCredentials();
    }
    final user = await _database.transaction(() async {
      await _database.delete(_database.users).go();
      return _database
          .into(_database.users)
          .insertReturning(
            UsersCompanion.insert(
              studentId: username,
              nameZh: userDto.name ?? '',
              avatarFilename: userDto.avatarFilename ?? '',
              email: userDto.email ?? '',
              passwordExpiresInDays: Value(userDto.passwordExpiresInDays),
            ),
          );
    });

    // Register the refresh before screens can start watching the new user.
    unawaited(
      _refreshUserOnce(user, reusePortalSession: true).catchError(
        (Object error, StackTrace stackTrace) {
          log(
            'Failed to refresh student profile after login',
            name: 'AuthRepository',
            error: error,
            stackTrace: stackTrace,
          );
        },
      ),
    );
    _onSessionCreated();
    if (!isDemo) {
      await _maybeRefreshNtut8021x(
        username: username,
        password: password,
        previousUsername: previousCredentials?.username,
        previousPassword: previousCredentials?.password,
      );
    }
    return user;
  }

  /// Logs out and clears all local user data and stored credentials.
  ///
  /// Widget, credential, and user-row cleanup failures propagate with the
  /// session still active, since a restart would otherwise expose or restore
  /// the account. Cookie and avatar cache cleanup is best-effort.
  Future<void> logout() async {
    await _clearCourseWidget();
    // Delete credentials before the user row so a failed persistent deletion
    // cannot leave legacy credentials able to recreate a completed logout.
    await _clearCredentials();
    await _database.deleteEverything();
    try {
      await cookieJar.deleteAll();
    } catch (error) {
      log('Failed to clear cookies on logout: $error', name: 'AuthRepository');
    }
    try {
      await _clearAvatarCache();
    } catch (error) {
      log(
        'Failed to clear avatar cache on logout: $error',
        name: 'AuthRepository',
      );
    }
    _ssoCache.clear();
    _ssoInFlight.clear();
    _onSessionDestroyed();
  }

  /// Executes [call] with automatic re-authentication on session expiry.
  ///
  /// If [sso] is provided, ensures SSO sessions are established for the
  /// listed services before calling [call]. SSO state is cached per service
  /// and only re-established when the portal session is refreshed.
  ///
  /// If [call] fails with a non-[DioException] error (indicating session
  /// expiry or auth failure), this method re-authenticates using stored
  /// credentials, re-establishes SSO sessions, and retries [call] once.
  /// Concurrent re-authentication attempts coalesce — only the first caller
  /// triggers the actual login; subsequent callers await the same result.
  ///
  /// On auth failure (missing or rejected credentials), destroys the session
  /// (triggering router guard redirect) and returns a never-completing future.
  /// Callers only need to handle [DioException] for network errors.
  Future<T> withAuth<T>(
    Future<T> Function() call, {
    List<PortalServiceCode> sso = const [],
  }) async {
    try {
      try {
        await _ensureSso(sso);
        return await call();
      } on DioException catch (e) {
        // Dio wraps all interceptor exceptions; unwrap SessionExpiredException
        // so the outer catch-all triggers re-authentication.
        if (e.error is SessionExpiredException) {
          Error.throwWithStackTrace(e.error!, e.stackTrace);
        }
        rethrow;
      }
    } on DioException {
      rethrow;
    } catch (_) {
      try {
        await _reauthenticate();
      } on _AuthFailedException {
        return Completer<T>().future;
      }

      await _ensureSso(sso);
      return await call();
    }
  }

  /// Prewarms the Portal session and reports whether to show the expiry notice.
  Future<bool> refreshPortalSession() async {
    final userBeforeLogin = await getLocalUser();
    final credentials = await getStoredCredentials();
    try {
      await _reauthenticate(
        propagatePasswordExpiry: true,
      ).timeout(const Duration(seconds: 10));
      return false;
    } on LoginException catch (e) {
      if (e.failure != .passwordExpired) rethrow;
      // The credentials or local user row can change while login is in flight.
      return userBeforeLogin != null &&
          userBeforeLogin.studentId ==
              (credentials?.username ?? (_isDemo ? demoUsername : null)) &&
          await getStoredCredentials() == credentials &&
          (await getLocalUser())?.id == userBeforeLogin.id;
    }
  }

  /// Re-authenticates using stored credentials, coalescing concurrent calls.
  ///
  /// An expired password still establishes the Portal session used for SSO.
  /// Pass [propagatePasswordExpiry] to receive the [LoginException] in that case.
  ///
  /// Throws [_AuthFailedException] if credentials are missing or rejected
  /// (session is already destroyed). Rethrows [DioException] on network
  /// failure.
  Future<void> _reauthenticate({bool propagatePasswordExpiry = false}) async {
    final login = _reauthenticateInFlight ??= _performReauthentication()
        .whenComplete(() {
          _reauthenticateInFlight = null;
        });
    try {
      await login;
    } on LoginException catch (e) {
      if (propagatePasswordExpiry || e.failure != .passwordExpired) rethrow;
    }
  }

  Future<UserDto> _performReauthentication() async {
    try {
      final userBeforeLogin = await getLocalUser();
      var username = await _secureStorage.read(key: _usernameKey);
      var password = await _secureStorage.read(key: _passwordKey);

      // Demo mode skips secure storage writes (see login()), so credentials
      // are expected to be absent here. Use the demo username; the mock
      // portal accepts any password.
      if (_isDemo && (username == null || password == null)) {
        username = demoUsername;
        password = '';
      }

      if (username == null || password == null) {
        _onSessionDestroyed(const LoginException(.credentialsMissing));
        throw const _AuthFailedException();
      }

      final userDto = await _portalService.login(username, password);
      _ssoCache.clear();
      _ssoInFlight.clear();
      if (userBeforeLogin case final user? when user.studentId == username) {
        final days = userDto.passwordExpiresInDays;
        final avatarFilename = userDto.avatarFilename;
        final email = userDto.email;
        // A manual login creates a new row, even for the same account.
        await (_database.update(_database.users)..where((u) {
              // An unchanged write would notify watchUser() and could retry a failed refresh.
              final fieldsChanged = Expression.or([
                u.passwordExpiresInDays.isNotExp(Variable<int>(days)),
                if (avatarFilename case final filename?)
                  u.avatarFilename.isNotValue(filename),
                if (email case final address?) u.email.isNotValue(address),
              ]);
              return u.id.equals(user.id) & fieldsChanged;
            }))
            .write(
              UsersCompanion(
                passwordExpiresInDays: Value(days),
                avatarFilename: Value.absentIfNull(avatarFilename),
                email: Value.absentIfNull(email),
              ),
            );
      }
      return userDto;
    } on LoginException catch (e) {
      if (e.failure == .passwordExpired) {
        _ssoCache.clear();
        _ssoInFlight.clear();
        rethrow;
      }
      await _clearCredentials();
      _onSessionDestroyed(e);
      throw const _AuthFailedException();
    }
  }

  /// Establishes SSO sessions for services not yet cached.
  ///
  /// Concurrent calls for the same target coalesce — only the first caller
  /// triggers the actual SSO request; subsequent callers await the same
  /// [Completer].
  Future<void> _ensureSso(List<PortalServiceCode> services) async {
    // `Future.wait`, not `Iterable.wait`: the latter reports failures as a
    // ParallelWaitError, which hides the [DioException] that tells [withAuth]
    // a network failure is not an expired session.
    await Future.wait([
      for (final service in services.where((s) => !_ssoCache.contains(s)))
        _sso(service),
    ]);
  }

  /// Establishes one SSO session, coalescing concurrent callers.
  Future<void> _sso(PortalServiceCode service) async {
    if (_ssoInFlight[service] case final existing?) return existing.future;

    final completer = Completer<void>();
    _ssoInFlight[service] = completer;
    try {
      await _portalService.sso(service.code);
      _ssoCache.add(service);
      completer.complete();
    } catch (error, stackTrace) {
      completer.completeError(error, stackTrace);
    } finally {
      if (identical(_ssoInFlight[service], completer)) {
        _ssoInFlight.remove(service);
      }
    }
    return completer.future;
  }

  /// Gets a browser-openable SSO URL for [serviceCode].
  ///
  /// Returns a URL containing an authorization code. Opening it in a system
  /// browser or any other HTTP client establishes an authenticated session for
  /// the target service without reusing this app's cookies.
  ///
  /// Uses [withAuth] to automatically re-authenticate if the portal session
  /// has expired.
  Future<Uri> getSsoUrl(String serviceCode) async {
    return withAuth(() => _portalService.getSsoUrl(serviceCode));
  }

  /// Returns the cached signed-in user without refreshing from the network.
  Future<User?> getLocalUser() {
    return _database.select(_database.users).getSingleOrNull();
  }

  /// Returns the stored portal credentials, or `null` if either value is missing.
  Future<({String username, String password})?> getStoredCredentials() async {
    final username = await _secureStorage.read(key: _usernameKey);
    final password = await _secureStorage.read(key: _passwordKey);
    if (username == null || password == null) return null;
    return (username: username, password: password);
  }

  /// Gets the current user with automatic cache refresh.
  /// Watches the current user with automatic background refresh.
  ///
  /// Emits `null` when not logged in. Emits stale data immediately, then
  /// triggers a background network fetch if stale.
  /// The stream re-emits automatically when the DB is updated.
  ///
  /// Network errors during background refresh are absorbed — the stream
  /// continues showing stale data rather than erroring.
  Stream<User?> watchUser() async* {
    const ttl = Duration(days: 3);

    await for (final user
        in _database.select(_database.users).watchSingleOrNull()) {
      yield user;
      if (user == null) continue;

      final age = switch (user.fetchedAt) {
        final t? => DateTime.now().difference(t),
        null => ttl,
      };
      if (age >= ttl) {
        try {
          await refreshUser();
        } catch (_) {
          // Absorb: stale data is shown via stream
        }
      }
    }
  }

  /// Refreshes login-level fields (avatar, email, password expiry) via Portal login,
  /// and academic data (profile, registrations) via the student query service.
  /// Joins any profile refresh already running for the current user.
  ///
  /// On missing or rejected credentials, destroys the session and returns a
  /// never-completing future (router guard handles redirect).
  Future<void> refreshUser() async {
    final user = await _database.select(_database.users).getSingleOrNull();
    if (user == null) {
      throw StateError('Cannot fetch user profile when not logged in');
    }
    await _refreshUserOnce(user, reusePortalSession: false);
  }

  Future<void> _refreshUserOnce(User user, {required bool reusePortalSession}) {
    return _userRefreshes.putIfAbsent(user.id, () async {
      try {
        if (!reusePortalSession) await _reauthenticate();
        await _refreshStudentProfile(user);
      } on _AuthFailedException {
        return Completer<void>().future;
      } finally {
        _userRefreshes.remove(user.id);
      }
    });
  }

  Future<void> _refreshStudentProfile(User user) async {
    final (profile, records) = await withAuth(
      () async {
        final profileFuture = _studentQueryService.getStudentProfile();
        final recordsFuture = _studentQueryService.getRegistrationRecords();
        return (profileFuture, recordsFuture).wait;
      },
      sso: [.studentQueryService],
    );

    await _database.transaction(() async {
      final updated =
          await (_database.update(
            _database.users,
          )..where((t) => t.id.equals(user.id))).write(
            UsersCompanion(
              nameZh: Value.absentIfNull(profile.chineseName),
              nameEn: Value.absentIfNull(profile.englishName),
              dateOfBirth: Value(profile.dateOfBirth),
              programZh: Value(profile.programZh),
              programEn: Value(profile.programEn),
              departmentZh: Value(profile.departmentZh),
              departmentEn: Value(profile.departmentEn),
              fetchedAt: Value(DateTime.now()),
            ),
          );
      if (updated == 0) return;

      for (final record in records) {
        if (record.semester.year == null || record.semester.term == null) {
          continue;
        }
        final semester = await _database.getOrCreateSemester(
          record.semester.year!,
          record.semester.term!,
        );
        await _database
            .into(_database.userSemesterSummaries)
            .insert(
              UserSemesterSummariesCompanion.insert(
                user: user.id,
                semester: semester.id,
                className: Value(record.className),
                enrollmentStatus: Value(record.enrollmentStatus),
                registered: Value(record.registered),
                graduated: Value(record.graduated),
              ),
              onConflict: DoUpdate(
                (old) => UserSemesterSummariesCompanion(
                  className: Value(record.className),
                  enrollmentStatus: Value(record.enrollmentStatus),
                  registered: Value(record.registered),
                  graduated: Value(record.graduated),
                ),
                target: [
                  _database.userSemesterSummaries.user,
                  _database.userSemesterSummaries.semester,
                ],
              ),
            );
      }
    });
  }

  /// Gets the current user's avatar image, with local caching.
  ///
  /// Returns a [File] pointing to the cached avatar. Use with `Image.file()`.
  /// Returns `null` if not logged in, user has no avatar, or network is
  /// unavailable and no cached file exists.
  Future<File?> getAvatar() async {
    final user = await _database.select(_database.users).getSingleOrNull();
    if (user == null || user.avatarFilename.isEmpty) {
      return null;
    }

    final filename = user.avatarFilename;
    final cacheDir = await getApplicationCacheDirectory();
    final file = File('${cacheDir.path}/avatars/$filename');

    if (await file.exists()) {
      return file;
    }

    try {
      final bytes = await withAuth(() => _portalService.getAvatar(filename));

      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
      if (!await _isDecodableImage(bytes)) {
        await file.delete();
        return null;
      }
      return file;
    } on DioException {
      return null;
    }
  }

  /// Maximum avatar file size (20 MB), matching NTUT's client-defined limit.
  static const maxAvatarSize = 20 * 1024 * 1024;

  /// Uploads a new avatar image, replacing the current one.
  ///
  /// Preprocesses the image before upload: converts to JPEG, normalizes
  /// EXIF orientation, and compresses. See [_preprocessAvatar].
  ///
  /// Updates the stored avatar filename in the database and clears the
  /// local avatar cache so the next [getAvatar] call fetches the new image.
  ///
  /// Throws [AvatarTooLargeException] if processed image exceeds [maxAvatarSize].
  /// Throws [FormatException] if the image cannot be decoded.
  Future<void> uploadAvatar(Uint8List imageBytes) async {
    final user = await _database.select(_database.users).getSingleOrNull();
    if (user == null) {
      throw StateError('Cannot upload avatar when not logged in');
    }

    imageBytes = await _preprocessAvatar(imageBytes);

    if (imageBytes.length > maxAvatarSize) {
      throw AvatarTooLargeException(
        size: imageBytes.length,
        limit: maxAvatarSize,
      );
    }

    final newFilename = await withAuth(
      () => _portalService.uploadAvatar(imageBytes, user.avatarFilename),
    );

    await (_database.update(_database.users)
          ..where((u) => u.id.equals(user.id)))
        .write(UsersCompanion(avatarFilename: Value(newFilename)));

    await _clearAvatarCache();
  }

  /// Changes the user's NTUT Portal password.
  ///
  /// Pass [loginUsername] when starting from the sign-in screen. Otherwise
  /// the cached user identifies the account and keeps the existing session.
  Future<void> changePassword(
    String currentPassword,
    String newPassword, {
    String? loginUsername,
  }) async {
    final user = loginUsername == null ? await getLocalUser() : null;
    final username = user?.studentId ?? loginUsername;
    if (username == null || username.isEmpty) {
      throw StateError('Missing account for password change');
    }

    if (isDemoCredentials(username, currentPassword)) {
      if (user == null) await login(username, newPassword);
      return;
    }

    try {
      await _portalService.login(username, currentPassword);
    } on LoginException catch (e) {
      // The expiry response still establishes the session used by passwordMdy.
      if (e.failure != .passwordExpired) rethrow;
    }

    // The server may have changed the password even if the response is lost
    // or malformed. Send this request once, outside withAuth's retry path.
    await _portalService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    if (user == null) {
      try {
        await login(username, newPassword);
      } catch (error) {
        log(
          'Sign-in after password change failed (${error.runtimeType})',
          name: 'AuthRepository',
        );
      }
      return;
    }

    await _secureStorage.write(key: _passwordKey, value: newPassword);
    await _maybeRefreshNtut8021x(
      username: username,
      password: newPassword,
      previousUsername: username,
      previousPassword: currentPassword,
    );
    // A transient refresh failure does not undo the successful change.
    try {
      final userDto = await _portalService.login(username, newPassword);
      await (_database.update(
        _database.users,
      )..where((u) => u.id.equals(user.id))).write(
        UsersCompanion(
          passwordExpiresInDays: Value(userDto.passwordExpiresInDays),
        ),
      );
    } catch (_) {}
  }

  /// Watches the user's active registration (where enrollment status is "在學").
  ///
  /// Emits the most recent semester where the user is actively enrolled,
  /// or `null` if no active registration exists. Automatically re-emits
  /// when the underlying data changes (e.g., after [refreshUser] populates
  /// registration data or after cache clear).
  Stream<UserRegistration?> watchActiveRegistration() {
    return (_database.select(_database.userRegistrations)
          ..where(
            (r) => r.enrollmentStatus.equalsValue(.learning),
          )
          ..orderBy([
            (r) => OrderingTerm.desc(r.year),
            (r) => OrderingTerm.desc(r.term),
          ])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Converts the image to JPEG, normalizes EXIF orientation, and compresses.
  ///
  /// Throws [FormatException] if the image cannot be decoded.
  static Future<Uint8List> _preprocessAvatar(Uint8List bytes) async {
    try {
      final result = await FlutterImageCompress.compressWithList(
        bytes,
        format: .jpeg,
        quality: 85,
        minWidth: 1200,
        minHeight: 1200,
      );
      return result;
    } catch (_) {
      throw const FormatException('Invalid image data');
    }
  }

  // Source - https://stackoverflow.com/a/76074236
  // License - CC BY-SA 4.0
  static Future<bool> _isDecodableImage(Uint8List bytes) async {
    Codec? codec;
    FrameInfo? frameInfo;
    try {
      codec = await instantiateImageCodec(bytes, targetWidth: 32);
      frameInfo = await codec.getNextFrame();
      return frameInfo.image.width > 0;
    } catch (_) {
      return false;
    } finally {
      frameInfo?.image.dispose();
      codec?.dispose();
    }
  }

  /// Clears stored login credentials from secure and legacy storage.
  Future<void> _clearCredentials() async {
    // Delete the plaintext source first. If persistent deletion fails, keep the
    // secure pair intact and do not acknowledge credential cleanup.
    await _clearLegacyCredentials();
    await _clearSecureCredentials();
  }

  Future<void> _clearSecureCredentials() async {
    await _secureStorage.delete(key: _usernameKey);
    await _secureStorage.delete(key: _passwordKey);
  }

  /// Removes old TAT's plaintext credential payload.
  Future<void> _clearLegacyCredentials([SharedPreferences? preferences]) async {
    final storage = preferences ?? await SharedPreferences.getInstance();
    final removed = await storage.remove(_legacyUserDataKey);
    if (!removed) {
      throw StateError('Failed to clear legacy credentials');
    }
  }

  /// Clears cached avatar files.
  Future<void> _clearAvatarCache() async {
    final cacheDir = await getApplicationCacheDirectory();
    final avatarDir = Directory('${cacheDir.path}/avatars');
    if (await avatarDir.exists()) {
      await avatarDir.delete(recursive: true);
    }
  }

  Future<void> _maybeRefreshNtut8021x({
    required String username,
    required String password,
    String? previousUsername,
    String? previousPassword,
  }) async {
    _logCampusWifi(
      'Credential update detected for NTUT-802.1X refresh; '
      'hasPreviousCredentials=${previousUsername != null && previousPassword != null}',
    );
    try {
      await _onCredentialsUpdated?.call(
        username: username,
        password: password,
        previousUsername: previousUsername,
        previousPassword: previousPassword,
      );
      _logCampusWifi('Credential-triggered NTUT-802.1X refresh completed');
    } catch (_) {
      // Wi-Fi suggestion refresh is best-effort and must not block auth flows.
      _logCampusWifi('Credential-triggered NTUT-802.1X refresh failed');
    }
  }
}
