import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class PasswordFieldTile extends StatelessWidget {
  final String label;
  const PasswordFieldTile({super.key, required this.label, required TextEditingController controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          height: 52.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            color: Colors.white,
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                AppImages.lock,
                width: 20.w,
                height: 20.h,
                colorFilter: const ColorFilter.mode(AppColors.textSecondary, BlendMode.srcIn),
              ),
              Spacer(),
              // SizedBox(width: 10.w),
              // Expanded(
              //   child: Text(
              //     '••••••••',
              //     style: AppTextStyles.bodyLarge.copyWith(
              //       color: AppColors.textSecondary,
              //       fontWeight: FontWeight.w600,
              //     ),
              //   ),
              // ),
              Icon(Icons.visibility_outlined, size: 20.sp, color: AppColors.textSecondary),
            ],
          ),
        ),
      ],
    );
  }
}