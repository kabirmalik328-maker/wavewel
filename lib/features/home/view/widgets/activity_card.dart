import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_icons.dart';
import '../../model/activity_metric.dart';

class ActivityCard extends StatelessWidget {
  final ActivityMetric metric;

  const ActivityCard({
    super.key,
    required this.metric,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color iconColor;

    switch (metric.iconType) {
      case 'steps':
        icon = AppIcons.directionsWalk;
        iconColor = AppColors.primaryBlue;
        break;
      case 'sleep':
        icon = AppIcons.bedtime;
        iconColor = AppColors.primaryTeal;
        break;
      case 'heart_rate':
        icon = AppIcons.favoriteOutlined;
        iconColor = AppColors.error;
        break;
      case 'calories':
        icon = AppIcons.localFireDepartment;
        iconColor = AppColors.attentionOrange;
        break;
      default:
        icon = AppIcons.checkCircle;
        iconColor = AppColors.stableGreen;
    }

    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 24.sp, color: iconColor),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(metric.label, style: AppTextStyles.activityLabel),
                  SizedBox(height: 4.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(metric.value, style: AppTextStyles.activityValue),
                      if (metric.unit != null) ...[
                        SizedBox(width: 4.w),
                        Text(metric.unit!, style: AppTextStyles.activityUnit),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
