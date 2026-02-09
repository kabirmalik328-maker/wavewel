import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_colors.dart';

class LogoWithGlowWidget extends StatelessWidget {
  final double size;
  final double blurRadius;
  final double spreadRadius;

  const LogoWithGlowWidget({
    super.key,
    this.size = 140,
    this.blurRadius = 40,
    this.spreadRadius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          width: size.w,
          height: size.h,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            // color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGreen.withAlpha(30),
                blurRadius: blurRadius.r,
                spreadRadius: spreadRadius.r,
              ),
            ],
          ),
          child: SvgPicture.asset(
            AppImages.logo,
            fit: BoxFit.contain,
            color: Color(0xff27AE60),
          ),
        );
      },
    );
  }
}
