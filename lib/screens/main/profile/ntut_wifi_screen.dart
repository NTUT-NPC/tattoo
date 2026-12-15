import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/components/feature_card.dart';
import 'package:tattoo/components/notices.dart';
import 'package:tattoo/components/section_header.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_wifi.dart';
import 'package:tattoo/repositories/campus_wifi_repository.dart';
import 'package:tattoo/shells/showcase_shell.dart';
import 'package:tattoo/utils/auto_spacing.dart';

final ntutWifiAssistantProvider =
    FutureProvider.autoDispose<Ntut8021xAssistantData>((ref) async {
      return ref
          .watch(campusWifiRepositoryProvider)
          .getNtut8021xAssistantData();
    });

class NtutWifiScreen extends ConsumerStatefulWidget {
  const NtutWifiScreen({super.key});

  @override
  ConsumerState<NtutWifiScreen> createState() => _NtutWifiScreenState();
}

class _NtutWifiScreenState extends ConsumerState<NtutWifiScreen> {
  bool _isProvisioning = false;
  bool _isSavingCompat = false;
  bool _isRemoving = false;

  bool get _isBusy => _isProvisioning || _isSavingCompat || _isRemoving;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        ref.invalidate(ntutWifiAssistantProvider);
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _copyText(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      _showMessage(t.general.copied);
    } catch (_) {
      if (!mounted) return;
      _showMessage(t.ntutWifi.copyFailed);
    }
  }

  Future<void> _openWifiSettings() async {
    final opened = await ref
        .read(campusWifiRepositoryProvider)
        .openWifiSettings();
    if (!mounted || opened) return;
    _showMessage(t.ntutWifi.openSettingsFailed);
  }

  Future<void> _openWifiPanel() async {
    final opened = await ref.read(campusWifiRepositoryProvider).openWifiPanel();
    if (!mounted || opened) return;
    _showMessage(t.ntutWifi.openPanelFailed);
  }

  Future<void> _openWifiPermissionSettings() async {
    final opened = await ref
        .read(campusWifiRepositoryProvider)
        .openWifiPermissionSettings();
    if (!mounted || opened) return;
    _showMessage(t.ntutWifi.openPermissionSettingsFailed);
  }

  Future<void> _runProvisioning({required bool saveToSystem}) async {
    if (_isBusy) return;
    setState(() {
      _isProvisioning = !saveToSystem;
      _isSavingCompat = saveToSystem;
    });
    Ntut8021xProvisioningResult? result;
    final repository = ref.read(campusWifiRepositoryProvider);
    try {
      result = saveToSystem
          ? await repository.saveNtut8021xToSystem()
          : await repository.provisionNtut8021x();
    } catch (_) {
      result = null;
    }
    if (!mounted) return;

    // Use the refreshed state so a retry is suggested only if setup is available.
    Ntut8021xAssistantData? updatedData;
    ref.invalidate(ntutWifiAssistantProvider);
    try {
      updatedData = await ref.read(ntutWifiAssistantProvider.future);
    } catch (_) {
      // The page already displays the load error.
    }
    if (!mounted) return;
    setState(() {
      _isProvisioning = false;
      _isSavingCompat = false;
    });
    _showMessage(_provisioningSnackBarMessage(result?.status, updatedData));
  }

  Future<void> _removeNtut8021x(CampusWifiCapabilities capabilities) async {
    if (_isBusy) return;
    setState(() => _isRemoving = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(t.ntutWifi.removal.title.spaced),
        content: Text(
          switch (capabilities.androidSdkInt) {
            final sdk? when sdk < 30 =>
              t.ntutWifi.removal.confirmation.android10,
            final _? => t.ntutWifi.removal.confirmation.android,
            null => t.ntutWifi.removal.confirmation.ios,
          }.spaced,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.general.cancel.spaced),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.ntutWifi.removal.confirm.spaced),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _isRemoving = false);
      return;
    }

    Ntut8021xRemovalStatus status;
    try {
      status = await ref.read(campusWifiRepositoryProvider).removeNtut8021x();
    } catch (_) {
      status = .failed;
    }
    if (!mounted) return;
    setState(() => _isRemoving = false);
    ref.invalidate(ntutWifiAssistantProvider);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(t.ntutWifi.removal.title.spaced),
        content: Text(_removalMessage(status).spaced),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(t.general.ok.spaced),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message.spaced)));
  }

  String _provisioningSnackBarMessage(
    Ntut8021xProvisioningStatus? status,
    Ntut8021xAssistantData? data,
  ) {
    final wifi = t.ntutWifi;
    final feedback = wifi.setupFeedback;
    final canRetry =
        data != null &&
        _hasSetupCredentials(data) &&
        (data.canProvisionAutomatically || data.canUseCompatMode);
    return switch (status) {
      .success => wifi.provisioning.success,
      .configured => wifi.ios.configured,
      .cancelled || .compatCancelled => feedback.cancelled,
      .alreadyAssociated => wifi.ios.alreadyAssociated,
      .successPendingWifi => wifi.provisioning.successPendingWifi,
      .approvalPending => wifi.provisioning.approvalPending,
      .approvalRejected when data?.capabilities.canSaveToSystem == true =>
        canRetry
            ? feedback.approvalRejectedRetry
            : feedback.approvalRejectedManual,
      .approvalRejected
          when data?.capabilities.canProvisionAutomatically == true =>
        wifi.provisioning.approvalRejected,
      .approvalRejected => feedback.approvalRejectedManual,
      .validationUnavailable => wifi.provisioning.validationUnavailable,
      .unsupportedPlatform => wifi.provisioning.unsupportedPlatform,
      .failed ||
      .compatFailed ||
      null => canRetry ? feedback.failedRetry : wifi.provisioning.failed,
      .compatSuccess => feedback.compatSuccess,
      .compatAlreadyExists => feedback.compatAlreadyExists,
    };
  }

  @override
  Widget build(BuildContext context) {
    final assistantAsync = ref.watch(ntutWifiAssistantProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.ntutWifi.title.spaced)),
      body: SafeArea(
        child: switch (assistantAsync) {
          AsyncData(:final value) => _AssistantBody(
            data: value,
            isProvisioning: _isProvisioning,
            isSavingCompat: _isSavingCompat,
            isRemoving: _isRemoving,
            onRemove: value.canRemoveConfiguration
                ? () => _removeNtut8021x(value.capabilities)
                : null,
            onProvision:
                _hasSetupCredentials(value) && value.canProvisionAutomatically
                ? () => _runProvisioning(saveToSystem: false)
                : null,
            onRetryCompat: value.canUseCompatMode
                ? () => _runProvisioning(saveToSystem: true)
                : null,
            onCopyIdentity: value.canCopyIdentity
                ? () => _copyText(value.identity!)
                : null,
            onCopyPassword: value.canCopyPassword
                ? () => _copyText(value.password!)
                : null,
            onOpenWifiSettings: value.capabilities.canOpenWifiSettings
                ? _openWifiSettings
                : value.capabilities.canOpenWifiPanel
                ? _openWifiPanel
                : null,
            onOpenWifiPermissionSettings:
                value.capabilities.androidSdkInt != null &&
                    value.capabilities.isSupported &&
                    value.capabilities.canProvisionAutomatically &&
                    value.capabilities.isSuggestionPermissionDisallowed
                ? _openWifiPermissionSettings
                : null,
          ),
          AsyncError() => Center(
            child: Padding(
              padding: const .all(16),
              child: BackgroundNotice(
                text: t.errors.occurred.spaced,
                noticeType: .error,
              ),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

bool _hasSetupCredentials(Ntut8021xAssistantData data) =>
    data.canCopyIdentity && data.canCopyPassword;

String _removalMessage(Ntut8021xRemovalStatus status) {
  return switch (status) {
    .removed => t.ntutWifi.removal.removed,
    .removalRequested => t.ntutWifi.removal.requested,
    .manualRemovalRequired => t.ntutWifi.removal.manualRequired,
    .unsupportedPlatform => t.ntutWifi.removal.unsupported,
    .failed => t.ntutWifi.removal.failed,
  };
}

class _AssistantBody extends StatelessWidget {
  const _AssistantBody({
    required this.data,
    required this.isProvisioning,
    required this.isSavingCompat,
    required this.isRemoving,
    this.onRemove,
    this.onProvision,
    this.onRetryCompat,
    this.onCopyIdentity,
    this.onCopyPassword,
    this.onOpenWifiSettings,
    this.onOpenWifiPermissionSettings,
  });

  final Ntut8021xAssistantData data;
  final bool isProvisioning;
  final bool isSavingCompat;
  final bool isRemoving;
  final VoidCallback? onRemove;
  final VoidCallback? onProvision;
  final VoidCallback? onRetryCompat;
  final VoidCallback? onCopyIdentity;
  final VoidCallback? onCopyPassword;
  final VoidCallback? onOpenWifiSettings;
  final VoidCallback? onOpenWifiPermissionSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIos = theme.platform == .iOS;
    final isBusy = isProvisioning || isSavingCompat || isRemoving;
    final capabilities = data.capabilities;
    final setupAction = onRetryCompat ?? onProvision;
    // The repository can return normal mode before credentials are available.
    final missingCredentials =
        data.status == .notLoggedIn ||
        data.status == .credentialsMissing ||
        (data.status == .ready && !_hasSetupCredentials(data));
    final hasSetupWithoutCredentials =
        missingCredentials &&
        capabilities.isSupported &&
        (capabilities.isSuggestionPermissionDisallowed
            ? capabilities.canSaveToSystem
            : capabilities.canProvisionAutomatically ||
                  (data.pendingPromptReason != null &&
                      capabilities.canSaveToSystem));
    final showAutoSetup = setupAction != null || hasSetupWithoutCredentials;
    final showPrimaryButton = showAutoSetup || onOpenWifiSettings != null;
    final automaticUpdate =
        !isIos &&
        data.lastProvisioningMode != .compat &&
        data.screenMode != .compatRetry &&
        !capabilities.isSuggestionPermissionDisallowed &&
        !(missingCredentials &&
            data.pendingPromptReason != null &&
            capabilities.canSaveToSystem);
    // Explain the available setup options based on this device's capabilities.
    final subtitle = switch (capabilities) {
      _ when showAutoSetup => t.ntutWifi.description,
      _ when isIos => t.ntutWifi.ios.deviceRequired,
      _ when capabilities.isLegacyAndroidManualOnly =>
        t.ntutWifi.legacyManualOnly,
      _ when onOpenWifiPermissionSettings != null =>
        t.ntutWifi.manualOnlyPermission,
      _ => t.ntutWifi.unsupportedPlatform,
    };
    final statusNotice = _statusNotice(
      missingCredentials: missingCredentials,
      canSetUp: setupAction != null,
      isBusy: isBusy,
    );
    final manualStatusNotice = showAutoSetup ? null : statusNotice;
    final lockoutNotice = BackgroundNotice(
      text: t.ntutWifi.accountLockoutWarning.spaced,
      noticeType: .warning,
    );
    final autoSetupSection = showAutoSetup
        ? _WifiAutoSetupSection(
            automaticUpdate: automaticUpdate,
            isIos: isIos,
            isBusy: isBusy,
            statusNotice: statusNotice,
            onOpenWifiSettings: onOpenWifiSettings,
          )
        : null;
    final manualGuide = _NtutWifiManualGuide(
      platform: theme.platform,
      isBusy: isBusy,
      onCopyIdentity: onCopyIdentity,
      onCopyPassword: onCopyPassword,
      onOpenWifiSettings: onOpenWifiSettings,
    );
    final bottomActions = showPrimaryButton || onRemove != null
        ? _WifiBottomActions(
            isBusy: isBusy,
            isProvisioning: isProvisioning,
            isSavingCompat: isSavingCompat,
            isRemoving: isRemoving,
            showAutoSetup: showAutoSetup,
            showPrimaryButton: showPrimaryButton,
            primaryAction: showAutoSetup ? setupAction : onOpenWifiSettings,
            onRemove: onRemove,
          )
        : null;
    return Stack(
      children: [
        ShowcaseShell(
          icon: Icon(Icons.wifi, color: theme.colorScheme.primary),
          title: t.ntutWifi.connectTitle.spaced,
          subtitle: subtitle.spaced,
          body: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .center,
            spacing: 8,
            children: [
              ?manualStatusNotice,
              lockoutNotice,
              ?autoSetupSection,
              manualGuide,
            ],
          ),
          // Keep the final guide content scrollable above the fixed actions.
          footer: SizedBox(
            height: bottomActions == null
                ? 0
                : onRemove == null
                ? 56
                : 112,
          ),
        ),
        if (bottomActions case final actions?)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _WifiBottomActionsOverlay(child: actions),
          ),
      ],
    );
  }

  Widget? _statusNotice({
    required bool missingCredentials,
    required bool canSetUp,
    required bool isBusy,
  }) {
    if (missingCredentials) {
      return BackgroundNotice(
        text:
            (data.status == .notLoggedIn
                    ? t.ntutWifi.notLoggedIn
                    : t.ntutWifi.credentialsMissing)
                .spaced,
        noticeType: .warning,
      );
    }

    final pending = data.pendingPromptReason;
    final usedCompat = data.lastProvisioningMode == .compat;
    final permissionAction = onOpenWifiPermissionSettings;
    if (pending != null || permissionAction != null) {
      final (message, noticeType) = switch (pending) {
        _? when !canSetUp => (
          t.ntutWifi.manualUpdateRequired,
          NoticeType.warning,
        ),
        .credentialChanged => (
          t.ntutWifi.compatUpdateRequired,
          NoticeType.warning,
        ),
        .suggestionFallbackRequired => (
          t.ntutWifi.suggestionFallbackRequired,
          NoticeType.warning,
        ),
        null when !canSetUp => (
          t.ntutWifi.permissionRequired,
          NoticeType.warning,
        ),
        null when usedCompat => (
          t.ntutWifi.compatSavedPermission,
          NoticeType.info,
        ),
        null => (t.ntutWifi.compatAvailablePermission, NoticeType.info),
      };
      final showPermissionAction =
          permissionAction != null && (pending == null || !canSetUp);
      return BackgroundNotice(
        text: message.spaced,
        noticeType: noticeType,
        action: showPermissionAction
            ? TextButton.icon(
                onPressed: isBusy ? null : permissionAction,
                icon: const Icon(Icons.settings_outlined),
                label: Text(
                  t.ntutWifi.actions.openWifiPermissionSettings.spaced,
                ),
              )
            : null,
      );
    }

    return usedCompat
        ? ClearNotice(text: t.ntutWifi.compatModeSavedHint.spaced)
        : null;
  }
}

class _WifiAutoSetupSection extends StatelessWidget {
  const _WifiAutoSetupSection({
    required this.automaticUpdate,
    required this.isIos,
    required this.isBusy,
    required this.statusNotice,
    required this.onOpenWifiSettings,
  });

  final bool automaticUpdate;
  final bool isIos;
  final bool isBusy;
  final Widget? statusNotice;
  final VoidCallback? onOpenWifiSettings;

  @override
  Widget build(BuildContext context) {
    final autoSetup = t.ntutWifi.autoSetup;

    return Column(
      crossAxisAlignment: .center,
      spacing: 8,
      children: [
        SectionHeader(title: autoSetup.title.spaced),
        ?statusNotice,
        FeatureCard(
          icon: Icons.sync,
          title:
              (automaticUpdate
                      ? autoSetup.automaticUpdateTitle
                      : autoSetup.confirmUpdateTitle)
                  .spaced,
          description:
              (automaticUpdate
                      ? autoSetup.automaticUpdateDescription
                      : autoSetup.confirmUpdateDescription)
                  .spaced,
        ),
        FeatureCard(
          icon: Icons.wifi_off,
          title: autoSetup.avoidAutoJoinTitle.spaced,
          description:
              (isIos
                      ? '${autoSetup.avoidAutoJoinDescription} ${autoSetup.iosSettingsHint}'
                      : autoSetup.avoidAutoJoinDescription)
                  .spaced,
        ),
        if (onOpenWifiSettings case final onOpen?)
          TextButton.icon(
            onPressed: isBusy ? null : onOpen,
            icon: const Icon(Icons.settings_outlined),
            label: Text(t.ntutWifi.actions.openWifiSettings.spaced),
          ),
      ],
    );
  }
}

class _WifiBottomActions extends StatelessWidget {
  const _WifiBottomActions({
    required this.isBusy,
    required this.isProvisioning,
    required this.isSavingCompat,
    required this.isRemoving,
    required this.showAutoSetup,
    required this.showPrimaryButton,
    required this.primaryAction,
    required this.onRemove,
  });

  final bool isBusy;
  final bool isProvisioning;
  final bool isSavingCompat;
  final bool isRemoving;
  final bool showAutoSetup;
  final bool showPrimaryButton;
  final VoidCallback? primaryAction;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final wifi = t.ntutWifi;

    return Padding(
      padding: const .fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        spacing: 8,
        children: [
          if (showPrimaryButton)
            FilledButton(
              onPressed: isBusy ? null : primaryAction,
              child: Padding(
                padding: const .all(6),
                child: isProvisioning || isSavingCompat
                    ? const _ButtonProgress()
                    : Text(
                        (showAutoSetup
                                ? wifi.addConfiguration
                                : wifi.actions.openWifiSettings)
                            .spaced,
                      ),
              ),
            ),
          if (onRemove case final remove?)
            OutlinedButton(
              onPressed: isBusy ? null : remove,
              child: Padding(
                padding: const .all(6),
                child: isRemoving
                    ? const _ButtonProgress()
                    : Text(wifi.removeConfiguration.spaced),
              ),
            ),
        ],
      ),
    );
  }
}

