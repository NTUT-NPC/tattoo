import 'package:dio/dio.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tattoo/components/notices.dart';
import 'package:tattoo/components/secure_screen.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/campus_wifi.dart';
import 'package:tattoo/models/login_exception.dart';
import 'package:tattoo/repositories/auth_repository.dart';
import 'package:tattoo/repositories/campus_wifi_repository.dart';
import 'package:tattoo/repositories/preferences_repository.dart';
import 'package:tattoo/router/app_router.dart';
import 'package:tattoo/services/demo_mode.dart';
import 'package:tattoo/utils/auto_spacing.dart';
import 'package:tattoo/utils/launch_url.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  String? _errorMessage;
  bool _usernameHasError = false;
  bool _passwordHasError = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // Show an inline error if the user was redirected here due to auth failure.
    // Clear after reading — deferred to avoid modifying providers during build.
    final exception = ref.read(loginExceptionProvider);
    if (exception == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(loginExceptionProvider.notifier).set(null);
    });
    final message = switch (exception.failure) {
      .passwordExpired => t.login.errors.passwordExpired,
      .credentialsMissing ||
      .wrongCredentials ||
      .unknown => t.errors.credentialsInvalid,
      _ => t.errors.sessionExpired,
    };
    _setError(message);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  // State management

  void _clearErrors() {
    if (_errorMessage != null || _usernameHasError || _passwordHasError) {
      setState(() {
        _errorMessage = null;
        _usernameHasError = false;
        _passwordHasError = false;
      });
    }
  }

  void _setError(
    String message, {
    bool username = false,
    bool password = false,
  }) {
    setState(() {
      _errorMessage = message;
      _usernameHasError = username;
      _passwordHasError = password;
      _isLoading = false;
    });
  }

  void _setLoading(bool loading) {
    setState(() {
      _isLoading = loading;
      if (loading) {
        _errorMessage = null;
        _usernameHasError = false;
        _passwordHasError = false;
      }
    });
  }

  // Actions

  Future<void> _attemptLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    // Validate input
    final isDemo = isDemoCredentials(username, password);
    if (!isDemo) {
      if (username.isEmpty || password.trim().isEmpty) {
        _setError(
          t.login.errors.emptyFields,
          username: username.isEmpty,
          password: password.trim().isEmpty,
        );
        return;
      }
      if (username.contains('@') || username.startsWith('t')) {
        _setError(t.login.errors.useStudentId, username: true);
        return;
      }
    }

    _setLoading(true);
    FocusScope.of(context).unfocus();

    // Sync isDemoProvider to the current attempt's credentials so the
    // AuthRepository instance and its services match before login runs.
    // Also clears stale demo state from a previous failed demo attempt.
    ref.read(isDemoProvider.notifier).set(isDemo);

    try {
      await ref.read(authRepositoryProvider).login(username, password);
      if (!mounted) return;
      try {
        await _handlePendingNtutWifiPrompt();
      } catch (error) {
        debugPrint('Error handling pending NTUT Wi-Fi prompt: $error');
        if (mounted) {
          _showMessage(t.ntutWifi.provisioning.failed);
        }
      }
      if (!mounted) return;
      // A pending widget destination is applied by the router's auth gate,
      // which redirects away from this landing route while one is held.
      final landingLocation = await resolveLandingLocation(
        ref.read(preferencesRepositoryProvider),
      );
      if (mounted) context.go(landingLocation);
    } on DioException {
      if (mounted) _setError(t.errors.connectionFailed);
    } on LoginException catch (e) {
      if (mounted) {
        switch (e.failure) {
          case .wrongCredentials:
            _setError(
              t.login.errors.wrongCredentials,
              username: true,
              password: true,
            );
          case .accountLocked:
            _setError(t.login.errors.accountLocked);
          case .passwordExpired:
            _setError(t.login.errors.passwordExpired);
            _passwordController.clear();
            context.push(AppRoutes.changePassword, extra: username);
          case .mobileVerificationRequired:
            _setError(t.login.errors.mobileVerificationRequired);
          case _:
            _setError(
              t.login.errors.loginFailed,
              username: true,
              password: true,
            );
        }
      }
    } catch (error, stackTrace) {
      // Logged because this branch hides post-authentication failures behind a
      // generic credential error, which is indistinguishable from a rejection.
      debugPrint('Login failed after authentication: $error\n$stackTrace');
      if (mounted) {
        _setError(t.login.errors.loginFailed, username: true, password: true);
      }
    }
  }

  Future<void> _handlePendingNtutWifiPrompt() async {
    final prompt = await ref
        .read(campusWifiRepositoryProvider)
        .consumePendingImmediatePrompt();
    if (!mounted || prompt == null) return;

    final updateNow = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.ntutWifi.compatPrompt.title),
        content: Text(
          switch (prompt.reason) {
            Ntut8021xPendingPromptReason.credentialChanged =>
              t.ntutWifi.compatPrompt.credentialChanged,
            Ntut8021xPendingPromptReason.suggestionFallbackRequired =>
              t.ntutWifi.compatPrompt.suggestionFallbackRequired,
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(t.ntutWifi.compatPrompt.later),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.ntutWifi.compatPrompt.updateNow),
          ),
        ],
      ),
    );
    if (!mounted || updateNow != true) return;

    final result = await ref
        .read(campusWifiRepositoryProvider)
        .saveNtut8021xToSystem(
          identity: prompt.identity,
          password: prompt.password,
        );
    if (!mounted) return;
    _showMessage(_compatPromptResultMessage(result));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _compatPromptResultMessage(Ntut8021xProvisioningResult result) {
    return switch (result.status) {
      Ntut8021xProvisioningStatus.compatSuccess =>
        t.ntutWifi.provisioning.compatSuccess,
      Ntut8021xProvisioningStatus.configured =>
        t.ntutWifi.ios.configured.spaced,
      Ntut8021xProvisioningStatus.cancelled => t.ntutWifi.ios.cancelled.spaced,
      Ntut8021xProvisioningStatus.alreadyAssociated =>
        t.ntutWifi.ios.alreadyAssociated.spaced,
      Ntut8021xProvisioningStatus.compatAlreadyExists =>
        t.ntutWifi.provisioning.compatAlreadyExists,
      Ntut8021xProvisioningStatus.compatCancelled =>
        t.ntutWifi.provisioning.compatCancelled,
      Ntut8021xProvisioningStatus.compatFailed =>
        t.ntutWifi.provisioning.compatFailed,
      _ => t.ntutWifi.provisioning.failed,
    };
  }

  // UI helpers

  InputDecoration _inputDecoration(String hintText, {bool hasError = false}) {
    final theme = Theme.of(context);
    final surfaceColor = theme.colorScheme.surfaceContainerHighest;
    final errorColor = theme.colorScheme.error;
    final primaryColor = theme.colorScheme.primary;

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: theme.textTheme.bodyMedium?.color?.withAlpha(150),
        fontWeight: .w500,
      ),
      border: OutlineInputBorder(borderRadius: .circular(50)),
      enabledBorder: OutlineInputBorder(
        borderRadius: .circular(50),
        borderSide: BorderSide(color: hasError ? errorColor : surfaceColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: .circular(50),
        borderSide: BorderSide(
          color: hasError ? errorColor : primaryColor,
          width: 2,
        ),
      ),
      contentPadding: const .symmetric(horizontal: 24, vertical: 16),
      filled: true,
      fillColor: surfaceColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SecureScreen(
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: .translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: Padding(
                        padding: const .all(16.0),
                        child: Column(
                          mainAxisSize: .min,
                          spacing: 24,
                          children: [
                            // Welcome title
                            Text.rich(
                              TextSpan(
                                text: '${t.login.welcomeLine1}\n',
                                children: [
                                  TextSpan(
                                    text: t.login.welcomeLine2,
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: .w800,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                              textAlign: .center,
                            ),

                            // Login instruction
                            Text.rich(
                              t.login.instruction(
                                portalLink: (text) => TextSpan(
                                  text: text,
                                  style: const TextStyle(
                                    decoration: .underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => launchUrl(
                                      .parse('https://nportal.ntut.edu.tw'),
                                    ),
                                ),
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 16,
                                height: 1.6,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              textAlign: .center,
                            ),

                            // Login form
                            AutofillGroup(
                              child: Column(
                                mainAxisAlignment: .center,
                                spacing: 16,
                                children: [
                                  TextField(
                                    controller: _usernameController,
                                    focusNode: _usernameFocusNode,
                                    maxLines: 1,
                                    enabled: !_isLoading,
                                    decoration: _inputDecoration(
                                      t.login.studentId,
                                      hasError: _usernameHasError,
                                    ),
                                    autofillHints: const [
                                      AutofillHints.username,
                                    ],
                                    textInputAction: .next,
                                    onSubmitted: (_) =>
                                        _passwordFocusNode.requestFocus(),
                                    onChanged: (_) => _clearErrors(),
                                  ),
                                  TextField(
                                    controller: _passwordController,
                                    focusNode: _passwordFocusNode,
                                    maxLines: 1,
                                    enabled: !_isLoading,
                                    decoration: _inputDecoration(
                                      t.login.password,
                                      hasError: _passwordHasError,
                                    ),
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    obscureText: true,
                                    textInputAction: .done,
                                    onSubmitted: (_) => _attemptLogin(),
                                    onChanged: (_) => _clearErrors(),
                                  ),
                                ],
                              ),
                            ),

                            // Error message
                            if (_errorMessage case final errorMessage?)
                              Text(
                                errorMessage,
                                textAlign: .center,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                  fontWeight: .w600,
                                ),
                              ),

                            // Login button
                            SizedBox(
                              width: .infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: theme.colorScheme.onPrimary,
                                ),
                                onPressed: _isLoading ? null : _attemptLogin,
                                child: Padding(
                                  padding: const .all(6.0),
                                  child: _isLoading
                                      ? SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                        )
                                      : Text(t.login.loginButton),
                                ),
                              ),
                            ),

                            // Privacy notice
                            ClearNoticeVertical(
                              text: t.login.privacyNotice(
                                privacyPolicy: (text) => TextSpan(
                                  text: text,
                                  style: const TextStyle(
                                    decoration: .underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () => launchUrl(
                                      .parse(
                                        t.about.privacyPolicyUrl,
                                      ),
                                    ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
