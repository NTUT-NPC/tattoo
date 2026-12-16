import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio_redirect_interceptor/dio_redirect_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tattoo/repositories/auth_repository.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/services/campus_dio.dart';
import 'package:tattoo/services/campus_tunnel_service.dart';
import 'package:tattoo/services/course/ntut_course_service.dart';
import 'package:tattoo/services/i_school_plus/ntut_i_school_plus_service.dart';
import 'package:tattoo/services/portal/ntut_portal_service.dart';
import 'package:tattoo/services/portal/portal_service.dart';
import 'package:tattoo/utils/http.dart';
import 'package:tattoo_tunnels/tattoo_tunnels.dart';

const _iSchoolUrl = 'https://istudy.ntut.edu.tw/learn/';
const _courseOrigin = 'https://aps.ntut.edu.tw';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a Remote Config update enables the tunnel only on a matching request',
    () async {
      var starts = 0;
      final stopped = Completer<void>();
      final (access, prefs) = _configuredAccess(
        _TestTunnelFfi((_) {
          starts++;
          return 12345;
        }, onStop: () => stopped.complete()),
        showSetting: false,
        enabled: true,
        origins: PrefKey.campusTunnelOrigins.defaultValue,
      );
      final direct = _DirectRequests();
      final dio = direct.dio(access);
      final iSchool = Uri.parse(_iSchoolUrl);
      final course = Uri.parse('$_courseOrigin/learn/');

      await dio.getUri<void>(iSchool);
      prefs.update(showSetting: true);
      await pumpEventQueue(times: 1);
      await dio.getUri<void>(course);
      expect(starts, 0);

      await prepareDioRequest(dio, iSchool);
      expect(starts, 1);

      prefs.update(showSetting: false);
      await stopped.future.timeout(const Duration(seconds: 2));
      await dio.getUri<void>(iSchool);
      expect(direct.requests, [iSchool, course, iSchool]);
      expect(starts, 1);
    },
  );

  test(
    'tunnel stays inactive when either showCampusTunnelSetting or campusTunnelEnabled is false',
    () async {
      var starts = 0;
      final (access, prefs) = _configuredAccess(
        _TestTunnelFfi((_) {
          starts++;
          return 12345;
        }),
        showSetting: false,
        enabled: true,
        origins: PrefKey.campusTunnelOrigins.defaultValue,
      );
      final direct = _DirectRequests();
      final dio = direct.dio(access);
      final iSchool = Uri.parse(_iSchoolUrl);

      await dio.getUri<void>(iSchool);
      expect(starts, 0);

      prefs.update(showSetting: true, enabled: false);
      await pumpEventQueue(times: 1);
      await dio.getUri<void>(iSchool);
      expect(starts, 0);
      expect(direct.requests, [iSchool, iSchool]);
    },
  );

  test(
    'disabling user toggle stops an active tunnel and routes direct',
    () async {
      var starts = 0;
      final stopped = Completer<void>();
      final (access, prefs) = _configuredAccess(
        _TestTunnelFfi((_) {
          starts++;
          return 12345;
        }, onStop: () => stopped.complete()),
        showSetting: true,
        enabled: true,
        origins: PrefKey.campusTunnelOrigins.defaultValue,
      );
      final direct = _DirectRequests();
      final dio = direct.dio(access);
      final iSchool = Uri.parse(_iSchoolUrl);

      await prepareDioRequest(dio, iSchool);
      expect(starts, 1);

      prefs.update(enabled: false);
      await stopped.future.timeout(const Duration(seconds: 2));
      await dio.getUri<void>(iSchool);
      expect(direct.requests, [iSchool]);
      expect(starts, 1);
    },
  );

  test('tunnel starts while auth depends on the campus HTTP client', () async {
    const credentials = (username: 'test', password: 'test');
    CampusTunnelStartRequest? startRequest;
    final prefs = _TestCampusPreferences(
      PrefKey.campusTunnelOrigins.defaultValue,
      showSetting: true,
      enabled: true,
    );
    final container = ProviderContainer.test(
      overrides: [
        preferencesRepositoryProvider.overrideWithValue(prefs),
        campusTunnelFfiProvider.overrideWithValue(
          _TestTunnelFfi((request) {
            startRequest = request;
            return 12345;
          }),
        ),
        authRepositoryProvider.overrideWith((ref) {
          ref.watch(campusDioFactoryProvider);
          return _UnusedAuthRepository();
        }),
        storedPortalCredentialsReaderProvider.overrideWithValue(
          () async => credentials,
        ),
      ],
    );
    addTearDown(prefs.close);
    container.read(sessionProvider.notifier).create();
    container.listen(authRepositoryProvider, (_, _) {});
    final dio = container.read(campusDioFactoryProvider)();

    await prepareDioRequest(dio, Uri.parse(_iSchoolUrl));

    expect(startRequest?.username, credentials.username);
  });

  test(
    'with the tunnel disabled, the iSchool+ probe and SSO stay direct',
    () async {
      final access = CampusTunnelService(() async => null);
      final direct = _DirectRequests();

      await NtutISchoolPlusService(
        availabilityDio: direct.dio(access),
      ).checkAvailability();
      await NtutPortalService(
        dio: direct.dio(access),
      ).sso(PortalServiceCode.iSchoolPlusService.code);

      expect(direct.requests.map((uri) => (uri.host, uri.path)), [
        ('istudy.ntut.edu.tw', '/mooc/index.php'),
        ('app.ntut.edu.tw', '/ssoIndex.do'),
        ('app.ntut.edu.tw', '/oauth2Server.do'),
        ('istudy.ntut.edu.tw', '/learn/'),
      ]);
    },
  );

  test('iSchool+ and configured course origin share a loopback tunnel', () async {
    final proxy = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(proxy.close);
    final requests = <List<String>>[];
    proxy.listen((socket) async {
      try {
        final lines = <String>[];
        await for (final line
            in latin1.decoder.bind(socket).transform(const LineSplitter())) {
          if (line.isEmpty) break;
          lines.add(line);
        }
        requests.add(lines);
        socket.write(
          'HTTP/1.1 502 Bad Gateway\r\nContent-Length: 0\r\nConnection: close\r\n\r\n',
        );
        await socket.flush();
      } finally {
        await socket.close();
      }
    });

    final calls = <String>[];
    final stopped = Completer<void>();
    late String secret;
    final (access, prefs) = _configuredAccess(
      _TestTunnelFfi(
        (request) {
          calls.add(request.allowedHosts);
          secret = request.proxySecret;
          return proxy.port;
        },
        onStop: () {
          calls.add('stop');
          stopped.complete();
        },
      ),
      origins: '["https://istudy.ntut.edu.tw", "$_courseOrigin"]',
    );
    final direct = _DirectRequests();

    await HttpOverrides.runWithHttpOverrides(
      () => Future.wait([
        expectLater(
          NtutISchoolPlusService(
            availabilityDio: direct.dio(access),
          ).checkAvailability(),
          throwsA(isA<DioException>()),
        ),
        expectLater(
          NtutPortalService(
            dio: direct.dio(access),
          ).sso(PortalServiceCode.iSchoolPlusService.code),
          throwsA(isA<DioException>()),
        ),
        expectLater(
          NtutCourseService(dio: direct.dio(access)).getCourseSemesterList(),
          throwsA(isA<DioException>()),
        ),
      ]),
      _LoopbackHttpOverrides(),
    );

    final authHeader =
        'proxy-authorization: Basic ${base64Encode(utf8.encode('tattoo:$secret'))}';
    expect(
      requests.map((headers) => headers.first),
      unorderedEquals([
        'CONNECT istudy.ntut.edu.tw:443 HTTP/1.1',
        'CONNECT istudy.ntut.edu.tw:443 HTTP/1.1',
        'CONNECT aps.ntut.edu.tw:443 HTTP/1.1',
      ]),
    );
    for (final headers in requests) {
      expect(headers, contains(authHeader));
    }
    expect(direct.requests.map((uri) => (uri.host, uri.path)), [
      ('app.ntut.edu.tw', '/ssoIndex.do'),
      ('app.ntut.edu.tw', '/oauth2Server.do'),
    ]);
    prefs.update(enabled: false);
    await stopped.future.timeout(const Duration(seconds: 2));
    expect(calls, ['aps.ntut.edu.tw\nistudy.ntut.edu.tw', 'stop']);
  });

  test('malformed origin preferences fall back to just iSchool+', () async {
    final tooLong = 'a' * 64;
    final tooLongHost = List.filled(4, 'a' * 63).join('.');
    final invalidEntries = <Object?>[
      null,
      1,
      'https://ntut.edu.tw',
      'https://example.edu.tw',
      'https://*.ntut.edu.tw',
      'http://aps.ntut.edu.tw',
      'HTTPS://aps.ntut.edu.tw',
      'https://APS.ntut.edu.tw',
      'https://％.ntut.edu.tw',
      'https://%61ps.ntut.edu.tw',
      'https://aps. ntut.edu.tw',
      'https://aps\n.ntut.edu.tw',
      'https://aps..ntut.edu.tw',
      'https://-aps.ntut.edu.tw',
      'https://aps-.ntut.edu.tw',
      'https://ap_s.ntut.edu.tw',
      'https://$tooLong.ntut.edu.tw',
      'https://$tooLongHost.ntut.edu.tw',
      'https://aps.ntut.edu.tw.',
      'https://aps.ntut.edu.tw/',
      'https://aps.ntut.edu.tw:443',
      'https://aps.ntut.edu.tw?',
      'https://aps.ntut.edu.tw#',
      'https://user@aps.ntut.edu.tw',
    ];
    final invalidConfigs = [
      "['$_courseOrigin']",
      '{}',
      for (final entry in invalidEntries) jsonEncode([_courseOrigin, entry]),
      jsonEncode(List.generate(33, (i) => 'https://host$i.ntut.edu.tw')),
    ];
    final startedWith = <String>[];
    final (access, prefs) = _configuredAccess(
      _TestTunnelFfi((request) {
        startedWith.add(request.allowedHosts);
        return -2;
      }),
      origins: invalidConfigs.first,
    );
    final direct = _DirectRequests();
    final dio = direct.dio(access);

    for (final config in invalidConfigs) {
      prefs.update(origins: config);
      await pumpEventQueue(times: 1);
      await dio.get<void>('$_courseOrigin/learn/');
      await expectLater(
        dio.get<void>(_iSchoolUrl),
        throwsA(isA<DioException>()),
        reason: config,
      );
    }
    expect(startedWith, ['istudy.ntut.edu.tw']);
    expect(
      direct.requests.map((uri) => uri.host),
      everyElement('aps.ntut.edu.tw'),
    );
  });

  test(
    'only exact listed hosts can use the HTTPS tunnel on port 443',
    () async {
      final startedWith = <String>[];
      final (access, _) = _configuredAccess(
        _TestTunnelFfi((request) {
          startedWith.add(request.allowedHosts);
          return -2;
        }),
        origins: '["$_courseOrigin"]',
      );
      final direct = _DirectRequests();
      final dio = direct.dio(access);

      final unlisted = [
        _iSchoolUrl,
        'https://sub.aps.ntut.edu.tw/learn/',
        'https://other.ntut.edu.tw/learn/',
        'https://aps.ntut.edu.tw.evil.example/learn/',
        'https://aps.ntut.edu.tw./learn/',
      ];
      for (final url in unlisted) {
        await dio.get<void>(url);
      }
      for (final url in [
        'http://aps.ntut.edu.tw/learn/',
        'https://aps.ntut.edu.tw:8443/learn/',
        'https://user@aps.ntut.edu.tw/learn/',
      ]) {
        await expectLater(
          dio.get<void>(url),
          throwsA(
            isA<DioException>().having(
              (e) => e.message,
              'message',
              contains('port 443'),
            ),
          ),
        );
      }
      expect(startedWith, isEmpty);
      expect(direct.requests, unlisted.map(Uri.parse));

      await expectLater(
        dio.get<void>('$_courseOrigin:443/learn/'),
        throwsA(isA<DioException>()),
      );
      expect(startedWith, ['aps.ntut.edu.tw']);
      expect(direct.requests, unlisted.map(Uri.parse));
    },
  );

  test('only a changed origin list or enablement replaces an open tunnel', () async {
    final calls = <String>[];
    final (access, prefs) = _configuredAccess(
      _TestTunnelFfi((request) {
        calls.add(request.allowedHosts);
        return 12345;
      }, onStop: () => calls.add('stop')),
      origins: '["https://istudy.ntut.edu.tw", "$_courseOrigin"]',
    );
    final dio = _DirectRequests().dio(access);
    final iSchool = Uri.parse(_iSchoolUrl);
    final course = Uri.parse(_courseOrigin);
    await prepareDioRequest(dio, iSchool);

    prefs.update(
      origins:
          '["$_courseOrigin", "https://istudy.ntut.edu.tw", "$_courseOrigin"]',
    );
    await pumpEventQueue(times: 1);
    await prepareDioRequest(dio, course);
    const both = 'aps.ntut.edu.tw\nistudy.ntut.edu.tw';
    expect(calls, [both]);

    prefs.update(origins: '["$_courseOrigin"]');
    await pumpEventQueue(times: 1);
    await prepareDioRequest(dio, iSchool);
    expect(calls, [both, 'stop']);
    await prepareDioRequest(dio, course);
    expect(calls, [both, 'stop', 'aps.ntut.edu.tw']);

    prefs.update(enabled: false);
    await pumpEventQueue(times: 1);
    await prepareDioRequest(dio, course);
    expect(calls, [both, 'stop', 'aps.ntut.edu.tw', 'stop']);

    prefs.update(enabled: true);
    await pumpEventQueue(times: 1);
    await prepareDioRequest(dio, course);
    prefs.update(origins: '[]');
    await pumpEventQueue(times: 1);
    await prepareDioRequest(dio, course);
    await prepareDioRequest(dio, iSchool);
    expect(calls, [
      both,
      'stop',
      'aps.ntut.edu.tw',
      'stop',
      'aps.ntut.edu.tw',
      'stop',
    ]);
  });

  test('rejected login never retries or falls back to direct', () async {
    var attempts = 0;
    final tunnel = CampusTunnelSession(
      () async => (username: 'test', password: 'test'),
      native: _TestTunnelFfi((_) {
        attempts++;
        return -2;
      }),
    );
    addTearDown(tunnel.close);
    final direct = _DirectRequests();
    final dio = direct.dio(CampusTunnelService(() async => tunnel));

    for (var attempt = 0; attempt < 2; attempt++) {
      await expectLater(
        dio.get<void>(_iSchoolUrl),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.connectionError)
              .having(
                (e) => e.message,
                'message',
                contains('rejected the login'),
              ),
        ),
      );
    }
    expect(attempts, 1);
    expect(direct.requests, isEmpty);
  });

  test(
    'an opted-in HIP rejection does not fall back to direct access',
    () async {
      final tunnel = CampusTunnelSession(
        () async => (username: 'test', password: 'test'),
        native: _TestTunnelFfi((_) => -4),
      );
      addTearDown(tunnel.close);
      final direct = _DirectRequests();
      final dio = direct.dio(CampusTunnelService(() async => tunnel));

      await expectLater(
        dio.get<void>(_iSchoolUrl),
        throwsA(
          isA<DioException>().having(
            (e) => e.message,
            'message',
            contains(
              'requires a host information report or rejected the report',
            ),
          ),
        ),
      );
      expect(direct.requests, isEmpty);
    },
  );

  test('a missing native ABI never falls back to direct access', () async {
    final tunnel = CampusTunnelSession(
      () async => (username: 'test', password: 'test'),
      native: _TestTunnelFfi((_) => null),
    );
    addTearDown(tunnel.close);
    final direct = _DirectRequests();
    final dio = direct.dio(CampusTunnelService(() async => tunnel));

    await expectLater(
      dio.get<void>(_iSchoolUrl),
      throwsA(
        isA<DioException>().having(
          (e) => e.message,
          'message',
          contains('missing TattooCampusStartV2'),
        ),
      ),
    );
    expect(direct.requests, isEmpty);
  });

  test('a replacement waits for disposal of a tunnel still starting', () async {
    final calls = <String>[];
    final starting = Completer<void>();
    final firstPort = Completer<int>();
    final stopping = Completer<void>();
    final stopped = Completer<void>();
    final first = CampusTunnelSession(
      () async => (username: 'test', password: 'test'),
      native: _TestTunnelFfi(
        (_) {
          calls.add('first start');
          starting.complete();
          return firstPort.future;
        },
        onStop: () {
          calls.add('first stop');
          stopping.complete();
          return stopped.future;
        },
      ),
    );
    final second = CampusTunnelSession(
      () async => (username: 'test', password: 'test'),
      native: _TestTunnelFfi((_) {
        calls.add('second start');
        return 12345;
      }, onStop: () => calls.add('second stop')),
    );
    addTearDown(() async {
      if (!firstPort.isCompleted) firstPort.complete(12345);
      if (!stopped.isCompleted) stopped.complete();
      await first.close();
      await second.close();
    });
    final direct = _DirectRequests();
    final firstDio = direct.dio(CampusTunnelService(() async => first));
    final secondDio = direct.dio(CampusTunnelService(() async => second));
    final uri = Uri.parse(_iSchoolUrl);
    final firstOpen = expectLater(
      prepareDioRequest(firstDio, uri),
      throwsA(
        isA<DioException>().having(
          (e) => e.message,
          'message',
          contains('closed'),
        ),
      ),
    );
    await starting.future;
    final firstClose = first.close();
    final secondOpen = prepareDioRequest(secondDio, uri);
    await pumpEventQueue(times: 1);
    expect(calls, ['first start']);

    firstPort.complete(12345);
    await firstOpen;
    await stopping.future;
    expect(calls, ['first start', 'first stop']);

    stopped.complete();
    await firstClose;
    await secondOpen;
    await second.close();
    expect(calls, ['first start', 'first stop', 'second start', 'second stop']);
  });

  test('iOS HIP uses the runtime product release, never the build ID', () {
    expect(
      iosCampusReleaseFromRuntime('Version 17.5.1 (Build 21F90)'),
      '17.5.1',
    );
    expect(
      iosCampusReleaseFromRuntime('Version 16.4.1 (a) (Build 20E772520a)'),
      '16.4.1 (a)',
    );
    expect(iosCampusReleaseFromRuntime('Darwin 23.5.0 (Build 21F90)'), isNull);
    expect(iosCampusReleaseFromRuntime('21F90'), isNull);
  });
}

