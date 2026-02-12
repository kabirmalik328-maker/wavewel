import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryGreen = Color(0xFF27AE60);
  static const Color black = Color(0xFF000000);

  static const Color primaryBlue = Color(0xFF4A90E2);
  static const Color primaryTeal = Color(0xFF4DB8AC);

  // Background Colors
  static const Color backgroundColor = Color(0xFFFAF9F6);
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color white = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF999999);
  static const Color textHint = Color(0xFFB0B0B0);
  static const Color textDark = Color(0xFF2D2D2D);

  // Icon Colors
  static const Color iconGreen = Color(0xFF00BFA6);
  static const Color iconBlue = Color(0xFF5B9FED);
  static const Color globeIconGreen = Color(0xFF009966);

  // Button Colors
  static const Color buttonGradientStart = Color(0xFF1ABC9C);
  static const Color buttonGradientEnd = Color(0xFF4A90E2);
  static const Color biometricButtonBlue = Color(0xFF5B7BFF);

  // Border Colors
  static const Color borderLight = Color(0xFFE8E8E8);
  static const Color borderGreen = Color(0xFF00BFA6);
  static const Color socialButtonBorder = Color(0xFFE5E7EB);

  // Success/Error Colors
  static const Color success = Color(0xFF00BFA6);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color attentionOrange = Color(0xFFFF9F43);

  // Onboarding Colors
  static const Color onboardingPink = Color(0xFFFF4081);
  static const Color lightPinkBackground = Color(0xFFFFE5EF);
  // Onboarding gradients
  static const Color onboardingOuterPinkStart = Color(0xFFFEE6ED);
  static const Color onboardingOuterPinkEnd = Color(0xFFFFF0F5);
  static const Color onboardingInnerPinkStart = Color(0xFFFF2056);
  static const Color onboardingInnerPinkEnd = Color(0xFFF6339A);

  static const Color onboardingOuterGreenStart = Color(0xFFD0FAE5);
  static const Color onboardingOuterGreenEnd = Color(0xFFCBFBF1);
  static const Color onboardingInnerGreenStart = Color(0xFF00D9A5);
  static const Color onboardingInnerGreenEnd = Color(0xFF00BF8F);

  static const Color onboardingOuterBlueStart = Color(0xFFE3F2FD);
  static const Color onboardingOuterBlueEnd = Color(0xFFDEEAF8);
  static const Color onboardingInnerBlueStart = Color(0xFF2196F3);
  static const Color onboardingInnerBlueEnd = Color(0xFF1976D2);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [buttonGradientStart, buttonGradientEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Globe icon gradient (reused)
  static const LinearGradient globeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [onboardingOuterGreenStart, onboardingOuterGreenEnd],
  );

  // Sign-in button gradient and shadow color (from design)
  static const Color signInGradientStart = Color(0xFF27AE60);
  static const Color signInGradientEnd = Color(0xFF2D9CDB);
  static const LinearGradient signInGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [signInGradientStart, signInGradientEnd],
  );
  static const Color signInShadow = Color(0xFF00BC7D);

  // Biometric button gradient and shadow color
  static const Color biometricGradientStart = Color(0xFF2B7FFF);
  static const Color biometricGradientEnd = Color(0xFF615FFF);
  static const LinearGradient biometricGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [biometricGradientStart, biometricGradientEnd],
  );
  static const Color biometricShadow = Color(0xFF2B7FFF);

  // Language selection option background (selected)
  static const Color languageSelectedBgStart = Color(0xFFECFDF5);
  static const Color languageSelectedBgEnd = Color(0xFFF0FDFA);
  static const LinearGradient languageSelectedGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [languageSelectedBgStart, languageSelectedBgEnd],
  );

  // Light Background Colors for Icons/States
  static const Color lightGreenBackground = Color(0xCCD0FAE5);
  static const Color lightOrangeBackground = Color(0xFFFFF4E6);
  static const Color lightBlueBackground = Color(0xFFD4E8FB);
  static const Color lightRedBackground = Color(0xCCFFE5E5);
  static const Color shadowColor = Color(0x1A000000);
  static const Color shadowLight = Color(0x0D000000);

  // Card Colors
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFF0F0F0);
  static const Color cardBorderGray = Color(0xFFE2E8F0);
  static const Color cardShadowDark = Color(0xFF000000);

  // Status Indicator Colors
  static const Color stableGreen = Color(0xFF4DB8AC);
  static const Color emeraldGreen = Color(0xFF10B981);
  static const Color needsAttentionOrange = Color(0xFFFF9F43);
  static const Color statusOrangeBrown = Color(0xFF9A4510);
  
  // Status Card Gradients
  static const Color statusGreenGradientStart = Color(0xFFECFDF5);
  static const Color statusGreenGradientEnd = Color(0xFFF0FDF4);
  static const Color statusOrangeGradientStart = Color(0xFFFFFBEB);
  static const Color statusOrangeGradientEnd = Color(0xFFFFF7ED);
  
  // Status Card Borders
  static const Color statusGreenBorder = Color(0xFFA4F4CF);
  static const Color statusOrangeBorder = Color(0xFFFEE685);
  
  // Status Card Backgrounds
  static const Color statusGreenBackground = Color(0xFFD0FAE5);
  static const Color statusOrangeBackground = Color(0xFFFEF3C6);
  
  // Text Slate Colors
  static const Color slateText = Color(0xFF1E293B);
  static const Color slateTextSecondary = Color(0xFF64748B);

  //
  // Additional colors for existing components
  static const Color primary = primaryGreen;
  static const Color buttonBg = primaryGreen;
  static const Color buttonText = white;
  static const Color cardShadow = Color(0x1A000000);
  static const Color underline = borderLight;
}
