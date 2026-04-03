import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF27AE60);
  static const Color black = Color(0xFF000000);

  static const Color primaryBlue = Color(0xFF4A90E2);
  static const Color primaryTeal = Color(0xFF4DB8AC);

  static const Color backgroundColor = Color(0xFFFAF9F6);
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color white = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF999999);
  static const Color textHint = Color(0xFFB0B0B0);
  static const Color textDark = Color(0xFF2D2D2D);

  static const Color iconGreen = Color(0xFF00BFA6);
  static const Color iconBlue = Color(0xFF5B9FED);
  static const Color globeIconGreen = Color(0xFF009966);

  static const Color emailIconGreen = Color(0xFF23B87A);
  static const Color emailIconBlue = Color(0xFF1CB5E0);

  static const Color buttonGradientStart = Color(0xFF1ABC9C);
  static const Color buttonGradientEnd = Color(0xFF4A90E2);
  static const Color biometricButtonBlue = Color(0xFF5B7BFF);

  static const Color borderLight = Color(0xFFE8E8E8);
  static const Color borderGreen = Color(0xFF00BFA6);
  static const Color socialButtonBorder = Color(0xFFE5E7EB);

  static const Color success = Color(0xFF00BFA6);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color attentionOrange = Color(0xFFFF9F43);

  static const Color onboardingPink = Color(0xFFFF4081);
  static const Color lightPinkBackground = Color(0xFFFFE5EF);

  static const Color onboardingOuterPinkStart = Color(0xCCFFF1F2);
  static const Color onboardingOuterPinkEnd = Color(0xCCFDF2F8);
  static const Color onboardingInnerPinkStart = Color(0xFFFF2056);
  static const Color onboardingInnerPinkEnd = Color(0xFFF6339A);

  static const Color onboardingOuterGreenStart = Color(0xCCECFDF5);
  static const Color onboardingOuterGreenEnd = Color(0xCCF0FDFA);
  static const Color onboardingInnerGreenStart = Color(0xFF00BC7D);
  static const Color onboardingInnerGreenEnd = Color(0xFF00BBA7);

  static const Color onboardingOuterBlueStart = Color(0xCCEFF6FF);
  static const Color onboardingOuterBlueEnd = Color(0xCCEEF2FF);
  static const Color onboardingInnerBlueStart = Color(0xFF2B7FFF);
  static const Color onboardingInnerBlueEnd = Color(0xFF615FFF);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [signInGradientStart, signInGradientEnd],
  );

  static const LinearGradient globeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [onboardingOuterGreenStart, onboardingOuterGreenEnd],
  );

  static const Color signInGradientStart = Color(0xFF27AE60);
  static const Color signInGradientEnd = Color(0xFF2D9CDB);
  static const LinearGradient signInGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [signInGradientStart, signInGradientEnd],
  );
  static const Color signInShadow = Color(0xFF00BC7D);

  static const Color biometricGradientStart = Color(0xFF2B7FFF);
  static const Color biometricGradientEnd = Color(0xFF615FFF);
  static const LinearGradient biometricGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [biometricGradientStart, biometricGradientEnd],
  );
  static const Color biometricShadow = Color(0xFF2B7FFF);

  static const Color languageSelectedBgStart = Color(0xFFECFDF5);
  static const Color languageSelectedBgEnd = Color(0xFFF0FDFA);
  static const LinearGradient languageSelectedGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [languageSelectedBgStart, languageSelectedBgEnd],
  );

  static const Color lightGreenBackground = Color(0xFFD0FAE5);
  static const Color lightOrangeBackground = Color(0xFFFFF4E6);
  static const Color lightBlueBackground = Color(0xFFD4E8FB);
  static const Color lightRedBackground = Color(0xCCFFE5E5);
  static const Color shadowColor = Color(0x1A000000);
  static const Color shadowLight = Color(0x0D000000);

  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFF0F0F0);
  static const Color cardBorderGray = Color(0xFFE2E8F0);
  static const Color cardShadowDark = Color(0xFF000000);

  static const Color stableGreen = Color(0xFF00BC7D);
  static const Color stableGreenc = Color(0xFF007A55);
  static const Color shortco = Color(0xFFEFF6FF);

  static const Color stableGreenv = Color(0xFF27AE60);

  static const Color emeraldGreen = Color(0xFF10B981);
  static const Color needsAttentionOrange = Color(0xFFFE9A00);
  static const Color statusOrangeBrown = Color(0xFF9A4510);

  static const Color wearableGreen = Color(0xFF21C187);
  static const Color wearableLightGreenBg = Color(0xFFF4FDF7);
  static const Color wearableDisconnectedBg = Color(0xFFFEE2E2);
  static const Color wearableDanger = Color(0xFFFF3B30);
  static const Color wearableBorderLight = Color(0xFFE6E8EC);
  static const Color wearableWifiGray = Color(0xFFB1B5C3);
  static const Color wearableDarkText = Color(0xFF23262F);
  static const Color wearableDeleteBg = Color(0xFFFFF6F6);
  static const Color wearableBtnGradientStart = Color(0xFF20C182);
  static const Color wearableBtnGradientEnd = Color(0xFF2A79FF);
  static const LinearGradient wearableButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [signInGradientStart, signInGradientEnd],
  );
  static const Color wearableDialogBg = Color(0xFFF6FBFF);
  static const Color wearableTitle = Color(0xFF1F2937);
  static const Color wearableHighlightBg = Color(0xFFEFFFF6);
  static const Color wearableHighlightBorder = Color(0xFFBFEED7);
  static const Color wearableOutlinedBorder = Color(0xFFCBD5E1);
  static const Color wearableDarkTitle = Color(0xFF111827);
  static const Color wearableParaDark = Color(0xFF374151);
  static const Color wearableSearchingBg = Color(0xFFF1FBF6);
  static const Color wearableButtonAltBg = Color(0xFFEFF2F6);

  static const Color statusGreenGradientStart = Color(0xFFECFDF5);
  static const Color statusGreenGradientEnd = Color(0xFFF0FDF4);
  static const Color statusOrangeGradientStart = Color(0xFFFFFBEB);
  static const Color statusOrangeGradientEnd = Color(0xFFFFF7ED);

  static const Color statusGreenBorder = Color(0xFFA4F4CF);
  static const Color statusOrangeBorder = Color(0xFFFEE685);

  static const Color statusGreenBackground = Color(0xFFD0FAE5);
  static const Color statusOrangeBackground = Color(0xFFFEF3C6);

  static const Color slateText = Color(0xFF1E293B);
  static const Color slateTextSecondary = Color(0xFF64748B);
  static const Color textGray = Color(0xFF4B5563);

  static const Color consentCheckboxBg = Color(0xFFF3FFF8);
  static const Color consentCheckmarkColor = Color(0xFFBFEED4);
  static const Color consentDialogTextGray = Color(0xFF7A7A7A);

  static const Color notificationSuccess = Color(0xFF17985D);
  static const Color notificationError = Color(0xFFE25555);
  static const Color notificationWarning = Color(0xFFF2A43A);
  static const Color notificationInfo = Color(0xFF3182F6);

  static const Color profileAvatarOuterStart = Color(0xFFF0F8F5);
  static const Color profileAvatarOuterEnd = Color(0xFFE7EEF9);
  static const Color profileAvatarPlaceholderStart = Color(0xFFF8FCFA);
  static const Color profileAvatarPlaceholderEnd = Color(0xFFEDF4FF);
  static const Color profileAvatarShadow = Color(0x24111C2D);
  static const Color profileAvatarText = Color(0xFF2B2B2B);
  static const Color profileSecondaryText = Color(0xFF6B7280);

  static const Color activityStepsIconColor = Color(0xFF1E5BFF);
  static const Color activityStepsIconBg = Color(0xFFEAF1FF);
  static const Color activitySleepIconColor = Color(0xFF5A67FF);
  static const Color activitySleepIconBg = Color(0xFFEEF0FF);
  static const Color activityHeartIconColor = Color(0xFFFF2D55);
  static const Color activityHeartIconBg = Color(0xFFFFEEF2);
  static const Color activityCaloriesIconColor = Color(0xFFFF7A00);
  static const Color activityCaloriesIconBg = Color(0xFFFFF4E8);
  static const Color activityDefaultIconBg = Color(0xFFEFFAF4);
  static const Color activityCardBorder = Color(0xFFEEF1F5);
  static const Color activityCardTextGray = Color(0xFF9CA3AF);

  static const Color familyCardGradientStart = Color(0xFFF1F5F9);
  static const Color familyCardGradientEnd = Color(0xFFE2E8F0);

  static const Color globeGradientEnd = Color(0xFFCBFBF1);

  static const Color primary = primaryGreen;
  static const Color buttonBg = primaryGreen;
  static const Color buttonText = white;
  static const Color cardShadow = Color(0x1A000000);
  static const Color underline = borderLight;

  static const Color trackBackground = Color(0xFFF1F6F4);

  static Color get lightPinkBorder => Color(0xFFFFC1E3);

  static const Color profileHeaderStart = Color(0xFFC9D7D5);
  static const Color profileHeaderEnd = Color(0xFFCFD9D7);

  static const Color accentAmber = Color(0xFFE09A2D);
  static const Color accentAmberBg = Color(0xFFFFF6E8);

  static const Color tealGreen = Color(0xFF13B66B);
  static const Color lightGreen = Color(0xFFDDF6EB);
  static const Color grayText = Color(0xFF8B91A1);
  static const Color transparent = Colors.transparent;

  // Additional commonly used colors across the app
  static const Color screenBackground = Color(0xFFF6F5F1);
  static const Color textPrimaryDark = Color(0xFF1C1D22);
  static const Color textSecondaryMedium = Color(0xFF6E7483);
  static const Color textHintLight = Color(0xFFA0A6B6);
  static const Color borderLight3 = Color(0xFFE8E8EE);
  static const Color borderLight4 = Color(0xFFF0F1F4);
  static const Color greenActive = Color(0xFF16B86B);
  static const Color bluePrimary = Color(0xFF1B88E5);
  static const Color greenBlue = Color(0xFF20C182);
  static const Color blueAccent = Color(0xFF2A79FF);
  static const Color textGrayMedium = Color(0xFF475467);
  static const Color errorDark = Color(0xFFB42318);
  static const Color textGrayLight = Color(0xFF667085);
  static const Color textDarkGray = Color(0xFF344054);
  static const Color grayMedium = Color(0xFF5B6470);
  static const Color borderGray = Color(0xFFD0D5DD);
  static const Color textGrayLight2 = Color(0xFF9CA3AF);
  static const Color textDark2 = Color(0xFF1F2937);
  static const Color textDark3 = Color(0xFF4B4F5C);
  static const Color textDark4 = Color(0xFF2B2A2A);
  static const Color greenSuccess = Color(0xFF20C16C);
  static const Color redError = Color(0xFFE23B56);
  static const Color orangeWarning = Color(0xFFFF8A00);
  static const Color lightGreenBg = Color(0xFFF1FBF5);
  static const Color lightOrangeBg = Color(0xFFFBE8C9);
  static const Color lightRedBg = Color(0xFFFFE6EA);
  static const Color lightYellowBg = Color(0xFFFFF2D9);
  static const Color dividerColor = Color(0xFFE1E6EC);
  static const Color purpleAccent = Color(0xFF9757D7);
  static const Color purpleLightBg = Color(0xFFF4EEFC);
  static const Color greenSuccessBg = Color(0xFFD0FAE5);
  static const Color greenSuccessBorder = Color(0xFFBFEED7);
  static const Color orangeWarningBg = Color(0xFFFEF3C6);
  static const Color blueLightBg = Color(0xFFDBEAFE);
  static const Color redLightBg = Color(0xFFFEE2E2);
  static const Color amberAccent = Color(0xFFE17100);
  static const Color gradientGreenBlueStart = Color(0xFF20C182);
  static const Color gradientGreenBlueEnd = Color(0xFF2A79FF);
}
