// Controller for SignInScreen - All business logic and event handling
// Location: lib/features/auth/view/viewmodel/sign_in_controller.dart

import 'package:afiawellness/features/auth/model/auth_models.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/biometric_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../shared/services/notification_service.dart';
import '../../../../shared/services/supabase_service.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../../core/utils/last_auth_route_helper.dart';
import 'package:easy_localization/easy_localization.dart';

class SignInController {
  final BuildContext context;
  final AuthProvider authProvider;
  final BiometricProvider biometricProvider;

  SignInController({
    required this.context,
    required this.authProvider,
    required this.biometricProvider,
  });

  // ==================== Biometric Authentication ====================

  Future<void> handleBiometricAuth() async {
    if (!biometricProvider.enabled) {
      _showSnack(
        AppStrings.pleaseEnableBiometricLoginFirst.tr(),
        AppColors.warning,
      );
      return;
    }

    final hasCredentials = await biometricProvider.hasSavedCredentials();
    if (!hasCredentials) {
      _showSnack(
        AppStrings.biometricNoSavedCredentials.tr(),
        AppColors.warning,
      );
      return;
    }

    biometricProvider.setLoading(true);

    try {
      final localAuth = LocalAuthentication();
      if (!await localAuth.canCheckBiometrics ||
          !await localAuth.isDeviceSupported()) {
        _showSnack(AppStrings.biometricNotAvailable.tr(), AppColors.error);
        return;
      }

      final authenticated = await localAuth.authenticate(
        localizedReason: AppStrings.biometricAuthReason.tr(),
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!authenticated || !context.mounted) {
        return;
      }

      final ok = await authProvider.restoreSessionFromBiometric();
      if (!context.mounted) {
        return;
      }

      if (ok) {
        if (kDebugMode) {
          debugPrint('Biometric session restored; navigating to home');
        }
        await LastAuthRouteHelper.clearLastAuthRoute();
        context.go(AppRoutes.home);
        return;
      }

      final provider = await authProvider.getSavedProviderType();
      if (kDebugMode) {
        debugPrint('JWT expired, re-auth via ${provider.name}');
      }

      if (provider == AuthProviderType.google) {
        _showSnack(
          AppStrings.reauthenticatingWithGoogle.tr(),
          AppColors.primaryBlue,
          seconds: 3,
        );
        await launchOAuth(isGoogle: true);
      } else if (provider == AuthProviderType.apple) {
        _showSnack(
          AppStrings.reauthenticatingWithApple.tr(),
          AppColors.primaryBlue,
          seconds: 3,
        );
        await launchOAuth(isGoogle: false);
      } else {
        _showSnack(AppStrings.biometricSignInFailed.tr(), AppColors.warning);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Biometric error: $e');
      }
      _showSnack(
        '${AppStrings.errorOccurred.tr()}: ${e.toString()}',
        AppColors.error,
      );
    } finally {
      if (context.mounted) {
        biometricProvider.setLoading(false);
      }
    }
  }

  // ==================== OAuth Authentication ====================

  Future<void> launchOAuth({required bool isGoogle}) async {
    final ok = isGoogle
        ? await authProvider.signInWithGoogle(intent: OAuthIntent.signin)
        : await authProvider.signInWithApple(intent: OAuthIntent.signin);

    if (!ok || !context.mounted) {
      if (!ok && authProvider.errorMessage != null) {
        _showSnack(authProvider.errorMessage!, AppColors.error);
      }
      return;
    }

    context.go(AppRoutes.loading);
  }

  // ==================== Email Sign In ====================

  Future<void> handleEmailSignIn({
    required String email,
    required String password,
  }) async {
    final success = await authProvider.signInWithEmail(
      email: email.trim(),
      password: password,
    );

    if (!context.mounted) return;

    if (!success) {
      showErrorMessage(authProvider.errorMessage ?? AppStrings.failed.tr());
      return;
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

    await LastAuthRouteHelper.clearLastAuthRoute();

    // Navigate based on verification status
    final currentUser = SupabaseService.auth.currentUser;
    final provider = (currentUser?.appMetadata['provider']?.toString() ?? '')
        .toLowerCase();
    final isEmailProvider = provider.isEmpty || provider == 'email';
    final isVerified = currentUser?.emailConfirmedAt != null;

    if (isEmailProvider && !isVerified) {
      context.go(AppRoutes.emailVerification);
    } else {
      context.go(AppRoutes.home);
    }
  }

  /// Returns whether the biometric login button should be shown.
  Future<bool> canShowBiometricButton() async {
    if (!biometricProvider.enabled) return false;
    final savedEmail = await biometricProvider.getSavedEmail();
    final storedValid = await biometricProvider.validateStoredCredentials();
    return savedEmail != null && storedValid;
  }

  // ==================== Helper Methods ====================

  void _showSnack(String msg, Color color, {int seconds = 3}) {
    if (!context.mounted) return;
    NotificationService.show(
      context,
      msg,
      backgroundColor: color,
      duration: Duration(seconds: seconds),
    );
  }

  void showErrorMessage(String errorMessage) {
    final msg = errorMessage == AppStrings.pleaseSignUpFirst
        ? AppStrings.pleaseSignUpFirst.tr()
        : errorMessage == AppStrings.invalidLoginCredentials
        ? AppStrings.invalidLoginCredentials.tr()
        : errorMessage == AppStrings.pleaseVerifyEmail
        ? AppStrings.pleaseVerifyEmail.tr()
        : errorMessage;

    if (msg.isNotEmpty) {
      NotificationService.show(context, msg, backgroundColor: AppColors.error);
    }
  }
}
