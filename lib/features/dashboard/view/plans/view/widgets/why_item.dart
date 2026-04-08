import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class WhyItem extends StatelessWidget {
  final IconData? icon;
  final String? svgPath;
  final Color color;
  final String title;
  final String subtitle;

  const WhyItem({
    super.key,
    this.icon,
    this.svgPath,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 46.w,
          height: 46.h,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Center(child: _buildIcon()),
        ),
        SizedBox(height: 10.h),
        Text(
          title,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 12.sp,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4.h),
        Text(
          subtitle,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12.sp,
            fontFamily: AppTextStyles.fontFamily,
            fontWeight: FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildIcon() {
    if (svgPath != null) {
      return SizedBox(
        width: 22.w,
        height: 22.h,
        child: SvgPicture.asset(
          svgPath!,
          fit: BoxFit.contain,
          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
        ),
      );
    }

    return Icon(icon, color: color, size: 22.sp);
  }
}