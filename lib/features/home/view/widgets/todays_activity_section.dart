import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';
import 'activity_card.dart';

class TodaysActivitySection extends StatelessWidget {
  const TodaysActivitySection({super.key, required HomeProvider provider});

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
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreenBackground,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    AppStrings.connected.tr(),
                    style: AppTextStyles.connectedBadge,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            // Read activity metrics from provider so cards update immediately
            Consumer<HomeProvider>(builder: (context, provider, _) {
              return GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio:
                    2.05, // ✅ more wide => height smaller like image
                children: provider.activityMetrics
                    .map((m) => ActivityCard(metric: m))
                    .toList(),
              );
            }),
          ],
        );
      },
    );
  }
}
