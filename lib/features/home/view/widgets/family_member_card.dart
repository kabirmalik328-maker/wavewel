import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../model/family_member.dart';

class FamilyMemberCard extends StatelessWidget {
  final FamilyMember member;

  const FamilyMemberCard({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor = member.status == HealthStatus.stable
        ? AppColors.stableGreen
        : member.status == HealthStatus.needsAttention
            ? AppColors.needsAttentionOrange
            : AppColors.error;

    return OrientationBuilder(
      builder: (context, orientation) {
        return Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 56.w,
                  height: 56.w,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    member.initial,
                    style:
                        AppTextStyles.heading3.copyWith(color: AppColors.textPrimary),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12.w,
                    height: 12.w,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2.w),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Text(member.relation, style: AppTextStyles.familyMemberName),
          ],
        );
      },
    );
  }
}
