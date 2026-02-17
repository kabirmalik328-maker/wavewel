import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import 'why_item.dart';

class AfiaWhyChooseCard extends StatelessWidget {
  const AfiaWhyChooseCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: const Color(0xCCE2E8F0), width: 0.57),
      ),
      child: Column(
        children: [
          Text(
            AppStrings.whyChooseAfia.tr(),
            style: AppTextStyles.heading3.copyWith(
              fontWeight: FontWeight.w700,
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 16.sp,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: const [
              Expanded(
                child: WhyItem(
                  icon: Icons.shield_outlined,
                  color: Color(0xFF20B26B),
                  title: 'Safe & Secure',
                  subtitle: 'Your data protected',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: WhyItem(
                  icon: Icons.trending_up,
                  color: Color(0xFF2F80ED),
                  title: 'Advanced Tracking',
                  subtitle: 'Real-time insights',
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: WhyItem(
                  svgPath: AppImages.twoperson, // ✅ svg
                  color: const Color(0xFFFF2D55),
                  title: 'Family Friendly',
                  subtitle: 'Shared plans',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: WhyItem(
                  svgPath: AppImages.fourstar, // ✅ svg
                  color: const Color(0xFF9F7AFF),
                  title: 'Premium Support',
                  subtitle: '24/7 assistance',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
