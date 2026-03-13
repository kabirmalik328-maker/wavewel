import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../model/activity_metric.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class ActivityCard extends StatelessWidget {
  final ActivityMetric metric;

  const ActivityCard({super.key, required this.metric});

  @override
  Widget build(BuildContext context) {
    final String metricLabelLower = metric.label.trim().toLowerCase();
    String displayLabel = metric.label;
    // Map common metric labels to localized strings when possible
    if (metricLabelLower.contains('steps') || metricLabelLower == AppStrings.steps.tr().toLowerCase()) {
      displayLabel = AppStrings.steps.tr();
    } else if (metricLabelLower.contains('sleep') || metricLabelLower == AppStrings.sleep.tr().toLowerCase()) {
      displayLabel = AppStrings.sleep.tr();
    } else if (metricLabelLower.contains('heart') || metricLabelLower == AppStrings.heartRate.tr().toLowerCase()) {
      displayLabel = AppStrings.heartRate.tr();
    } else if (metricLabelLower.contains('calor') || metricLabelLower == AppStrings.calories.tr().toLowerCase()) {
      displayLabel = AppStrings.calories.tr();
    }

    String svgAsset;
    Color iconColor;
    Color iconBg;

    final normalized = metric.iconType.toLowerCase();
    final stepsKey = 'steps';
    final sleepKey = 'sleep';
    final caloriesKey = 'calories';

    if (normalized.contains(stepsKey) || normalized == AppStrings.steps.tr().toLowerCase()) {
      svgAsset = 'assets/images/fot.svg';
      iconColor = AppColors.activityStepsIconColor;
      iconBg = AppColors.activityStepsIconBg;
    } else if (normalized.contains(sleepKey) || normalized == AppStrings.sleep.tr().toLowerCase()) {
      svgAsset = 'assets/images/mon.svg';
      iconColor = AppColors.activitySleepIconColor;
      iconBg = AppColors.activitySleepIconBg;
    } else if (normalized.contains('heart') || normalized.contains('hr') || normalized == AppStrings.heartRate.tr().toLowerCase()) {
      svgAsset = 'assets/images/heartt.svg';
      iconColor = AppColors.activityHeartIconColor;
      iconBg = AppColors.activityHeartIconBg;
    } else if (normalized.contains(caloriesKey) || normalized.contains('kcal') || normalized == AppStrings.calories.tr().toLowerCase()) {
      svgAsset = 'assets/images/fire.svg';
      iconColor = AppColors.activityCaloriesIconColor;
      iconBg = AppColors.activityCaloriesIconBg;
    } else {
      svgAsset = 'assets/images/check.svg';
      iconColor = AppColors.primaryGreen;
      iconBg = AppColors.activityDefaultIconBg;
    }

    final parts = _splitMainAndTarget(metric.value);

    final unit = metric.unit.trim();
    final bool isTargetUnit = unit.startsWith('/');

final String? target =
        parts.target ?? (isTargetUnit ? unit.substring(1) : null);

final String? suffixUnit =
        (!isTargetUnit && unit.isNotEmpty && parts.target == null)
        ? unit
        : null;

    final mainStyle = AppTextStyles.heading3.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textDark,
      height: 1.0,
      fontFamily: AppTextStyles.fontFamily,
      fontSize: 20.sp,
      letterSpacing: -0.45.sp,
    );

final targetStyle = AppTextStyles.bodySmall.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w400,
      height: 1.0,
      fontSize: 14.sp,
      fontFamily: AppTextStyles.fontFamily,
    );

    // Localize suffix unit when possible (e.g., bpm, steps, calories)
    String localizedSuffix = '';
    if (suffixUnit != null && suffixUnit.trim().isNotEmpty) {
      final su = suffixUnit.trim().toLowerCase();
      if (su == 'bpm') {
        localizedSuffix = AppStrings.bpm.tr();
      } else if (su == 'steps') {
        localizedSuffix = AppStrings.steps.tr();
      } else if (su.contains('calor') || su.contains('kcal')) {
        localizedSuffix = AppStrings.calories.tr();
      } else if (su == '%') {
        localizedSuffix = '%';
      } else {
        localizedSuffix = suffixUnit;
      }
    }

    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.activityCardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              offset: const Offset(0, 1),
              blurRadius: 2,
              spreadRadius: -1,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              offset: const Offset(0, 1),
              blurRadius: 3,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            
            Container(
              width: 35.98.w,
              height: 35.98.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                color: iconBg,
              ),
              child: Center(
                child: SvgPicture.asset(
                  svgAsset,
                  width: 19.99.w,
                  height: 19.99.h,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                ),
              ),
            ),

            SizedBox(width: 14.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    displayLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.activityCardTextGray,
                      fontWeight: FontWeight.w400,
                      height: 1.0,
                      fontSize: 12.sp,
                      fontFamily: AppTextStyles.fontFamily,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  if (suffixUnit != null)
                    Text(
                      '${parts.main}${localizedSuffix.isNotEmpty ? ' $localizedSuffix' : ''}',
                      style: mainStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  else
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: parts.main, style: mainStyle),
                          if (target != null) ...[
                            WidgetSpan(
                              child: SizedBox(width: 8.w),
                            ), 
                            TextSpan(
                              text: '/$target',
                              style: targetStyle,
                            ), 
                          ],
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _ValueParts _splitMainAndTarget(String value) {
    final v = value.trim();
    if (v.contains('/')) {
      final arr = v.split('/');
      final main = arr.first.trim();
      final target = arr.sublist(1).join('/').trim();
      return _ValueParts(main: main, target: target.isEmpty ? null : target);
    }
    return _ValueParts(main: v, target: null);
  }
}

class _ValueParts {
  final String main;
  final String? target;
  const _ValueParts({required this.main, required this.target});
}
