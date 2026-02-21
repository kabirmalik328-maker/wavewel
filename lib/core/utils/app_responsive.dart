import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


class AppResponsive {
  
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  
  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }

  
  
  static double getResponsiveHeight(
    BuildContext context,
    double portraitHeight,
  ) {
    return isLandscape(context) ? portraitHeight * 0.6 : portraitHeight;
  }

  
  
  static EdgeInsets getResponsivePadding(BuildContext context) {
    return isLandscape(context)
        ? EdgeInsets.symmetric(horizontal: 80.w, vertical: 12.h)
        : EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h);
  }

  
  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context) {
    return isLandscape(context)
        ? EdgeInsets.symmetric(horizontal: 80.w)
        : EdgeInsets.symmetric(horizontal: 24.w);
  }

  
  
  static double getMaxWidth(BuildContext context) {
    return isLandscape(context) ? 600.w : double.infinity;
  }

  
  
  static double getSpacingMultiplier(BuildContext context) {
    return isLandscape(context) ? 0.6 : 1.0;
  }

  
  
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

  
  static double getLogoSize(BuildContext context, double defaultSize) {
    return isLandscape(context) ? defaultSize * 0.7 : defaultSize;
  }

  
  static double getIconSize(BuildContext context, double defaultSize) {
    return isLandscape(context) ? defaultSize * 0.8 : defaultSize;
  }
}
