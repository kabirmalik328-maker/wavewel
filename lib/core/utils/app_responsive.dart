import 'package:flutter/material.dart';

class Responsive {
  /// Screen breakpoints
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 1024;
  static const double desktopMinWidth = 1025;

  /// Check if device is mobile
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileMaxWidth;

  /// Check if device is tablet
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileMaxWidth &&
      MediaQuery.of(context).size.width < desktopMinWidth;

  /// Check if device is desktop
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopMinWidth;

  /// Get screen width
  static double width(BuildContext context) =>
      MediaQuery.of(context).size.width;

  /// Get screen height
  static double height(BuildContext context) =>
      MediaQuery.of(context).size.height;

  /// Get responsive value based on screen type
  static T responsiveValue<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context) && desktop != null) {
      return desktop;
    } else if (isTablet(context) && tablet != null) {
      return tablet;
    }
    return mobile;
  }

  /// Get percentage of screen width
  static double widthPercent(BuildContext context, double percent) =>
      width(context) * (percent / 100);

  /// Get percentage of screen height
  static double heightPercent(BuildContext context, double percent) =>
      height(context) * (percent / 100);
}

/// Predefined responsive sizes for different screen types
class ResponsiveSize {
  final BuildContext context;

  ResponsiveSize(this.context);

  /// Spacing sizes
  double get spacing => Responsive.responsiveValue(
        context,
        mobile: 8.0,
        tablet: 12.0,
        desktop: 16.0,
      );

  double get spacingSmall => spacing * 0.5;
  double get spacingMedium => spacing * 1.5;
  double get spacingLarge => spacing * 2;
  double get spacingXLarge => spacing * 3;

  /// Font sizes
  double get fontSizeSmall => Responsive.responsiveValue(
        context,
        mobile: 12.0,
        tablet: 13.0,
        desktop: 14.0,
      );

  double get fontSizeBody => Responsive.responsiveValue(
        context,
        mobile: 14.0,
        tablet: 15.0,
        desktop: 16.0,
      );

  double get fontSizeTitle => Responsive.responsiveValue(
        context,
        mobile: 18.0,
        tablet: 20.0,
        desktop: 22.0,
      );

  double get fontSizeHeading => Responsive.responsiveValue(
        context,
        mobile: 24.0,
        tablet: 28.0,
        desktop: 32.0,
      );

  /// Icon sizes
  double get iconSizeSmall => Responsive.responsiveValue(
        context,
        mobile: 16.0,
        tablet: 18.0,
        desktop: 20.0,
      );

  double get iconSizeMedium => Responsive.responsiveValue(
        context,
        mobile: 24.0,
        tablet: 28.0,
        desktop: 32.0,
      );

  double get iconSizeLarge => Responsive.responsiveValue(
        context,
        mobile: 32.0,
        tablet: 40.0,
        desktop: 48.0,
      );

  /// Button sizes
  double get buttonHeight => Responsive.responsiveValue(
        context,
        mobile: 44.0,
        tablet: 48.0,
        desktop: 52.0,
      );

  double get buttonPaddingHorizontal => Responsive.responsiveValue(
        context,
        mobile: 16.0,
        tablet: 20.0,
        desktop: 24.0,
      );

  /// Border radius
  double get borderRadius => Responsive.responsiveValue(
        context,
        mobile: 8.0,
        tablet: 10.0,
        desktop: 12.0,
      );

  double get borderRadiusSmall => borderRadius * 0.5;
  double get borderRadiusLarge => borderRadius * 1.5;

  /// Content width (for centered content on large screens)
  double get maxContentWidth => Responsive.responsiveValue(
        context,
        mobile: double.infinity,
        tablet: 768.0,
        desktop: 1200.0,
      );
}