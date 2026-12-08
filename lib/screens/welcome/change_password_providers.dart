import 'package:riverpod/riverpod.dart';
import 'package:tattoo/i18n/strings.g.dart';
import 'package:tattoo/models/login_exception.dart';
import 'package:tattoo/repositories/auth_repository.dart';

class ChangePasswordState {
  final bool isLoading;
  final String? errorMessage;
  final bool currentHasError;
  final bool newHasError;
  final bool confirmHasError;

  const ChangePasswordState({
    this.isLoading = false,
    this.errorMessage,
    this.currentHasError = false,
    this.newHasError = false,
    this.confirmHasError = false,
  });

  ChangePasswordState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? currentHasError,
    bool? newHasError,
    bool? confirmHasError,
  }) {
    return ChangePasswordState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      currentHasError: currentHasError ?? this.currentHasError,
      newHasError: newHasError ?? this.newHasError,
      confirmHasError: confirmHasError ?? this.confirmHasError,
    );
  }
}

final changePasswordProvider =
    NotifierProvider<ChangePasswordNotifier, ChangePasswordState>(
      ChangePasswordNotifier.new,
    );

class ChangePasswordNotifier extends Notifier<ChangePasswordState> {
  @override
  ChangePasswordState build() {
    return const ChangePasswordState();
  }

  void clearErrors() {
    if (state.errorMessage != null ||
        state.currentHasError ||
        state.newHasError ||
        state.confirmHasError) {
      state = const ChangePasswordState();
    }
  }

  String? _validatePasswordRules(String password, String? studentId) {
    if (password.length < 8 || password.length > 14) {
      return t.changePassword.errors.invalidLength;
    }

    final hasUpper = password.contains(RegExp(r'[A-Z]'));
    final hasLower = password.contains(RegExp(r'[a-z]'));
    final hasDigit = password.contains(RegExp(r'[0-9]'));
    final hasSymbol = password.contains(RegExp(r'[^a-zA-Z0-9]'));

    if (!hasUpper || !hasLower || !hasDigit || !hasSymbol) {
      return t.changePassword.errors.invalidComplexity;
    }

    if (studentId != null) {
      final normalizedPassword = password.toLowerCase().trim();
      final normalizedStudentId = studentId.toLowerCase().trim();
      if (normalizedStudentId.isNotEmpty &&
          normalizedPassword.contains(normalizedStudentId)) {
        return t.changePassword.errors.sameAsUsername;
      }
    }

    return null;
  }

  Future<bool> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
    String? loginUsername,
  }) async {
    if (state.isLoading) return false;

    if (currentPassword.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      state = ChangePasswordState(
        errorMessage: t.changePassword.errors.emptyFields,
        currentHasError: currentPassword.isEmpty,
        newHasError: newPassword.isEmpty,
        confirmHasError: confirmPassword.isEmpty,
      );
      return false;
    }

    if (newPassword != confirmPassword) {
      state = ChangePasswordState(
        errorMessage: t.changePassword.errors.mismatch,
        newHasError: true,
        confirmHasError: true,
      );
      return false;
    }

    state = state.copyWith(
      isLoading: true,
      currentHasError: false,
      newHasError: false,
      confirmHasError: false,
    );

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final studentId =
          loginUsername ?? (await authRepo.getLocalUser())?.studentId;
      if (_validatePasswordRules(newPassword, studentId) case final error?) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error,
          newHasError: true,
          confirmHasError: true,
        );
        return false;
      }
      await authRepo.changePassword(
        currentPassword,
        newPassword,
        loginUsername: loginUsername,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: t.changePassword.errors.failed(error: _errorMessageOf(e)),
        currentHasError: true,
        newHasError: true,
        confirmHasError: true,
      );
      return false;
    }
  }

  String _errorMessageOf(Object e) {
    if (e case LoginException(failure: .wrongCredentials)) {
      return t.changePassword.errors.server.authFailed;
    }
    final str = e.toString();
    final cleanMsg = str.startsWith('Exception: ')
        ? str.substring('Exception: '.length)
        : str;

    if (cleanMsg.contains('身分驗證 失敗') ||
        cleanMsg.contains('Identity verification Fail')) {
      return t.changePassword.errors.server.authFailed;
    }
    if (cleanMsg.contains('密碼修改有誤。密碼於「1」天內不得再修改。請重新輸入。')) {
      return t.changePassword.errors.server.minAge;
    }
    if (cleanMsg.contains('密碼修改有誤。密碼不得與前「3」次相同。請重新輸入。')) {
      return t.changePassword.errors.server.historyRepeat;
    }
    if (cleanMsg.contains('帳號') && cleanMsg.contains('相同')) {
      return t.changePassword.errors.server.sameAsUsername;
    }
    if (cleanMsg.contains('密碼長度') ||
        (cleanMsg.contains('字元') && cleanMsg.contains('8'))) {
      return t.changePassword.errors.server.length;
    }
    if (cleanMsg.contains('複雜性') ||
        cleanMsg.contains('大小寫') ||
        cleanMsg.contains('符號')) {
      return t.changePassword.errors.server.complexity;
    }

    return cleanMsg;
  }
}
