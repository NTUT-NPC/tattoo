import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/components/feature_card.dart';
import 'package:tattoo/components/notices.dart';
import 'package:tattoo/components/section_header.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_wifi.dart';
import 'package:tattoo/repositories/campus_wifi_repository.dart';
import 'package:tattoo/screens/main/profile/ntut_wifi_android_guide.dart';
import 'package:tattoo/screens/main/profile/ntut_wifi_ios_guide.dart';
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
  Ntut8021xRemovalStatus? _lastRemovalStatus;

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
      _lastRemovalStatus = null;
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

    setState(() {
      _lastRemovalStatus = null;
    });
    Ntut8021xRemovalStatus status;
    try {
      status = await ref.read(campusWifiRepositoryProvider).removeNtut8021x();
    } catch (_) {
      status = .failed;
    }
    if (!mounted) return;
    setState(() {
      _isRemoving = false;
      _lastRemovalStatus = status;
    });
    ref.invalidate(ntutWifiAssistantProvider);
    _showMessage(_removalSnackBarMessage(status));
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
            removalStatus: _lastRemovalStatus,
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

String _removalSnackBarMessage(Ntut8021xRemovalStatus status) {
  return switch (status) {
    .removed => t.ntutWifi.removal.snackbar.removed,
    .removalRequested => t.ntutWifi.removal.snackbar.requested,
    .manualRemovalRequired => t.ntutWifi.removal.snackbar.manualRequired,
    .unsupportedPlatform => t.ntutWifi.removal.snackbar.unsupported,
    .failed => t.ntutWifi.removal.snackbar.failed,
  };
}

