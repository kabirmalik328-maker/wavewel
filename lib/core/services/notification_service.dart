import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';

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
    Flushbar(
      message: message,
      backgroundColor: backgroundColor ?? Colors.black87,
      duration: duration ?? const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      icon: icon != null
          ? Icon(
              icon,
              color: iconColor ?? Colors.white,
            )
          : null,
      messageColor: Colors.white,
      messageSize: 14,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
      flushbarPosition: FlushbarPosition.TOP,
      animationDuration: const Duration(milliseconds: 300),
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
    ).show(context);
  }

  static void showSuccess(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: const Color(0xFF4CAF50),
      icon: Icons.check_circle,
      iconColor: Colors.white,
    );
  }

  static void showError(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: const Color(0xFFF44336),
      icon: Icons.error,
      iconColor: Colors.white,
    );
  }

  static void showWarning(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: const Color(0xFFFF9800),
      icon: Icons.warning,
      iconColor: Colors.white,
    );
  }

  static void showInfo(BuildContext context, String message) {
    show(
      context,
      message,
      backgroundColor: const Color(0xFF2196F3),
      icon: Icons.info,
      iconColor: Colors.white,
    );
  }
}
