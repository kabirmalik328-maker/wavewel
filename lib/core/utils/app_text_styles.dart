import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  static const heading = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.text,
  );
static const TextStyle agreementLine = TextStyle(
    fontSize: 9,
    color: AppColors.textPrimary,fontFamily: "pop"
  );
  static const TextStyle agreement1Line = TextStyle(
    fontSize: 10,
    color: AppColors.black,
    fontWeight: FontWeight.bold,fontFamily: "pop"
  );
  static const body = TextStyle(
    fontSize: 16,
    color: AppColors.text,
  );
  static const TextStyle screenTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,fontFamily: "pop"

  );

  static const TextStyle inputHint = TextStyle(
    fontSize: 14,
    color: AppColors.textHint,fontFamily: "pop"
  );

  static const TextStyle checkboxText = TextStyle(
    fontSize: 13,
    color: AppColors.textPrimary,
    height: 1.4,fontFamily: "pop"
  );

  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.buttonText,fontFamily: "pop"
  );

  static const TextStyle smallSubtitle = TextStyle(
    fontSize: 13,
    color: AppColors.textSec,fontFamily: "pop"
  );

  static const TextStyle footerText = TextStyle(
    fontSize: 13,
    color: AppColors.textSecondary,fontFamily: "pop"
  );

  static const TextStyle linkBlue = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: AppColors.buttonText,fontFamily: "pop"
  );

  static const TextStyle guestLink = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.guestGreen,fontFamily: "pop"
  );
}