import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';

class HealthScoreCard extends StatelessWidget {
  final HomeProvider provider;

  const HealthScoreCard({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          height: 226.44.h,
          width: 194.44.w,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: AppColors.cardBorderGray.withOpacity(0.5),
              width: 0.6,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadowDark.withOpacity(0.1),
                blurRadius: 2,
                spreadRadius: -1,
                offset: const Offset(0, 1),
              ),
              BoxShadow(
                color: AppColors.cardShadowDark.withOpacity(0.1),
                blurRadius: 3,
                spreadRadius: 0,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                AppStrings.healthScore.tr(),
                style: AppTextStyles.cardTitle,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: 120.w,
                height: 120.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 120.w,
                      height: 120.w,
                      child: CircularProgressIndicator(
                        value: provider.healthScore / 100,
                        strokeWidth: 12.w,
                        backgroundColor:
                            AppColors.cardBorderGray.withOpacity(0.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.emeraldGreen,
                        ),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${provider.healthScore.toInt()}',
                                style: AppTextStyles.cardScoreValue,
                              ),
                              TextSpan(
                                text: '/100',
                                style: AppTextStyles.cardScoreLabel,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
