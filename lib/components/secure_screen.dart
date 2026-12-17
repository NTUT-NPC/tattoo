import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tattoo/services/screen_security_platform.dart';

/// Acquires screen-capture protection while mounted.
///
/// Intended for standalone sensitive routes and dialogs (such as login and
/// change-password screens). Do not wrap retained offstage tab branches that
/// stay mounted while inactive.
class SecureScreen extends ConsumerStatefulWidget {
  const SecureScreen({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends ConsumerState<SecureScreen> {
  VoidCallback? _releaseLock;

  @override
  void initState() {
    super.initState();
    _releaseLock = ref.read(screenSecurityControllerProvider).acquire();
  }

  @override
  void dispose() {
    _releaseLock?.call();
    _releaseLock = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
