// Controller for SignUpScreen - All business logic and event handling
// Location: lib/features/auth/view/viewmodel/sign_up_controller.dart

import 'package:afiawellness/features/auth/model/auth_models.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../shared/services/notification_service.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../../core/utils/last_auth_route_helper.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SignUpController {
  final BuildContext context;
  final AuthProvider authProvider;

  SignUpController({required this.context, required this.authProvider});

  // ==================== Agreement Dialog ====================

  Future<void> showAgreementDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _buildAgreementDialog(dialogContext),
    );
  }

  Widget _buildAgreementDialog(BuildContext dialogContext) {
    final scrollController = ScrollController();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 600),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Column(
          children: [
            _buildDialogHeader(dialogContext),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.borderLight,
            ),
            _buildDialogContent(scrollController),
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.borderLight,
            ),
            _buildDialogFooter(dialogContext),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogHeader(BuildContext dialogContext) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 12),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.signInGradientStart.withValues(alpha: 0.1),
                  AppColors.signInGradientEnd.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: const Icon(Icons.description, color: AppColors.primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.firstRegistrationConsent.tr(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogContent(ScrollController scrollController) {
    return Expanded(
      child: Scrollbar(
        controller: scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.privacy_notice_title.tr(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Text(AppStrings.privacy_paragraph_intro.tr()),
              const SizedBox(height: 16),
              // Add all privacy sections here...
              Text(
                AppStrings.privacy_types_of_personal_data.tr(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(AppStrings.privacy_acknowledge_processing_intro.tr()),
              // ... rest of the privacy content
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogFooter(BuildContext dialogContext) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: SizedBox(
        width: double.infinity,
        height: 56.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          onPressed: () {
            authProvider.setAcceptedTerms(true);
            Navigator.of(dialogContext).pop();
          },
          child: Text(
            AppStrings.agree.tr(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  // ==================== Sign Up ====================

  Future<void> handleSignUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (!authProvider.acceptedTerms) {
      _showError(AppStrings.pleaseAgreeToTerms.tr());
      return;
    }

    final ok = await authProvider.signUpWithEmail(
      email: email.trim(),
      password: password,
      fullName: fullName.trim(),
    );

    if (!context.mounted) return;

    if (!ok) {
      NotificationService.show(
        context,
        authProvider.errorMessage ?? AppStrings.failed.tr(),
        backgroundColor: AppColors.error,
      );
      return;
    }

    await LastAuthRouteHelper.clearLastAuthRoute();
    if (!context.mounted) return;

    if (authProvider.isAuthenticated) {
      context.go(AppRoutes.wearablesSetup);
    } else {
      context.go(AppRoutes.emailVerification);
    }
  }

  // ==================== OAuth ====================

  Future<void> launchOAuth({required bool isGoogle}) async {
    final ok = isGoogle
        ? await authProvider.signInWithGoogle(intent: OAuthIntent.signup)
        : await authProvider.signInWithApple(intent: OAuthIntent.signup);

    if (!ok || !context.mounted) {
      if (!ok && authProvider.errorMessage != null) {
        _showError(authProvider.errorMessage!);
      }
      return;
    }

    if (context.mounted) {
      context.go(AppRoutes.loading);
    }
  }

  // ==================== Helper Methods ====================

  void _showError(String message) {
    final String msg = message == AppStrings.pleaseSignUpFirst
        ? AppStrings.pleaseSignUpFirst.tr()
        : message == AppStrings.invalidLoginCredentials
        ? AppStrings.invalidLoginCredentials.tr()
        : message == AppStrings.pleaseVerifyEmail
        ? AppStrings.pleaseVerifyEmail.tr()
        : message;

    NotificationService.show(context, msg, backgroundColor: AppColors.error);
  }

  void handlePasswordRecoveryRedirect() {
    if (authProvider.isPasswordRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          authProvider.clearPasswordRecoveryFlag();
          context.push(AppRoutes.updatePassword);
        }
      });
    }
  }
}
