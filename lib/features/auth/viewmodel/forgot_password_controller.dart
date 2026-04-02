// Controller for ForgotPasswordScreen - Password reset logic
// Location: lib/features/auth/view/viewmodel/forgot_password_controller.dart

import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../shared/services/notification_service.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class ForgotPasswordController {
  final BuildContext context;
  final AuthProvider authProvider;

  ForgotPasswordController({required this.context, required this.authProvider});

  // ==================== Password Reset ====================

  Future<void> sendPasswordResetEmail(String email) async {
    final ok = await authProvider.sendPasswordResetEmail(email.trim());

    if (!context.mounted) return;

    if (ok) {
      context.push('${AppRoutes.checkYourEmail}?email=$email');
    } else {
      _showSnackBar(
        authProvider.errorMessage ?? AppStrings.failed.tr(),
        bgColor: AppColors.error,
      );
    }
  }

  // ==================== Form Validation ====================

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterEmail.tr();
    }

    final pattern = r"^[\w\.+\-]+@[A-Za-z0-9\.-]+\.[A-Za-z]{2,}";
    final regExp = RegExp(pattern);

    if (!regExp.hasMatch(value)) {
      return AppStrings.pleaseEnterValidEmail.tr();
    }

    return null;
  }

  // ==================== Helper Methods ====================

  void _showSnackBar(String message, {Color? bgColor}) {
    NotificationService.show(
      context,
      message,
      backgroundColor: bgColor ?? AppColors.error,
    );
  }
}

