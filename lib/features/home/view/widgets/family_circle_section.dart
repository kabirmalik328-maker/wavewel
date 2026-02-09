import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';
import 'family_member_card.dart';
import 'legend_item.dart';

class FamilyCircleSection extends StatelessWidget {
  final HomeProvider provider;

  const FamilyCircleSection({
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
                  AppStrings.familyCircle.tr(),
                  style: AppTextStyles.sectionTitle,
                ),
                Text(AppStrings.viewAll.tr(), style: AppTextStyles.viewAllLink),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                LegendItem(
                  color: AppColors.stableGreen,
                  label: AppStrings.stable.tr(),
                ),
                SizedBox(width: 16.w),
                LegendItem(
                  color: AppColors.needsAttentionOrange,
                  label: AppStrings.attentionCount.tr(),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: provider.familyMembers.map((member) {
                return FamilyMemberCard(member: member);
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