(CampusTunnelService, _TestCampusPreferences) _configuredAccess(
  CampusTunnelFfi ffi, {
  required String origins,
  bool? showSetting = true,
  bool? enabled = true,
}) {
  final prefs = _TestCampusPreferences(
    origins,
    showSetting: showSetting,
    enabled: enabled,
  );
  final container = ProviderContainer(
    overrides: [
      preferencesRepositoryProvider.overrideWithValue(prefs),
      campusTunnelFfiProvider.overrideWithValue(ffi),
      storedPortalCredentialsReaderProvider.overrideWithValue(
        () async => (username: 'test', password: 'test'),
      ),
    ],
  );
  addTearDown(prefs.close);
  addTearDown(container.dispose);
  container.read(sessionProvider.notifier).create();
  final subscription = container.listen(campusTunnelServiceProvider, (_, _) {});
  return (subscription.read()!, prefs);
}

class _TestCampusPreferences implements PreferencesRepository {
  final _updates = StreamController<void>.broadcast();
  String _origins;
  bool? _showSetting;
  bool? _enabled;

  _TestCampusPreferences(
    this._origins, {
    this._showSetting,
    this._enabled,
  });

  void update({String? origins, bool? showSetting, bool? enabled}) {
    _origins = origins ?? _origins;
    _showSetting = showSetting ?? _showSetting;
    _enabled = enabled ?? _enabled;
    _updates.add(null);
  }

