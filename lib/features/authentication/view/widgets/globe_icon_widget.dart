import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';

class GlobeIconWidget extends StatelessWidget {
  final IconData icon;
  final double size;

  const GlobeIconWidget({super.key, required this.icon, this.size = 96});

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
          child:
              Icon(icon, size: (size * 0.48).sp, color: AppColors.primaryGreen),
        );
      },
    );
  }
}
