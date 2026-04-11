import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:easy_localization/easy_localization.dart';

import '../model/auth_models.dart';
import 'auth_action_result.dart';
import 'auth_provider.dart';
import 'biometric_provider.dart';

/// ViewModel for authentication screens.
///
/// Provides only UI-facing actions and coordinates business logic via the
/// underlying [AuthProvider] and [BiometricProvider].
///
/// Views should call methods on this class and then react to the returned
/// [AuthActionResult] without containing business logic themselves.
class AuthViewModel extends ChangeNotifier {
  final AuthProvider authProvider;
  final BiometricProvider biometricProvider;

  String? _emailFieldError;
  String? _passwordFieldError;

  String? get emailFieldError => _emailFieldError;
  String? get passwordFieldError => _passwordFieldError;

  AuthViewModel({required this.authProvider, required this.biometricProvider});

  void clearFieldErrors() {
    if (_emailFieldError == null && _passwordFieldError == null) return;
    _emailFieldError = null;
    _passwordFieldError = null;
    notifyListeners();
  }

  void clearEmailFieldError() {
    if (_emailFieldError == null) return;
    _emailFieldError = null;
    notifyListeners();
  }

  void clearPasswordFieldError() {
    if (_passwordFieldError == null) return;
    _passwordFieldError = null;
    notifyListeners();
  }

  bool applySignInFieldError(String? messageKey) {
    if (messageKey == null || messageKey.isEmpty) return false;

    final normalized = messageKey.toLowerCase();
    if (messageKey == AppStrings.signInEmailNotFound ||
        messageKey == AppStrings.pleaseSignUpFirst ||
        normalized.contains('email not found') ||
        normalized.contains('no account')) {
      _emailFieldError = messageKey.tr();
      _passwordFieldError = null;
      notifyListeners();
      return true;
    }

    if (messageKey == AppStrings.signInPasswordIncorrect ||
        messageKey == AppStrings.invalidLoginCredentials ||
        normalized.contains('incorrect password') ||
        normalized.contains('invalid login credentials') ||
        normalized.contains('wrong password')) {
      _passwordFieldError = AppStrings.signInPasswordIncorrect.tr();
      _emailFieldError = null;
      notifyListeners();
      return true;
    }

    return false;
  }

  Future<AuthActionResult> handleEmailSignIn({
    required String email,
    required String password,
  }) async {
    final success = await authProvider.signInWithEmail(
      email: email.trim(),
      password: password,
    );

    if (!success) {
      return AuthActionResult(
        success: false,
        message: authProvider.errorMessage ?? AppStrings.failed,
      );
    }

    final session = SupabaseService.auth.currentSession;
    if (session != null && biometricProvider.enabled) {
      await biometricProvider.saveIfAvailable(
        email: email.trim(),
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );
      await biometricProvider.reload();
    }

    // Determine where to navigate next
    final currentUser = SupabaseService.auth.currentUser;
    final provider = (currentUser?.appMetadata['provider']?.toString() ?? '')
        .toLowerCase();
    final isEmailProvider = provider.isEmpty || provider == 'email';
    final isVerified = currentUser?.emailConfirmedAt != null;

    final targetRoute = (isEmailProvider && !isVerified)
        ? AppRoutes.emailVerification
      : AppRoutes.wearablesSetup;

    return AuthActionResult(success: true, navigateTo: targetRoute);
  }

  Future<AuthActionResult> handleBiometricSignIn() async {
    if (!biometricProvider.enabled) {
      return AuthActionResult(
        success: false,
        message: AppStrings.pleaseEnableBiometricLoginFirst,
      );
    }

    final hasCredentials = await biometricProvider.hasSavedCredentials();
    if (!hasCredentials) {
      return AuthActionResult(
        success: false,
        message: AppStrings.biometricNoSavedCredentials,
      );
    }

    biometricProvider.setLoading(true);

    try {
      final localAuth = LocalAuthentication();
      if (!await localAuth.canCheckBiometrics ||
          !await localAuth.isDeviceSupported()) {
        return AuthActionResult(
          success: false,
          message: AppStrings.biometricNotAvailable,
        );
      }

      final authenticated = await localAuth.authenticate(
        localizedReason: AppStrings.biometricAuthReason.tr(),
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!authenticated) {
        return AuthActionResult(success: false);
      }

      final ok = await authProvider.restoreSessionFromBiometric();
      if (ok) {
        await LastAuthRouteHelper.clearLastAuthRoute();
        return AuthActionResult(
          success: true,
          message: AppStrings.biometricSuccessTitle,
          navigateTo: AppRoutes.loading,
        );
      }

      await biometricProvider.reload();

      if (kDebugMode) {
        debugPrint(
          'Biometric restore failed; OAuth fallback disabled for biometric action.',
        );
      }
      return AuthActionResult(
        success: false,
        message: AppStrings.biometricSessionUnavailable,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Biometric error: $e');
      return AuthActionResult(
        success: false,
        message: AppStrings.unexpectedError,
      );
    } finally {
      biometricProvider.setLoading(false);
      if (kDebugMode) {
        debugPrint('Biometric sign-in completed');
      }
    }
  }

  Future<AuthActionResult> handleSignUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (!authProvider.acceptedTerms) {
      return AuthActionResult(
        success: false,
        message: AppStrings.pleaseAgreeToTerms,
      );
    }

    final ok = await authProvider.signUpWithEmail(
      email: email.trim(),
      password: password,
      fullName: fullName.trim(),
    );

    if (!ok) {
      return AuthActionResult(
        success: false,
        message: authProvider.errorMessage,
      );
    }

    await LastAuthRouteHelper.clearLastAuthRoute();

    final nextRoute = authProvider.isAuthenticated
      ? AppRoutes.wearablesSetup
        : AppRoutes.emailVerification;

    return AuthActionResult(success: true, navigateTo: nextRoute);
  }

  Future<String?> passwordRecoveryRedirectRoute() async {
    if (!authProvider.isPasswordRecovery) return null;

    authProvider.clearPasswordRecoveryFlag();
    return AppRoutes.updatePassword;
  }

  Future<AuthActionResult> handleOAuth({required bool isGoogle}) async {
    await LastAuthRouteHelper.setLastAuthRoute(AppRoutes.signin);

    final ok = isGoogle
        ? await authProvider.signInWithGoogle(intent: OAuthIntent.signin)
        : await authProvider.signInWithApple(intent: OAuthIntent.signin);

    if (!ok) {
      return AuthActionResult(
        success: false,
        message: authProvider.errorMessage,
      );
    }

    return AuthActionResult(
      success: true,
      navigateTo: AppRoutes.loading,
    );
  }

  Future<bool> canShowBiometricButton() async {
    if (!biometricProvider.enabled) return false;
    return await biometricProvider.validateStoredCredentials();
  }
}
