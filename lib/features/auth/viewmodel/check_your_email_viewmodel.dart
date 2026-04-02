import 'dart:async';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CheckYourEmailViewModel extends ChangeNotifier {
  // resend timer is initialized to 0 so user can resend immediately
  int _resendTimer = 0;
  Timer? _timer;

  int get resendTimer => _resendTimer;
  bool get canResend => _resendTimer == 0;

  String get resendButtonText {
    if (canResend) {
      return AppStrings.resendEmail.tr();
    }
    return '${AppStrings.resendEmail.tr()} ($_resendTimer s)';
  }

  Color get resendButtonColor =>
      canResend ? AppColors.primaryGreen : AppColors.textSecondary;

  // Start/stop timer for resend cooldown with notifyListeners updates
  void startResendTimer() {
    _timer?.cancel();
    _resendTimer = 30;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimer <= 0) {
        timer.cancel();
        return;
      }
      _resendTimer -= 1;
      notifyListeners();
      if (_resendTimer == 0) {
        timer.cancel();
      }
    });
  }

  void cancelResendTimer() {
    _timer?.cancel();
    _resendTimer = 0;
    notifyListeners();
  }

  Future<bool> resendPasswordResetEmail(
    String email,
    AuthProvider authProvider,
    BuildContext context,
  ) async {
    if (!canResend) return false;

    final ok = await authProvider.sendPasswordResetEmail(email);

    if (!context.mounted) return false;

    NotificationService.show(
      context,
      ok ? AppStrings.resetLinkSent.tr() : AppStrings.failed.tr(),
      backgroundColor: ok ? AppColors.primaryGreen : AppColors.error,
    );

    if (ok) {
      startResendTimer();
    }

    return ok;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

