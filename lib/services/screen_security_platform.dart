import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:no_screenshot/no_screenshot.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tattoo/repositories/preferences_repository.dart';

/// Provides the platform bridge used to toggle window-level screen capture
/// protection on mobile platforms.
final screenSecurityPlatformProvider = Provider<ScreenSecurityPlatform>((_) {
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    return NoScreenshotScreenSecurityPlatform();
  }
  return const NoopScreenSecurityPlatform();
});

/// Native/platform-facing bridge for screenshot and screen-recording
/// protection.
abstract interface class ScreenSecurityPlatform {
  /// Enables or disables platform window protection for sensitive content.
  Future<void> setSecure(bool secure);
}

/// `no_screenshot`-backed mobile implementation of [ScreenSecurityPlatform].
class NoScreenshotScreenSecurityPlatform implements ScreenSecurityPlatform {
  NoScreenshotScreenSecurityPlatform({NoScreenshot? noScreenshot})
    : _noScreenshot = noScreenshot ?? NoScreenshot.instance;

  final NoScreenshot _noScreenshot;

  @override
  Future<void> setSecure(bool secure) async {
    try {
      // `screenshotOff()` enables protection; `screenshotOn()` disables it.
      if (secure) {
        await _noScreenshot.screenshotOff();
      } else {
        await _noScreenshot.screenshotOn();
      }
    } on MissingPluginException {
      // Ignored in tests or platforms without the native plugin registered.
    } on PlatformException catch (error) {
      debugPrint(
        'Failed to update screen security: ${error.code} (${error.message})',
      );
    }
  }
}

/// No-op implementation used on platforms without native window protection.
class NoopScreenSecurityPlatform implements ScreenSecurityPlatform {
  const NoopScreenSecurityPlatform();

  @override
  Future<void> setSecure(bool secure) async {}
}

/// Reference-counted coordinator for window-level screen security.
///
/// Tracks overlapping sensitive-screen locks (for example, pushing
/// `ChangePasswordScreen` over `LoginScreen`) and gates native enforcement
/// behind [PrefKey.protectPasswordScreens].
class ScreenSecurityController {
  ScreenSecurityController(this._platform, {required this._policyEnabled});

  final ScreenSecurityPlatform _platform;
  int _lockCount = 0;
  bool _policyEnabled;
  bool? _appliedSecure;
  bool _disposed = false;

  /// Whether screen protection is currently enforced.
  bool get isProtected => !_disposed && _lockCount > 0 && _policyEnabled;

  /// Synchronizes the platform state at least once so any persisted protection
  /// from a prior app session is cleared when no lock is held.
  void ensureSynced() {
    if (_disposed) return;
    _sync();
  }

  /// Updates the runtime policy flag and synchronizes platform protection.
  void setPolicyEnabled(bool enabled) {
    if (_disposed || _policyEnabled == enabled) return;
    _policyEnabled = enabled;
    _sync();
  }

  /// Acquires a protection lock and returns an idempotent release callback.
  VoidCallback acquire() {
    if (_disposed) return () {};
    _lockCount++;
    _sync();
    var released = false;
    return () {
      if (released) return;
      released = true;
      if (_disposed) return;
      if (_lockCount > 0) {
        _lockCount--;
      }
      _sync();
    };
  }

  /// Releases all locks and clears active platform protection if applied.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _lockCount = 0;
    if (_appliedSecure == true) {
      _appliedSecure = false;
      _apply(false);
    }
  }

  void _sync() {
    final shouldSecure = _lockCount > 0 && _policyEnabled;
    if (_appliedSecure == shouldSecure) return;
    _appliedSecure = shouldSecure;
    _apply(shouldSecure);
  }

  void _apply(bool secure) {
    unawaited(
      _platform.setSecure(secure).catchError((Object error) {
        debugPrint('Failed to update screen security: $error');
      }),
    );
  }
}

/// Provides the app-scoped [ScreenSecurityController] synchronized with
/// [PrefKey.protectPasswordScreens].
final screenSecurityControllerProvider = Provider<ScreenSecurityController>((
  ref,
) {
  final platform = ref.watch(screenSecurityPlatformProvider);
  final prefs = ref.watch(preferencesRepositoryProvider);
  final controller = ScreenSecurityController(
    platform,
    policyEnabled: PrefKey.protectPasswordScreens.defaultValue,
  );

  var requestGeneration = 0;
  var disposed = false;

  Future<void> refreshPolicy() async {
    final generation = ++requestGeneration;
    try {
      final enabled = await prefs.get(PrefKey.protectPasswordScreens);
      if (disposed || generation != requestGeneration) return;
      controller
        ..setPolicyEnabled(enabled)
        ..ensureSynced();
    } catch (error) {
      debugPrint('Failed to resolve screen security preference: $error');
    }
  }

  unawaited(refreshPolicy());
  final subscription = prefs.onUpdated.listen(
    (_) => unawaited(refreshPolicy()),
  );
  ref.onDispose(() {
    disposed = true;
    subscription.cancel();
    controller.dispose();
  });

  return controller;
});