class _WifiBottomActionsOverlay extends StatelessWidget {
  const _WifiBottomActionsOverlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      clipBehavior: .none,
      children: [
        Positioned.fill(
          top: -48,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: .bottomCenter,
                  end: .topCenter,
                  colors: [
                    backgroundColor,
                    backgroundColor,
                    backgroundColor.withValues(alpha: 0),
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _NtutWifiManualGuide extends StatelessWidget {
  const _NtutWifiManualGuide({
    required this.platform,
    required this.isBusy,
    this.onCopyIdentity,
    this.onCopyPassword,
    this.onOpenWifiSettings,
  });

  final TargetPlatform platform;
  final bool isBusy;
  final VoidCallback? onCopyIdentity;
  final VoidCallback? onCopyPassword;
  final VoidCallback? onOpenWifiSettings;

  @override
  Widget build(BuildContext context) {
    final openSettingsDescription = switch (platform) {
      .iOS => t.ntutWifi.manualGuide.openIos,
      // Default to Android instructions for every non-iOS platform.
      _ => t.ntutWifi.manualGuide.openAndroid,
    };
    final connectDescription = switch (platform) {
      .iOS => t.ntutWifi.manualGuide.trustIos,
      // Default to Android instructions for every non-iOS platform.
      _ => t.ntutWifi.manualGuide.configureAndroid,
    };

    return Column(
      crossAxisAlignment: .center,
      spacing: 8,
      children: [
        SectionHeader(title: t.ntutWifi.manualGuide.title.spaced),
        FeatureCard(
          icon: Icons.wifi_find,
          title: t.ntutWifi.manualGuide.selectNetwork.spaced,
          description: openSettingsDescription.spaced,
        ),
        if (platform == .iOS)
          Text(
            t.ntutWifi.autoSetup.iosSettingsHint.spaced,
            textAlign: .center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          )
        // Default to the Android Wi-Fi settings action for non-iOS platforms.
        else if (onOpenWifiSettings case final onOpen?)
          TextButton.icon(
            onPressed: isBusy ? null : onOpen,
            icon: const Icon(Icons.settings_outlined),
            label: Text(t.ntutWifi.actions.openWifiSettings.spaced),
          ),
        FeatureCard(
          icon: Icons.person_outline,
          title: t.ntutWifi.manualGuide.enterAccount.spaced,
          description: t.ntutWifi.manualGuide.accountHint.spaced,
        ),
        Wrap(
          alignment: .center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (onCopyIdentity case final onCopy?)
              TextButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.content_copy),
                label: Text(t.ntutWifi.manualGuide.copyIdentity.spaced),
              ),
            if (onCopyPassword case final onCopy?)
              TextButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.content_copy),
                label: Text(t.ntutWifi.manualGuide.copyPassword.spaced),
              ),
          ],
        ),
        if (platform == .iOS)
          FeatureCard(
            icon: Icons.verified_user_outlined,
            title: t.ntutWifi.manualGuide.iosJoin.spaced,
            description: connectDescription.spaced,
          )
        // Default to the Android authentication setup card for non-iOS platforms.
        else
          FeatureCard(
            icon: Icons.verified_user_outlined,
            title: t.ntutWifi.manualGuide.connect.spaced,
            description: connectDescription.spaced,
          ),
        FeatureCard(
          icon: Icons.sync,
          title: t.ntutWifi.manualGuide.passwordChangeTitle.spaced,
          description: t.ntutWifi.manualGuide.passwordChangeHint.spaced,
        ),
      ],
    );
  }
}

class _ButtonProgress extends StatelessWidget {
  const _ButtonProgress();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
