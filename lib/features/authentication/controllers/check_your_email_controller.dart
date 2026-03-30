// Controller for CheckYourEmailScreen - Timer and resend logic
// Location: lib/features/authentication/view/controllers/check_your_email_controller.dart

import 'dart:async';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';

class CheckYourEmailController {
  final BuildContext context;
  final AuthProvider authProvider;
  final Function(int) onTimerChanged;

  Timer? _timer;
  int _resendTimer = 0;

  CheckYourEmailController({
    required this.context,
    required this.authProvider,
    required this.onTimerChanged,
  });

  int get resendTimer => _resendTimer;
  bool get canResend => _resendTimer == 0;

  // ==================== Lifecycle ====================

  void dispose() {
    _timer?.cancel();
  }

  // ==================== Timer Logic ====================

  void startResendTimer() {
    _resendTimer = 30;
    onTimerChanged(_resendTimer);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer == 0) {
        timer.cancel();
      } else {
        _resendTimer--;
        onTimerChanged(_resendTimer);
      }
    });
  }

  // ==================== Resend Email ====================

  Future<void> resendPasswordResetEmail(String email) async {
    if (!canResend) return;

    final ok = await authProvider.sendPasswordResetEmail(email);

    if (!context.mounted) return;

    NotificationService.show(
      context,
      ok ? AppStrings.resetLinkSent.tr() : AppStrings.failed.tr(),
      backgroundColor: ok ? AppColors.primaryGreen : AppColors.error,
    );

    if (ok) {
      startResendTimer();
    }
  }

  // ==================== Helper Methods ====================

  String getResendButtonText() {
    if (canResend) {
      return AppStrings.resendEmail.tr();
    } else {
      return '${AppStrings.resendEmail.tr()} ($_resendTimer s)';
    }
  }

  Color getResendButtonColor() {
    return canResend ? AppColors.primaryGreen : AppColors.textSecondary;
  }
}
