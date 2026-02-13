import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../model/activity_metric.dart';

class ActivityCard extends StatelessWidget {
  final ActivityMetric metric;

  const ActivityCard({super.key, required this.metric});

  @override
  Widget build(BuildContext context) {
    String svgAsset;
    Color iconColor;
    Color iconBg;

    switch (metric.iconType) {
      case 'steps':
        svgAsset = 'assets/images/fot.svg';
        iconColor = AppColors.activityStepsIconColor;
        iconBg = AppColors.activityStepsIconBg;
        break;
      case 'sleep':
        svgAsset = 'assets/images/mon.svg';
        iconColor = AppColors.activitySleepIconColor;
        iconBg = AppColors.activitySleepIconBg;
        break;
      case 'heart_rate':
        svgAsset = 'assets/images/heartt.svg';
        iconColor = AppColors.activityHeartIconColor;
        iconBg = AppColors.activityHeartIconBg;
        break;
      case 'calories':
        svgAsset = 'assets/images/fire.svg';
        iconColor = AppColors.activityCaloriesIconColor;
        iconBg = AppColors.activityCaloriesIconBg;
        break;
      default:
        svgAsset = 'assets/images/check.svg';
        iconColor = AppColors.primaryGreen;
        iconBg = AppColors.activityDefaultIconBg;
    }

    final parts = _splitMainAndTarget(metric.value);

    return Material(
      color: Colors.white,
      elevation: 3, // ✅ soft shadow like image
      shadowColor: Colors.black.withOpacity(0.10),
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.activityCardBorder, width: 1),
        ),
        child: Row(
          children: [
            // ✅ circle icon bubble (must)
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
                mainAxisAlignment:
                    MainAxisAlignment.center, // ✅ center like image
                children: [
                  Text(
                    metric.label,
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (parts.target == null && metric.unit != null) ...[
                        // ✅ Heart rate style: "72 bpm" together
                        Text(
                          '${parts.main} ${metric.unit!}',
                          style: AppTextStyles.heading3.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                            height: 1.0,
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 20.sp,
                            letterSpacing: -0.45.sp,
                          ),
                        ),
                      ] else ...[
                        // Normal style: value + /target
                        Text(
                          parts.main,
                          style: AppTextStyles.heading3.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                            height: 1.0,
                            fontSize: 20.sp,
                            letterSpacing: -0.45.sp,
                          ),
                        ),
                        if (parts.target != null) ...[
                          SizedBox(width: 10.w),
                          Padding(
                            padding: EdgeInsets.only(bottom: 1.h),
                            child: Text(
                              '/${parts.target}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w400,
                                height: 1.0,
                                fontSize: 12.sp,
                                fontFamily: AppTextStyles.fontFamily,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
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