  Future<void> close() => _updates.close();

  @override
  Stream<void> get onUpdated => _updates.stream;

  @override
  Future<ResolvedPreference> resolve(PrefKey key) async => switch (key) {
    PrefKey.showCampusTunnelSetting => ResolvedPreference(
      key: key,
      value: _showSetting ?? PrefKey.showCampusTunnelSetting.defaultValue,
      source: _showSetting == null ? .local : .remote,
    ),
    PrefKey.campusTunnelEnabled => ResolvedPreference(
      key: key,
      value: _enabled ?? PrefKey.campusTunnelEnabled.defaultValue,
      source: _enabled == null ? .local : .override,
    ),
    PrefKey.campusTunnelOrigins => ResolvedPreference(
      key: key,
      value: _origins,
      source: .remote,
    ),
    _ => throw StateError('Unexpected preference: $key'),
  };

  @override
  Future<T> get<T>(PrefKey<T> key) async => (await resolve(key)).value as T;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedAuthRepository implements AuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestTunnelFfi implements CampusTunnelFfi {
  final FutureOr<int?> Function(CampusTunnelStartRequest) onStart;
  final FutureOr<void> Function()? onStop;

  _TestTunnelFfi(this.onStart, {this.onStop});

  @override
  Future<int?> start(CampusTunnelStartRequest request) async =>
      onStart(request);

  @override
  Future<void> stop() async {
    if (onStop case final stop?) await stop();
  }
}

// Use the real dart:io client for this fixture, not Flutter's HTTP 400 client.
class _LoopbackHttpOverrides extends HttpOverrides {}

class _DirectRequests implements HttpClientAdapter {
  final requests = <Uri>[];

  Dio dio(CampusTunnelService tunnel) {
    final dio = Dio(BaseOptions(followRedirects: false))
      ..httpClientAdapter = this;
    dio.interceptors.add(RedirectInterceptor(() => dio));
    tunnel.attach(dio);
    addTearDown(() => dio.close(force: true));
    return dio;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    return switch (options.uri.path) {
      '/ssoIndex.do' => ResponseBody.fromString(
        '<form name="ssoForm" action="oauth2Server.do"></form>',
        200,
      ),
      '/oauth2Server.do' => ResponseBody.fromString(
        '',
        302,
        headers: {
          HttpHeaders.locationHeader: [_iSchoolUrl],
        },
      ),
      '/mooc/index.php' || '/learn/' => ResponseBody.fromString('', 200),
      _ => throw StateError('Unexpected path: ${options.uri.path}'),
    };
  }

  @override
  void close({bool force = false}) {}
}
