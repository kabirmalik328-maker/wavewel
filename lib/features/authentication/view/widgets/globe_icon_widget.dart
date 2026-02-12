import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_colors.dart';

class GlobeIconWidget extends StatelessWidget {
  final double size;

  const GlobeIconWidget({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          height: size.h,
          width: size.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.onboardingOuterGreenStart,
                AppColors.onboardingOuterGreenEnd,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGreen.withAlpha(25),
                blurRadius: 30.r,
                spreadRadius: 6.r,
              ),
            ],
          ),
          child: Center(
            child: SizedBox(
              width: 47.99.w,
              height: 47.99.w,
              child: SvgPicture.asset(
                AppImages.global,
                fit: BoxFit.contain,
                colorFilter: const ColorFilter.mode(
                  AppColors.globeIconGreen,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
