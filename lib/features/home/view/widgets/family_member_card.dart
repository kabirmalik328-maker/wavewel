import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../model/family_member.dart';

class FamilyMemberCard extends StatelessWidget {
  final FamilyMember member;

  const FamilyMemberCard({super.key, required this.member});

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
              clipBehavior: Clip.none,
              children: [
                // Single avatar container (no outer ring) — card provides outer background
                Container(
                  width: 56.w,
                  height: 56.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.familyCardGradientStart, AppColors.familyCardGradientEnd],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.8.w),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        offset: Offset(0, 2.h),
                        blurRadius: 4.r,
                        spreadRadius: -2.r,
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        offset: Offset(0, 6.h),
                        blurRadius: 6.r,
                        spreadRadius: -1.r,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    member.initial,
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                // Status dot
                Positioned(
                  bottom: 0.h,
                  right: 0.w,
                  child: Container(
                    width: 16.w,
                    height: 16.w,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2.w),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          offset: Offset(0, 2.h),
                          blurRadius: 4.r,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(member.relation, style: AppTextStyles.familyMemberName),
          ],
        );
      },
    );
  }
}
