import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../../core/utils/app_text_styles.dart';

String _capitalize(String text) {
  if (text.isEmpty) return text;
  final trimmed = text.trim();
  if (trimmed.isEmpty) return text;
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

class ProfileProgressCard extends StatelessWidget {
  final double progress;
  final String subtitle;

  const ProfileProgressCard({
    super.key,
    required this.progress,
    this.subtitle = '',
  });

  @override
  Widget build(BuildContext context) {
    final p = progress.clamp(0.0, 1.0);

    final effectiveSubtitle = subtitle.trim().isNotEmpty
        ? subtitle
        : AppStrings.completeHealthInfo.tr();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _capitalize(AppStrings.profileProgress.tr()),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                "${(p * 100).toInt()}%",
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primaryGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 12.h,
              width: double.infinity,
              color: AppColors.backgroundLight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: p,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primaryGreen, AppColors.primaryBlue],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 10.h),

          Text(
            effectiveSubtitle,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
