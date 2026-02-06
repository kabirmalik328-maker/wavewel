import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized shadow definitions for consistent styling across the app
class AppShadows {
  // Two-layer shadow used for buttons and cards
  static List<BoxShadow> get layeredShadow => [
    BoxShadow(
      color: AppColors.shadowColor,
      offset: const Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: AppColors.shadowColor,
      offset: const Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
  ];

  // Sign-in button shadow
  static List<BoxShadow> get signInShadow => [
    BoxShadow(
      color: AppColors.signInShadow.withOpacity(0.1),
      offset: const Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: AppColors.signInShadow.withOpacity(0.1),
      offset: const Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
  ];

  // Biometric button shadow
  static List<BoxShadow> get biometricShadow => [
    BoxShadow(
      color: AppColors.biometricShadow.withOpacity(0.1),
      offset: const Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: AppColors.biometricShadow.withOpacity(0.1),
      offset: const Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
    ),
  ];

  // Card shadow
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: AppColors.cardShadow,
      offset: const Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];
}
