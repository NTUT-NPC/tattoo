import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/io.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:riverpod/riverpod.dart';
import 'package:tattoo/repositories/auth_repository.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/utils/http.dart';
import 'package:tattoo_tunnels/tattoo_tunnels.dart';

const _campusDomainSuffix = '.ntut.edu.tw';

class _CampusOriginPolicy {
  static final _label = RegExp(r'[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?');
  static final defaults = _parse(PrefKey.campusTunnelOrigins.defaultValue)!;

  final Set<String> hosts;

  /// Canonical ABI payload and identity of this policy across pref refreshes.
  final String allowedHosts;

  _CampusOriginPolicy._(this.hosts, this.allowedHosts);

  factory _CampusOriginPolicy.fromConfig(String config) =>
      config == PrefKey.campusTunnelOrigins.defaultValue
      ? defaults
      : _parse(config) ?? defaults;

  static _CampusOriginPolicy? _parse(String config) {
    final Object? decoded;
    try {
      decoded = jsonDecode(config);
    } on FormatException {
      return null;
    }
    if (decoded is! List<Object?>) return null;
    const scheme = 'https://';
    final hosts = <String>{};
    for (final origin in decoded) {
      // Validate the raw spelling: URI parsing can normalize the scheme/host
      // and erase an explicit default port.
      if (origin is! String || !origin.startsWith(scheme)) return null;
      final host = origin.substring(scheme.length);
      if (host.length > 253 ||
          !host.endsWith(_campusDomainSuffix) ||
          host.split('.').any((label) {
            return _label.matchAsPrefix(label)?.end != label.length;
          })) {
        return null;
      }
      hosts.add(host);
      if (hosts.length > 32) return null;
    }
    return _CampusOriginPolicy._(
      Set.unmodifiable(hosts),
      (hosts.toList()..sort()).join('\n'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _CampusOriginPolicy && allowedHosts == other.allowedHosts;

  @override
  int get hashCode => allowedHosts.hashCode;
}

final _campusTunnelPolicyProvider = FutureProvider<_CampusOriginPolicy?>((
  ref,
) async {
  final prefs = ref.watch(preferencesRepositoryProvider);
  final subscription = prefs.onUpdated.listen((_) => ref.invalidateSelf());
  ref.onDispose(subscription.cancel);
  if (!await prefs.get(PrefKey.showCampusTunnelSetting)) return null;
  if (!await prefs.get(PrefKey.campusTunnelEnabled)) return null;
  return _CampusOriginPolicy.fromConfig(
    await prefs.get(PrefKey.campusTunnelOrigins),
  );
}, retry: (_, _) => null);

final campusTunnelFfiProvider = Provider<CampusTunnelFfi?>((ref) {
  if (!CampusTunnelFfi.isSupported) return null;
  return const CampusTunnelFfi();
});

final _campusTunnelSessionProvider = Provider<CampusTunnelSession?>((ref) {
  if (!ref.watch(sessionProvider)) return null;
  final native = ref.watch(campusTunnelFfiProvider);
  if (native == null) return null;
  final policy = ref.watch(
    _campusTunnelPolicyProvider.select((state) => state.value),
  );
  if (policy == null || policy.hosts.isEmpty) return null;
  final tunnel = CampusTunnelSession._(
    ref.watch(storedPortalCredentialsReaderProvider),
    native,
    policy,
  );
  ref.onDispose(() => unawaited(tunnel.close()));
  return tunnel;
});

/// Stable transport across policy changes; replacing the portal client would
/// also rebuild the auth repository.
final campusTunnelServiceProvider = Provider<CampusTunnelService?>((ref) {
  if (ref.watch(campusTunnelFfiProvider) == null) return null;
  // Close obsolete sessions on a policy change even between HTTP requests.
  ref.listen(_campusTunnelSessionProvider, (_, _) {});
  return CampusTunnelService(() async {
    if (!ref.read(sessionProvider)) return null;
    await ref.read(_campusTunnelPolicyProvider.future);
    return ref.read(_campusTunnelSessionProvider);
  });
});

/// Routes only configured NTUT HTTPS origins into the experimental transport.
class CampusTunnelService {
  final Future<CampusTunnelSession?> Function() _getTunnel;

  const CampusTunnelService(this._getTunnel);

  void attach(Dio dio) {
    dio.httpClientAdapter = _CampusAdapter(this, dio.httpClientAdapter);
  }

  // Allow the tunnel to establish before starting the public HTTP probe's
  // five-second reachability deadline.
  Future<void> prepare(Uri uri) async {
    await _adapterFor(RequestOptions(path: uri.toString()));
  }

  Future<HttpClientAdapter?> _adapterFor(RequestOptions request) async {
    final uri = request.uri;
    final host = uri.host;
    if (!host.endsWith(_campusDomainSuffix)) return null;
    try {
      final tunnel = await _getTunnel();
      if (tunnel == null || !tunnel._policy.hosts.contains(host)) return null;
      if (uri.scheme != 'https' || uri.port != 443 || uri.userInfo.isNotEmpty) {
        throw const _TunnelFailure(
          'The tunnel only accepts configured NTUT HTTPS origins on port 443.',
        );
      }
      return await tunnel._open();
    } on _TunnelFailure catch (failure) {
      if (kDebugMode) debugPrint('CampusTunnel: ${failure.message}');
      throw DioException.connectionError(
        requestOptions: request,
        reason: failure.message,
      );
    }
  }
}

class _CampusAdapter implements HttpClientAdapter, DioRequestPreparation {
  final CampusTunnelService _access;
  final HttpClientAdapter _direct;

  _CampusAdapter(this._access, this._direct);

  @override
  Future<void> prepare(Uri uri) => _access.prepare(uri);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Redirects re-enter Dio so each destination is checked independently.
    // Never fall back to direct for a selected request if the tunnel fails.
    final adapter = await _access._adapterFor(options) ?? _direct;
    if (options.cancelToken?.cancelError case final error?) throw error;
    return adapter.fetch(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) => _direct.close(force: force);
}

/// One tunnel attempt per signed-in session and active policy. Failures do not
/// trigger background credential retries.
class CampusTunnelSession {
  // The native library owns one process-wide session. Keep starts and stops
  // ordered even when Riverpod disposes one tunnel and creates a replacement.
  static Future<void> _pending = Future.value();
  static Object? _nativeOwner;

  final Future<({String username, String password})?> Function()
  _readCredentials;
  final CampusTunnelFfi _native;
  final _CampusOriginPolicy _policy;
  final _ownership = Object();
  Future<HttpClientAdapter>? _opening;
  HttpClientAdapter? _proxy;
  Future<void>? _closing;

  CampusTunnelSession(
    Future<({String username, String password})?> Function() readCredentials, {
    CampusTunnelFfi native = const CampusTunnelFfi(),
  }) : this._(readCredentials, native, _CampusOriginPolicy.defaults);

  CampusTunnelSession._(this._readCredentials, this._native, this._policy);

  static Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<HttpClientAdapter> _open() async {
    _requireOpen();
    return _opening ??= _start();
  }

  Future<HttpClientAdapter> _start() async {
    final credentials = await _readCredentials();
    _requireOpen();
    if (credentials == null) throw const _TunnelFailure('No saved NTUT login.');
    if (credentials.username.contains('\u0000') ||
        credentials.password.contains('\u0000')) {
      throw const _TunnelFailure('The saved NTUT login is invalid.');
    }
    final random = Random.secure();
    final secret = base64UrlEncode(
      List.generate(32, (_) => random.nextInt(256)),
    );
    final port = await _serialize(() async {
      _requireOpen();
      final status = await _native.start((
        username: credentials.username,
        password: credentials.password,
        proxySecret: secret,
        allowedHosts: _policy.allowedHosts,
      ));
      if (status != null && status > 0) _nativeOwner = _ownership;
      if (kDebugMode) {
        final result = status != null && status > 0 ? 'ready' : status;
        debugPrint('CampusTunnel: native start $result');
      }
      return status;
    });
    _requireOpen();
    if (port == null) {
      throw const _TunnelFailure(
        'The native campus tunnel is not linked into this build '
        '(missing TattooCampusStartV2 or TattooCampusStop).',
      );
    }
    if (port <= 0) {
      throw _TunnelFailure(switch (port) {
        -2 => 'The campus tunnel rejected the login or requires unsupported authentication.',
        -4 => 'The NTUT gateway requires a host information report or rejected the report.',
        _ => 'The campus tunnel could not connect.',
      });
    }
    if (port > 65535) {
      throw const _TunnelFailure(
        'The campus tunnel did not return a loopback port.',
      );
    }
    return _proxy = IOHttpClientAdapter(
      createHttpClient: () =>
          HttpClient()
            ..findProxy = (_) => 'PROXY tattoo:$secret@127.0.0.1:$port',
    );
  }

  void _requireOpen() {
    if (_closing != null) {
      throw const _TunnelFailure('The campus tunnel is closed.');
    }
  }

  Future<void> close() {
    if (_closing case final closing?) return closing;
    final closing = _closing = _opening == null
        ? Future<void>.value()
        : _serialize(() async {
            if (_nativeOwner != _ownership) return;
            await _native.stop();
            _nativeOwner = null;
          });
    _proxy?.close(force: true);
    return closing;
  }
}

class _TunnelFailure implements Exception {
  final String message;

  const _TunnelFailure(this.message);
}
