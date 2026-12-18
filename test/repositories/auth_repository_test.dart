import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:tattoo/database/database.dart';
import 'package:tattoo/models/login_exception.dart';
import 'package:tattoo/repositories/auth_repository.dart';
import 'package:tattoo/services/portal/mock_portal_service.dart';
import 'package:tattoo/services/portal/portal_service.dart';
import 'package:tattoo/services/student_query/mock_student_query_service.dart';
import 'package:tattoo/utils/http.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthRepository', () {
    late Map<String, String> secureStorage;
    late AppDatabase database;
    late _RecordingPortalService portalService;
    late List<_CredentialRefreshCall> refreshCalls;
    late List<LoginException?> sessionDestructions;
    late AuthRepository repository;
    late int courseWidgetClearCalls;
    late Object? courseWidgetClearError;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      secureStorage = {};
      FlutterSecureStoragePlatform.instance = _InMemorySecureStoragePlatform(
        secureStorage,
      );
      database = AppDatabase(NativeDatabase.memory());
      portalService = _RecordingPortalService();
      refreshCalls = [];
      sessionDestructions = [];
      courseWidgetClearCalls = 0;
      courseWidgetClearError = null;
      repository = AuthRepository(
        portalService: portalService,
        studentQueryService: MockStudentQueryService(),
        database: database,
        secureStorage: const FlutterSecureStorage(),
        isDemo: false,
        clearCourseWidget: () async {
          courseWidgetClearCalls++;
          if (courseWidgetClearError case final error?) throw error;
        },
        onSessionCreated: _noop,
        onSessionDestroyed: ([exception]) => sessionDestructions.add(exception),
        onCredentialsUpdated:
            ({
              required username,
              required password,
              previousUsername,
              previousPassword,
            }) async {
              refreshCalls.add(
                (
                  username: username,
                  password: password,
                  previousUsername: previousUsername,
                  previousPassword: previousPassword,
                ),
              );
            },
      );
    });

    tearDown(() async {
      await database.close();
    });

    test(
      'login triggers NTUT-802.1X refresh with the previous credentials',
      () async {
        secureStorage['username'] = '111360109';
        secureStorage['password'] = 'old-password';

        await repository.login('111360109', 'new-password');

        expect(refreshCalls, [
          (
            username: '111360109',
            password: 'new-password',
            previousUsername: '111360109',
            previousPassword: 'old-password',
          ),
        ]);
      },
    );

    test(
      'changePassword triggers NTUT-802.1X refresh with the old password',
      () async {
        await repository.login('111360109', 'old-password');
        refreshCalls.clear();

        await repository.changePassword('old-password', 'new-password');

        expect(portalService.changePasswordCalls, [
          (currentPassword: 'old-password', newPassword: 'new-password'),
        ]);
        expect(refreshCalls, [
          (
            username: '111360109',
            password: 'new-password',
            previousUsername: '111360109',
            previousPassword: 'old-password',
          ),
        ]);
        expect(
          await repository.getStoredCredentials(),
          (username: '111360109', password: 'new-password'),
        );
        expect(
          portalService.loginCalls.last,
          (username: '111360109', password: 'new-password'),
        );
      },
    );

    test('login removes legacy plaintext credentials', () async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'UserDataJsonKey',
        '{"account":"111360109","password":"old-password","info":null}',
      );

      await repository.login('111360109', 'new-password');

      expect(preferences.containsKey('UserDataJsonKey'), isFalse);
    });

    test('logout clears the course widget before local data', () async {
      await repository.login('111360109', 'password');
      final error = StateError('course widget clear failed');
      courseWidgetClearError = error;

      await expectLater(repository.logout(), throwsA(same(error)));

      expect(courseWidgetClearCalls, 1);
      expect(
        await database.select(database.users).getSingleOrNull(),
        isNotNull,
      );
      expect(secureStorage['username'], '111360109');
      expect(secureStorage['password'], 'password');
    });

    test(
      'login refreshes the student profile using the fresh session',
      () async {
        final finishSso = Completer<void>();
        portalService.onSso = (_) => finishSso.future;
        portalService.loginResult = (
          name: 'Portal name',
          avatarFilename: null,
          email: null,
          passwordExpiresInDays: null,
        );

        final user = await repository.login('111360109', 'password');
        expect(user.nameZh, 'Portal name');
        expect(user.fetchedAt, isNull);
        expect(portalService.ssoCalls, [
          PortalServiceCode.studentQueryService.code,
        ]);

        final refresh = repository.refreshUser();
        await repository.getLocalUser();
        finishSso.complete();
        await refresh;

        final updated = await repository.getLocalUser();
        expect(updated?.nameZh, '王大同');
        expect(updated?.nameEn, 'Da-Tong Wang');
        expect(updated?.fetchedAt, isNotNull);
        expect(portalService.loginCalls, hasLength(1));
        expect(portalService.ssoCalls, [
          PortalServiceCode.studentQueryService.code,
        ]);
      },
    );

    test(
      'concurrent reauthentication shares a Dio error and keeps cached expiry',
      () async {
        portalService.loginResult = (
          name: null,
          avatarFilename: null,
          email: null,
          passwordExpiresInDays: 14,
        );
        await repository.login('111360109', 'password');
        portalService.loginCalls.clear();
        portalService.onLogin = (_, _) async {
          throw DioException.connectionError(
            requestOptions: RequestOptions(path: 'login.do'),
            reason: 'network unavailable',
          );
        };

        await Future.wait([
          expectLater(
            repository.refreshPortalSession(),
            throwsA(isA<DioException>()),
          ),
          expectLater(
            repository.refreshPortalSession(),
            throwsA(isA<DioException>()),
          ),
        ]);

        expect(portalService.loginCalls, hasLength(1));
        expect((await repository.getLocalUser())?.passwordExpiresInDays, 14);
      },
    );

    test('manual login propagates password expiry to the caller', () async {
      const expired = LoginException(.passwordExpired);
      portalService.onLogin = (_, _) async => throw expired;

      await expectLater(
        repository.login('111360109', 'password'),
        throwsA(same(expired)),
      );
      expect(await repository.getLocalUser(), isNull);
    });

    test(
      'keeps stored credentials when password expiry blocks restoration',
      () async {
        secureStorage.addAll({'username': '111360109', 'password': 'password'});
        portalService.onLogin = (_, _) async {
          throw const LoginException(.passwordExpired);
        };

        expect(await repository.restoreSession(), (
          user: null,
          hadStoredLogin: true,
        ));
        expect(secureStorage, {
          'username': '111360109',
          'password': 'password',
        });
        expect(sessionDestructions, isEmpty);
      },
    );

    group('withAuth SSO', () {
      setUp(() async {
        await repository.login('111360109', 'password');
        await database
            .select(database.users)
            .watchSingle()
            .firstWhere(
              (user) => user.fetchedAt != null,
            );
        portalService.ssoCalls.clear();
        portalService.loginCalls.clear();
      });

      test(
        'retries through SSO when Portal reports an expired password',
        () async {
          final cachedUser = await repository.getLocalUser();
          portalService.onLogin = (_, _) async {
            throw const LoginException(.passwordExpired);
          };
          var attempts = 0;

          expect(
            await repository.withAuth(() async {
              if (++attempts == 1) {
                throw const SessionExpiredException('SSO session expired');
              }
              return 'retried';
            }, sso: [.courseService]),
            'retried',
          );
          expect(attempts, 2);
          expect(portalService.ssoCalls, [
            PortalServiceCode.courseService.code,
            PortalServiceCode.courseService.code,
          ]);
          expect(await repository.getLocalUser(), cachedUser);
          expect(secureStorage, {
            'username': '111360109',
            'password': 'password',
          });
          expect(sessionDestructions, isEmpty);
        },
      );

      test('startup prewarm reports an expired Portal password', () async {
        portalService.onLogin = (_, _) async {
          throw const LoginException(.passwordExpired);
        };

        expect(await repository.refreshPortalSession(), isTrue);
        expect(sessionDestructions, isEmpty);
      });

      test(
        'profile refresh continues through SSO after password expiry',
        () async {
          portalService.onLogin = (_, _) async {
            throw const LoginException(.passwordExpired);
          };

          await repository.refreshUser();

          expect(portalService.ssoCalls, [
            PortalServiceCode.studentQueryService.code,
          ]);
          expect(sessionDestructions, isEmpty);
        },
      );

      test('startup prewarm ignores expiry for replaced credentials', () async {
        portalService.onLogin = (_, _) async {
          secureStorage['password'] = 'new-password';
          throw const LoginException(.passwordExpired);
        };

        expect(await repository.refreshPortalSession(), isFalse);
        expect(secureStorage['password'], 'new-password');
        expect(sessionDestructions, isEmpty);
      });

      test('preserves a single SSO network error', () async {
        final networkError = DioException.connectionError(
          requestOptions: RequestOptions(path: 'ssoIndex.do'),
          reason: 'network unavailable',
        );
        portalService.onSso = (_) => Future.error(networkError);
        var actionCalls = 0;

        await expectLater(
          repository.withAuth(() async {
            actionCalls++;
            return 'unreachable';
          }, sso: [.iSchoolPlusService]),
          throwsA(same(networkError)),
        );

        expect(actionCalls, 0);
        expect(portalService.loginCalls, isEmpty);
        expect(portalService.ssoCalls, [
          PortalServiceCode.iSchoolPlusService.code,
        ]);
      });

      test('preserves a network error from parallel SSO', () async {
        final courseSso = Completer<void>();
        final iSchoolPlusSso = Completer<void>();
        final bothStarted = Completer<void>();
        portalService.onSso = (serviceCode) {
          if (portalService.ssoCalls.length == 2 && !bothStarted.isCompleted) {
            bothStarted.complete();
          }
          return switch (serviceCode) {
            final code when code == PortalServiceCode.courseService.code =>
              courseSso.future,
            final code when code == PortalServiceCode.iSchoolPlusService.code =>
              iSchoolPlusSso.future,
            _ => throw StateError('Unexpected SSO target: $serviceCode'),
          };
        };
        final networkError = DioException.connectionError(
          requestOptions: RequestOptions(path: 'ssoIndex.do'),
          reason: 'network unavailable',
        );

        final result = repository.withAuth(
          () async => 'unreachable',
          sso: [.courseService, .iSchoolPlusService],
        );
        final expectation = expectLater(result, throwsA(same(networkError)));
        await bothStarted.future;
        courseSso.complete();
        iSchoolPlusSso.completeError(networkError);
        await expectation;

        expect(portalService.loginCalls, isEmpty);
        expect(
          portalService.ssoCalls,
          unorderedEquals([
            PortalServiceCode.courseService.code,
            PortalServiceCode.iSchoolPlusService.code,
          ]),
        );
      });

      test('coalesces concurrent SSO for the same service', () async {
        final ssoStarted = Completer<void>();
        final finishSso = Completer<void>();
        portalService.onSso = (_) {
          ssoStarted.complete();
          return finishSso.future;
        };

        final first = repository.withAuth(
          () async => 'first',
          sso: [.iSchoolPlusService],
        );
        final second = repository.withAuth(
          () async => 'second',
          sso: [.iSchoolPlusService],
        );
        await ssoStarted.future;

        expect(portalService.ssoCalls, [
          PortalServiceCode.iSchoolPlusService.code,
        ]);

        finishSso.complete();
        expect(await Future.wait([first, second]), ['first', 'second']);
      });

      test(
        'keeps a newer SSO in flight after reauthentication clears the old one',
        () async {
          final firstSso = Completer<void>();
          final secondSso = Completer<void>();
          final secondSsoStarted = Completer<void>();
          var ssoAttempt = 0;
          portalService.onSso = (_) async {
            ssoAttempt++;
            switch (ssoAttempt) {
              case 1:
                await firstSso.future;
              case 2:
                secondSsoStarted.complete();
                await secondSso.future;
              default:
                throw StateError('Unexpected third SSO request');
            }
          };

          final firstNetworkError = DioException.connectionError(
            requestOptions: RequestOptions(path: 'ssoIndex.do'),
            reason: 'network unavailable',
          );
          final first = repository.withAuth(
            () async => 'unreachable',
            sso: [.iSchoolPlusService],
          );
          final firstExpectation = expectLater(
            first,
            throwsA(same(firstNetworkError)),
          );

          final reauthLoginStarted = Completer<void>();
          final reauthLoginGate = Completer<void>();
          portalService.onLogin = (_, _) async {
            reauthLoginStarted.complete();
            await reauthLoginGate.future;
          };

          var reauthCallCount = 0;
          final reauthCleared = Completer<void>();
          final reauthActionGate = Completer<void>();
          final reauthentication = repository.withAuth(() async {
            if (reauthCallCount++ == 0) {
              throw const SessionExpiredException('portal session expired');
            }
            reauthCleared.complete();
            await reauthActionGate.future;
            return 'reauthenticated';
          });

          await reauthLoginStarted.future;
          reauthLoginGate.complete();
          await reauthCleared.future;

          final second = repository.withAuth(
            () async => 'second',
            sso: [.iSchoolPlusService],
          );
          await secondSsoStarted.future;
          expect(portalService.ssoCalls, [
            PortalServiceCode.iSchoolPlusService.code,
            PortalServiceCode.iSchoolPlusService.code,
          ]);

          firstSso.completeError(firstNetworkError);
          await firstExpectation;

          final third = repository.withAuth(
            () async => 'third',
            sso: [.iSchoolPlusService],
          );
          secondSso.complete();

          expect(await second, 'second');
          expect(await third, 'third');
          reauthActionGate.complete();
          expect(await reauthentication, 'reauthenticated');
          expect(portalService.ssoCalls, [
            PortalServiceCode.iSchoolPlusService.code,
            PortalServiceCode.iSchoolPlusService.code,
          ]);
        },
      );

      test('caches a successful SSO for later calls', () async {
        expect(
          await repository.withAuth(() async => 'first', sso: [.courseService]),
          'first',
        );
        expect(
          await repository.withAuth(
            () async => 'second',
            sso: [.courseService],
          ),
          'second',
        );

        expect(portalService.ssoCalls, [PortalServiceCode.courseService.code]);
      });

      test('still re-authenticates after an expired SSO session', () async {
        var ssoAttempts = 0;
        portalService.onSso = (_) async {
          ssoAttempts++;
          if (ssoAttempts == 1) {
            throw const SessionExpiredException('portal session expired');
          }
        };

        expect(
          await repository.withAuth(
            () async => 'success',
            sso: [.courseService],
          ),
          'success',
        );

        expect(portalService.loginCalls, [
          (username: '111360109', password: 'password'),
        ]);
        expect(portalService.ssoCalls, [
          PortalServiceCode.courseService.code,
          PortalServiceCode.courseService.code,
        ]);
      });
    });

    test(
      'logout preserves the session when legacy deletion fails',
      () async {
        await repository.login('111360109', 'password');
        SharedPreferencesStorePlatform.instance =
            _FailingRemovePreferencesStore({
              'flutter.UserDataJsonKey':
                  '{"account":"111360109","password":"password","info":null}',
            });
        SharedPreferences.resetStatic();

        await expectLater(repository.logout(), throwsStateError);

        expect(
          await database.select(database.users).getSingleOrNull(),
          isNotNull,
        );
        expect(secureStorage['username'], '111360109');
        expect(secureStorage['password'], 'password');
      },
    );
  });
}

