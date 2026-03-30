import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class LabeledFieldTile extends StatelessWidget {
  final String label;
  final String value;
  final bool isPlaceholder;
  final dynamic svgAsset;
  final VoidCallback? onTap;

  const LabeledFieldTile({
    super.key,
    required this.label,
    required this.value,
    this.isPlaceholder = false,
    required this.svgAsset,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final valueColor = isPlaceholder
        ? AppColors.textSecondary
        : AppColors.textPrimary;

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
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.cardBorderGray),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  svgAsset,
                  width: 20.w,
                  height: 20.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.textSecondary,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    value,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: valueColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.edit_outlined,
                    size: 18.sp,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
