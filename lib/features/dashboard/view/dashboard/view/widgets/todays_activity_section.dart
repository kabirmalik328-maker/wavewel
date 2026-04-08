import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'activity_card.dart';

class TodaysActivitySection extends StatelessWidget {
  const TodaysActivitySection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();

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
                    color: provider.sahhaConnected
                        ? AppColors.lightGreenBackground
                        : AppColors.wearableDisconnectedBg,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: provider.sahhaConnectionChecking
                      ? SizedBox(
                          width: 16.w,
                          height: 16.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation(
                              AppColors.primary,
                            ),
                          ),
                        )
                      : Text(
                          (provider.sahhaConnected
                                  ? AppStrings.connected
                                  : AppStrings.disconnected)
                              .tr(),
                          style: AppTextStyles.connectedBadge,
                        ),
                ),
              ],
            ),
            SizedBox(height: 8.h),

            Consumer<HomeProvider>(
              builder: (context, viewModel, _) {
                return Column(
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 16.h,
                      crossAxisSpacing: 16.w,
                      childAspectRatio: 2.1,
                      children: viewModel.activityMetrics
                          .map((m) => ActivityCard(metric: m))
                          .toList(),
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