typedef _CredentialRefreshCall = ({
  String username,
  String password,
  String? previousUsername,
  String? previousPassword,
});

class _RecordingPortalService extends MockPortalService {
  final loginCalls = <({String username, String password})>[];
  final changePasswordCalls =
      <({String currentPassword, String newPassword})>[];
  final ssoCalls = <String>[];
  Future<void> Function(String serviceCode)? onSso;
  Future<void> Function(String username, String password)? onLogin;

  @override
  Future<void> sso(String serviceCode) async {
    ssoCalls.add(serviceCode);
    if (onSso case final callback?) await callback(serviceCode);
  }

  @override
  Future<UserDto> login(String username, String password) async {
    loginCalls.add((username: username, password: password));
    if (onLogin case final callback?) await callback(username, password);
    return super.login(username, password);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    changePasswordCalls.add(
      (currentPassword: currentPassword, newPassword: newPassword),
    );
  }
}

class _InMemorySecureStoragePlatform extends FlutterSecureStoragePlatform {
  _InMemorySecureStoragePlatform(this._data);

  final Map<String, String> _data;

  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) async {
    return _data.containsKey(key);
  }

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async {
    _data.remove(key);
  }

  @override
  Future<void> deleteAll({required Map<String, String> options}) async {
    _data.clear();
  }

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async {
    return _data[key];
  }

  @override
  Future<Map<String, String>> readAll({
    required Map<String, String> options,
  }) async {
    return Map<String, String>.from(_data);
  }

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async {
    _data[key] = value;
  }
}

class _FailingRemovePreferencesStore extends InMemorySharedPreferencesStore {
  _FailingRemovePreferencesStore(super.data) : super.withData();

  @override
  Future<bool> remove(String key) async => false;
}

void _noop() {}
