import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';
import 'activity_card.dart';

class TodaysActivitySection extends StatelessWidget {
  final HomeProvider provider;

  const TodaysActivitySection({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.todaysActivity.tr(),
                  style: AppTextStyles.sectionTitle,
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreenBackground,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    AppStrings.connected.tr(),
                    style: AppTextStyles.connectedBadge,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12.h,
              crossAxisSpacing: 12.w,
              childAspectRatio: 1.3,
              children: provider.activityMetrics.map((metric) {
                return ActivityCard(metric: metric);
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
