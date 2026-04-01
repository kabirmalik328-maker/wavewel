import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';

class SettingsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const SettingsCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight.withOpacity(0.18),
            blurRadius: 6.r,
            offset: Offset(0, 1.5.h),
          ),
          BoxShadow(
            color: AppColors.shadowLight.withOpacity(0.1),
            blurRadius: 12.r,
            offset: Offset(0, 5.h),
            spreadRadius: -8.r,
          ),
        ],
        border: Border.all(color: AppColors.cardBorderGray, width: 1),
      ),
      child: child,
    );
  }
}
