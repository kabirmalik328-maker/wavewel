import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/relatives/model/family_member.dart';
import 'family_member_card.dart';
import 'legend_item.dart';

class FamilyCircleSection extends StatefulWidget {
  final HomeProvider provider;
  const FamilyCircleSection({super.key, required this.provider});

  @override
  State<FamilyCircleSection> createState() => _FamilyCircleSectionState();
}

class _FamilyCircleSectionState extends State<FamilyCircleSection> {
  late final ScrollController _scrollController;
  late int _lastCount;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _lastCount = widget.provider.familyMembers.length;
  }

  @override
  void didUpdateWidget(covariant FamilyCircleSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newCount = widget.provider.familyMembers.length;
    if (newCount != _lastCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          if (_scrollController.hasClients) _scrollController.jumpTo(0);
        } catch (_) {}
      });
      _lastCount = newCount;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.provider;

    // Only show active members (excluding declined)
    final activeMembers = viewModel.familyMembers
        .where((m) => m.status != HealthStatus.declined)
        .toList();

    final stableCount = activeMembers
        .where((m) => m.status == HealthStatus.stable)
        .length;

    final attentionCount = activeMembers
        .where(
          (m) =>
              m.status == HealthStatus.needsAttention ||
              m.status == HealthStatus.pending,
        )
        .length;

    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 18.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: AppColors.cardBorderGray.withValues(alpha: 0.65),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.familyCircle.tr(),
                style: AppTextStyles.sectionTitle,
              ),
              if (activeMembers.isNotEmpty)
                InkWell(
                  borderRadius: BorderRadius.circular(999.r),
                  onTap: () => context.push('/relatives'),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                    child: Text(
                      AppStrings.viewAll.tr(),
                      style: AppTextStyles.viewAllLink,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          if (activeMembers.isNotEmpty) ...[
            Row(
              children: [
                LegendItem(
                  color: AppColors.stableGreen,
                  label: '$stableCount ${AppStrings.stable.tr()}',
                ),
                SizedBox(width: 16.w),
                LegendItem(
                  color: AppColors.needsAttentionOrange,
                  label: '$attentionCount ${AppStrings.needAttention.tr()}',
                ),
              ],
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              height: 106.h,
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: activeMembers
                      .map(
                        (member) => Padding(
                          padding: EdgeInsets.only(right: 12.w),
                          child: FamilyMemberCard(member: member),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ] else
            Padding(
              padding: EdgeInsets.symmetric(vertical: 14.h),
              child: InkWell(
                onTap: () => context.push('/relatives'),
                borderRadius: BorderRadius.circular(18.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 18.h,
                    horizontal: 16.w,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1FBF5),
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.22),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32.w,
                        height: 32.h,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add,
                          size: 18.sp,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        AppStrings.addRelative.tr(),
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
