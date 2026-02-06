import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive utility class to handle portrait and landscape orientations
class AppResponsive {
  /// Check if device is in landscape orientation
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Check if device is in portrait orientation
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  /// Get responsive height based on orientation
  /// In landscape, reduces height to 60% of portrait height
  static double getResponsiveHeight(
    BuildContext context,
    double portraitHeight,
  ) {
    return isLandscape(context) ? portraitHeight * 0.6 : portraitHeight;
  }

  /// Get responsive padding based on orientation
  /// In landscape, adds more horizontal padding to center content
  static EdgeInsets getResponsivePadding(BuildContext context) {
    return isLandscape(context)
        ? EdgeInsets.symmetric(horizontal: 80.w, vertical: 12.h)
        : EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h);
  }

  /// Get responsive horizontal padding
  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context) {
    return isLandscape(context)
        ? EdgeInsets.symmetric(horizontal: 80.w)
        : EdgeInsets.symmetric(horizontal: 24.w);
  }

  /// Get max content width for landscape
  /// Constrains content to 600.w in landscape for better readability
  static double getMaxWidth(BuildContext context) {
    return isLandscape(context) ? 600.w : double.infinity;
  }

  /// Get responsive spacing multiplier
  /// Reduces spacing in landscape to fit content
  static double getSpacingMultiplier(BuildContext context) {
    return isLandscape(context) ? 0.6 : 1.0;
  }

  /// Wrap content with responsive constraints
  /// Centers and constrains content width in landscape
  static Widget wrapResponsive({
    required BuildContext context,
    required Widget child,
    bool useScroll = true,
  }) {
    final content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: getMaxWidth(context),
        ),
        child: child,
      ),
    );

    if (useScroll && isLandscape(context)) {
      return SingleChildScrollView(child: content);
    }

    return content;
  }

  /// Get responsive logo size
  static double getLogoSize(BuildContext context, double defaultSize) {
    return isLandscape(context) ? defaultSize * 0.7 : defaultSize;
  }

  /// Get responsive icon size
  static double getIconSize(BuildContext context, double defaultSize) {
    return isLandscape(context) ? defaultSize * 0.8 : defaultSize;
  }
}