class _AssistantBody extends StatelessWidget {
  const _AssistantBody({
    required this.data,
    required this.isProvisioning,
    required this.isSavingCompat,
    required this.isRemoving,
    this.removalStatus,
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
  final Ntut8021xRemovalStatus? removalStatus;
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
    final guide = t.ntutWifi.manualGuide;

    final wifi = t.ntutWifi;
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
    final subtitle = switch (capabilities) {
      _ when showAutoSetup => wifi.description,
      _ when isIos => wifi.ios.deviceRequired,
      _ when capabilities.isLegacyAndroidManualOnly => wifi.legacyManualOnly,
      _ when onOpenWifiPermissionSettings != null => wifi.manualOnlyPermission,
      _ => wifi.unsupportedPlatform,
    };
    final statusNotice = _statusNotice(
      missingCredentials: missingCredentials,
      canSetUp: setupAction != null,
      isBusy: isBusy,
    );

    return Column(
      children: [
        Expanded(
          child: ShowcaseShell(
            icon: Icon(Icons.wifi, color: theme.colorScheme.primary),
            title: wifi.connectTitle.spaced,
            subtitle: subtitle.spaced,
            body: Column(
              crossAxisAlignment: .stretch,
              spacing: 8,
              children: [
                if (showAutoSetup) ...[
                  Padding(
                    padding: const .symmetric(horizontal: 24),
                    child: SectionHeader(title: wifi.autoSetup.title.spaced),
                  ),
                  FeatureCard(
                    icon: Icons.sync,
                    title:
                        (automaticUpdate
                                ? wifi.autoSetup.automaticUpdateTitle
                                : wifi.autoSetup.confirmUpdateTitle)
                            .spaced,
                    description:
                        (automaticUpdate
                                ? wifi.autoSetup.automaticUpdateDescription
                                : wifi.autoSetup.confirmUpdateDescription)
                            .spaced,
                  ),
                  FeatureCard(
                    icon: Icons.wifi_off,
                    title: wifi.autoSetup.avoidAutoJoinTitle.spaced,
                    description:
                        (isIos
                                ? '${wifi.autoSetup.avoidAutoJoinDescription} ${wifi.autoSetup.iosSettingsHint}'
                                : wifi.autoSetup.avoidAutoJoinDescription)
                            .spaced,
                  ),
                  if (onOpenWifiSettings case final onOpen?)
                    Center(
                      child: TextButton.icon(
                        onPressed: isBusy ? null : onOpen,
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(wifi.actions.openWifiSettings.spaced),
                      ),
                    ),
                ],
                ?statusNotice,
                if (removalStatus case final status?)
                  if (status == .failed)
                    BackgroundNotice(
                      text: _removalMessage(status).spaced,
                      noticeType: .error,
                    )
                  else
                    ClearNotice(text: _removalMessage(status).spaced),
                BackgroundNotice(
                  text: wifi.accountLockoutWarning.spaced,
                  noticeType: .warning,
                ),
                switch (theme.platform) {
                  .iOS => NtutWifiIosGuide(
                    onCopyIdentity: onCopyIdentity,
                    onCopyPassword: onCopyPassword,
                  ),
                  _ => NtutWifiAndroidGuide(
                    androidSdkInt: data.capabilities.androidSdkInt,
                    onCopyIdentity: onCopyIdentity,
                    onCopyPassword: onCopyPassword,
                  ),
                },
                if (!data.canRemoveConfiguration &&
                    (data.lastProvisioningMode == .compat ||
                        data.screenMode == .manualOnly ||
                        data.canUseCompatMode))
                  Padding(
                    padding: const .symmetric(horizontal: 24),
                    child: Text(
                      guide.removeManually.spaced,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            footer: const SizedBox.shrink(),
          ),
        ),
        if (showPrimaryButton || onRemove != null)
          Stack(
            clipBehavior: .none,
            children: [
              Positioned.fill(
                // Paint the fade past the shell's bottom padding so it
                // overlaps the scrolling content above the fixed buttons.
                top: -48,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: .bottomCenter,
                        end: .topCenter,
                        colors: [
                          theme.scaffoldBackgroundColor,
                          theme.scaffoldBackgroundColor,
                          theme.scaffoldBackgroundColor.withValues(alpha: 0),
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const .fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: .stretch,
                  mainAxisSize: .min,
                  spacing: 8,
                  children: [
                    if (showPrimaryButton)
                      FilledButton(
                        onPressed: isBusy
                            ? null
                            : showAutoSetup
                            ? setupAction
                            : onOpenWifiSettings,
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
                    if (onRemove case final onRemove?)
                      OutlinedButton(
                        onPressed: isBusy ? null : onRemove,
                        child: Padding(
                          padding: const .all(6),
                          child: isRemoving
                              ? const _ButtonProgress()
                              : Text(t.ntutWifi.removeConfiguration.spaced),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget? _statusNotice({
    required bool missingCredentials,
    required bool canSetUp,
    required bool isBusy,
  }) {
    final wifi = t.ntutWifi;
    if (missingCredentials) {
      return BackgroundNotice(
        text:
            (data.status == .notLoggedIn
                    ? wifi.notLoggedIn
                    : wifi.credentialsMissing)
                .spaced,
        noticeType: .warning,
      );
    }

    final pending = data.pendingPromptReason;
    final usedCompat = data.lastProvisioningMode == .compat;
    final permissionAction = onOpenWifiPermissionSettings;
    if (pending != null || permissionAction != null) {
      final (message, noticeType) = switch (pending) {
        _? when !canSetUp => (wifi.manualUpdateRequired, NoticeType.warning),
        .credentialChanged => (wifi.compatUpdateRequired, NoticeType.warning),
        .suggestionFallbackRequired => (
          wifi.suggestionFallbackRequired,
          NoticeType.warning,
        ),
        null when !canSetUp => (wifi.permissionRequired, NoticeType.warning),
        null when usedCompat => (wifi.compatSavedPermission, NoticeType.info),
        null => (wifi.compatAvailablePermission, NoticeType.info),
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
                label: Text(wifi.actions.openWifiPermissionSettings.spaced),
              )
            : null,
      );
    }

    return usedCompat
        ? ClearNotice(text: wifi.compatModeSavedHint.spaced)
        : null;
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
