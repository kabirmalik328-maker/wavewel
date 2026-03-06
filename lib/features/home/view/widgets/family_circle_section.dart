import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';
import '../../model/family_member.dart';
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
    final provider = widget.provider;
    final stableCount = provider.familyMembers.where((m) => m.status == HealthStatus.stable).length;
    final attentionCount = provider.familyMembers.where((m) => m.status == HealthStatus.needsAttention).length;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.cardBorderGray.withOpacity(0.5), width: 0.6),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 3, offset: const Offset(0, 1), spreadRadius: 0)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(AppStrings.familyCircle.tr(), style: AppTextStyles.sectionTitle),
            if (provider.familyMembers.isNotEmpty)
              InkWell(
                onTap: () => context.push('/relatives'),
                child: Text(AppStrings.viewAll.tr(), style: AppTextStyles.viewAllLink),
              ),
          ]),
          SizedBox(height: 12.h),
          if (provider.familyMembers.isNotEmpty) ...[
            Row(
              children: [
                LegendItem(color: AppColors.stableGreen, label: '$stableCount Stable'),
                SizedBox(width: 16.w),
                LegendItem(color: AppColors.needsAttentionOrange, label: '$attentionCount Attention'),
              ],
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              height: 100.h,
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: provider.familyMembers
                      .map((member) => Padding(
                            padding: EdgeInsets.only(right: 12.w),
                            child: FamilyMemberCard(member: member),
                          ))
                      .toList(),
                ),
              ),
            ),
          ] else
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: InkWell(
                onTap: () => context.push('/relatives'),
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreenBackground,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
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
                        'Add Relative',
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