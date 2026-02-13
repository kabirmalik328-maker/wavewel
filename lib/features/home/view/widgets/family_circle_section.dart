import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';
import '../../model/family_member.dart';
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
        // Compute counts for legend
        final stableCount = provider.familyMembers
            .where((m) => m.status == HealthStatus.stable)
            .length;
        final attentionCount = provider.familyMembers
            .where((m) => m.status == HealthStatus.needsAttention)
            .length;

        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: AppColors.cardBorderGray.withOpacity(0.5),
              width: 0.6,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 3,
                offset: Offset(0, 1),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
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
                    label: '\$stableCount ${AppStrings.stable.tr()}',
                  ),
                  SizedBox(width: 16.w),
                  LegendItem(
                    color: AppColors.needsAttentionOrange,
                    label: '\$attentionCount ${AppStrings.attention.tr()}',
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
          ),
        );
      },
    );
  }
}
