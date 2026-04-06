import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationService {
  NotificationService._();

  static void show(
    BuildContext context,
    String message, {
    Color? backgroundColor,
    Duration? duration,
    IconData? icon,
    Color? iconColor,
  }) {
    if (message.trim().isEmpty) return;

    final bg = backgroundColor ?? AppColors.textPrimary;
    final resolvedIcon = icon;
    final resolvedIconColor = iconColor ?? AppColors.white;
    final rootContext =
        Navigator.maybeOf(context, rootNavigator: true)?.context ?? context;

    ScaffoldMessenger.maybeOf(rootContext)?.hideCurrentSnackBar();

    Flushbar(
      message: message,
      backgroundColor: bg,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16.r),
      icon: resolvedIcon != null
          ? Icon(resolvedIcon, color: resolvedIconColor)
          : null,
      messageColor: AppColors.white,
      messageSize: 14,
      boxShadows: [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.14),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
      flushbarPosition: FlushbarPosition.TOP,
      animationDuration: const Duration(milliseconds: 220),
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
    ).show(rootContext);
  }

  static void showSuccess(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: AppColors.notificationSuccess,
      icon: AppIcons.checkCircle,
      iconColor: AppColors.white,
    );
  }

  static void showError(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: AppColors.notificationError,
      icon: AppIcons.errorOutline,
      iconColor: AppColors.white,
    );
  }

  static void showWarning(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: AppColors.notificationWarning,
      icon: AppIcons.warningAmber,
      iconColor: AppColors.white,
    );
  }

  static void showInfo(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: AppColors.notificationInfo,
      icon: AppIcons.infoOutline,
      iconColor: AppColors.white,
    );
  }
}