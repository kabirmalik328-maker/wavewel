// Controller for EmailVerificationScreen - All business logic
// Location: lib/features/auth/view/viewmodel/email_verification_controller.dart

import 'dart:async';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/email_verification_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../shared/services/notification_service.dart';
import '../../../../shared/services/sahha_service.dart';
import '../../../../shared/services/supabase_service.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../../core/utils/last_auth_route_helper.dart';
import '../../../../core/utils/wearable_setup_helper.dart';

class EmailVerificationController {
  final BuildContext context;
  final AuthProvider authProvider;
  final EmailVerificationProvider verificationProvider;
  StreamSubscription? _authSubscription;

  EmailVerificationController({
    required this.context,
    required this.authProvider,
    required this.verificationProvider,
  });

  // ==================== Lifecycle ====================

  void initAuthListener() {
    _authSubscription = SupabaseService.auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      if (user != null && user.emailConfirmedAt != null && context.mounted) {
        _authSubscription?.cancel();
        navigateToHome();
      }
    });
  }

  void dispose() {
    _authSubscription?.cancel();
  }

  // ==================== Navigation ====================

  void navigateToHome() {
    AuthProvider.oauthInProgress = false;
    authProvider.clearOAuthIntent();
    LastAuthRouteHelper.clearLastAuthRoute();
    if (context.mounted) context.go(AppRoutes.wearablesSetup);
    triggerSahhaFetch();
  }

  void triggerSahhaFetch() {
    Future.delayed(const Duration(milliseconds: 1000), () async {
      try {
        final user = SupabaseService.currentUser;
        if (user == null) {
          return;
        }

        final setupComplete = await WearableSetupHelper.isSetupComplete(
          user.id,
          allowNativePermissionCheck: false,
        );
        if (!setupComplete) {
          if (kDebugMode) {
            debugPrint(
              'Skipping Sahha auto-fetch until wearable setup is completed.',
            );
          }
          return;
        }

        final now = DateTime.now();
        final start = now.subtract(const Duration(days: 7));
        String fmt(DateTime d) =>
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

        await SahhaDataService.fetchAndSaveAll(
          startDate: fmt(start),
          endDate: fmt(now),
        );

        if (kDebugMode) {
          debugPrint('ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ Auto-fetch completed after email verification');
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Auto-fetch failed (non-critical): $e');
      }
    });
  }

  // ==================== Resend Verification ====================

  Future<void> resendVerificationEmail() async {
    if (verificationProvider.isResending) return;

    verificationProvider.setResending(true);

    try {
      final email =
          SupabaseService.auth.currentUser?.email ??
          authProvider.user?.email ??
          authProvider.pendingEmail;

      if (email == null || email.trim().isEmpty) {
        if (context.mounted) {
          NotificationService.showError(
            context,
            AppStrings.verificationEmailFailed.tr(),
          );
        }
        return;
      }

      final ok = await authProvider.resendSignupVerification(email);

      if (!context.mounted) return;

      if (ok) {
        NotificationService.show(
          context,
          AppStrings.verificationEmailSuccess.tr(),
          backgroundColor: AppColors.primaryGreen,
        );
      } else {
        NotificationService.showError(
          context,
          AppStrings.verificationEmailFailed.tr(),
        );
      }
    } catch (e) {
      if (context.mounted) {
        NotificationService.showError(
          context,
          AppStrings.verificationEmailFailed.tr(),
        );
      }
    } finally {
      if (context.mounted) verificationProvider.setResending(false);
    }
  }

  // ==================== Check Verification ====================

  Future<void> checkVerification({bool forceSnackIfNotVerified = false}) async {
    try {
      var current = SupabaseService.auth.currentUser;

      if (current == null || current.emailConfirmedAt == null) {
        if (authProvider.pendingEmail != null &&
            authProvider.pendingPassword != null) {
          await authProvider.signInPending();
          current = SupabaseService.auth.currentUser;
        }
      }

      if (current != null && current.emailConfirmedAt != null) {
        _authSubscription?.cancel();
        if (!context.mounted) return;
        if (kDebugMode) {
          debugPrint('ÃƒÂ¢Ã…â€œÃ¢â‚¬Â¦ Email verified! Navigating to wearables setup...');
        }
        navigateToHome();
        return;
      }

      if (forceSnackIfNotVerified && context.mounted) {
        NotificationService.showError(
          context,
          AppStrings.pleaseVerifyEmail.tr(),
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('_checkVerification error: $e');
      if (forceSnackIfNotVerified && context.mounted) {
        NotificationService.showError(
          context,
          AppStrings.pleaseVerifyEmail.tr(),
        );
      }
    }
  }
}

