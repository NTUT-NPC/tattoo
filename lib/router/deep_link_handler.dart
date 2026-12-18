import 'package:flutter/services.dart' show appFlavor;

const appLinkHost = appFlavor == 'production'
    ? 'tat.ntut.app'
    : 'tattoo.ntut.app';

enum DeepLinkResult { ignored, rejected, deferred, accepted }

/// Keeps the latest allowed incoming link until the router can open it.
class DeepLinkHandler {
  DeepLinkHandler({required Set<String> paths}) : _paths = Set.of(paths);

  final Set<String> _paths;
  String? _pendingLocation;

  String? get pendingLocation => _pendingLocation;

  DeepLinkResult handle(Uri uri, {required bool canOpen}) {
    if (!uri.hasAuthority) return .ignored;
    if (uri.scheme != 'https' ||
        uri.authority != appLinkHost ||
        !_paths.contains(uri.path)) {
      return .rejected;
    }
    if (!canOpen) {
      _pendingLocation = uri.toString();
      return .deferred;
    }
    _pendingLocation = null;
    return .accepted;
  }
}
