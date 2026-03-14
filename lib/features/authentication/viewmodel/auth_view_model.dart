import 'package:afiawellness/core/config/app_routes.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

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

  AuthViewModel({
    required this.authProvider,
    required this.biometricProvider,
  });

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

    // Save biometric credentials if enabled
    final session = SupabaseService.auth.currentSession;
    final rt = session?.refreshToken;
    if (biometricProvider.enabled) {
      await biometricProvider.saveIfAvailable(
        email: email.trim(),
        accessToken: session?.accessToken,
        refreshToken: rt,
      );
    }

    // Determine where to navigate next
    final currentUser = SupabaseService.auth.currentUser;
    final provider =
        (currentUser?.appMetadata['provider']?.toString() ?? '').toLowerCase();
    final isEmailProvider = provider.isEmpty || provider == 'email';
    final isVerified = currentUser?.emailConfirmedAt != null;

    final targetRoute = (isEmailProvider && !isVerified)
        ? AppRoutes.emailVerification
        : AppRoutes.home;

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
        localizedReason: AppStrings.biometricAuthReason,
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
        return AuthActionResult(success: true, navigateTo: AppRoutes.home);
      }

      final provider = await authProvider.getSavedProviderType();
      if (provider == AuthProviderType.google) {
        return AuthActionResult(
          success: false,
          message: AppStrings.reauthenticatingWithGoogle,
        );
      } else if (provider == AuthProviderType.apple) {
        return AuthActionResult(
          success: false,
          message: AppStrings.reauthenticatingWithApple,
        );
      }

      await biometricProvider.clearSavedCredentials();
      return AuthActionResult(
        success: false,
        message: AppStrings.sessionExpiredPleaseSignInPassword,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Biometric error: $e');
      return AuthActionResult(
        success: false,
        message: AppStrings.unexpectedError,
      );
    } finally {
      biometricProvider.setLoading(false);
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
        ? AppRoutes.home
        : AppRoutes.emailVerification;

    return AuthActionResult(success: true, navigateTo: nextRoute);
  }

  Future<String?> passwordRecoveryRedirectRoute() async {
    if (!authProvider.isPasswordRecovery) return null;

    authProvider.clearPasswordRecoveryFlag();
    return AppRoutes.updatePassword;
  }

  Future<AuthActionResult> handleOAuth({required bool isGoogle}) async {
    final ok = isGoogle
        ? await authProvider.signInWithGoogle(intent: OAuthIntent.signin)
        : await authProvider.signInWithApple(intent: OAuthIntent.signin);

    if (!ok) {
      return AuthActionResult(
        success: false,
        message: authProvider.errorMessage,
      );
    }

    return AuthActionResult(success: true, navigateTo: AppRoutes.loading);
  }

  Future<bool> canShowBiometricButton() async {
    if (!biometricProvider.enabled) return false;
    final savedEmail = await biometricProvider.getSavedEmail();
    final storedValid = await biometricProvider.validateStoredCredentials();
    return savedEmail != null && storedValid;
  }
}
