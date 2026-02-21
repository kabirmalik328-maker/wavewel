import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

import 'afia_plan_theme.dart';
import 'plan_top_row.dart';
import 'plan_feature_list.dart';
import 'plan_action_button.dart';
import 'current_plan_badge.dart';
import 'coming_soon_floating_pill.dart';

enum AfiaPlanType { basic, sport, family, premium }

class AfiaPlanCard extends StatelessWidget {
  final AfiaPlanType type;
  final String title;
  final String description;
  final String price;
  final List<String> features;
  final bool isCurrent;
  final Color iconBgColor;
  final bool isComingSoon;
  final String buttonText;
  final VoidCallback onPressed;

  const AfiaPlanCard({
    super.key,
    required this.type,
    required this.title,
    required this.description,
    required this.price,
    required this.features,
    this.isCurrent = false,
    this.isComingSoon = false,
    required this.buttonText,
    required this.iconBgColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AfiaPlanTheme.fromType(type);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(18.w),
          decoration: BoxDecoration(
            color: theme.background,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: theme.border, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF000000).withOpacity(0.10),
                offset: const Offset(0, 4),
                blurRadius: 6,
                spreadRadius: -4,
              ),
              BoxShadow(
                color: const Color(0xFF000000).withOpacity(0.10),
                offset: const Offset(0, 10),
                blurRadius: 15,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlanTopRow(
                accent: theme.accent,
                iconBgColor: _getPlanIconBg(type), // ✅ new
                imagePath: _getPlanImagePath(type),
                title: title,
                description: description,
              ),

              SizedBox(height: 12.h),

              // Price visible only for current/basic (as image)
              if (!isComingSoon)
                Text(
                  price,
                  style: AppTextStyles.heading1.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14.sp,
                  ),
                ),

              SizedBox(height: isComingSoon ? 6.h : 10.h),

              Divider(
                color: AppColors.textSecondary.withOpacity(0.12),
                height: 22.h,
              ),

              // features
              Stack(
                clipBehavior: Clip.none,
                children: [
                  PlanFeatureList(accent: theme.accent, features: features),

                  // Coming soon pill overlay (image-like)
                  if (isComingSoon)
                    Positioned(
                      top: 46.h,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: ComingSoonFloatingPill(accent: theme.accent),
                      ),
                    ),
                ],
              ),

              SizedBox(height: 8.h),

              PlanActionButton(
                accent: theme.accent,
                text: buttonText,
                isCurrent: isCurrent,
                isComingSoon: isComingSoon,
                onPressed: onPressed,
              ),
            ],
          ),
        ),

        if (isCurrent) CurrentPlanBadge(accent: theme.accent),

        // Note: comingSoon pill is already inside, to match screenshot placement
      ],
    );
  }

  String _getPlanImagePath(AfiaPlanType type) {
    switch (type) {
      case AfiaPlanType.basic:
        return AppImages.star;
      case AfiaPlanType.sport:
        return AppImages.up;
      case AfiaPlanType.family:
        return AppImages.heartt;
      case AfiaPlanType.premium:
        return AppImages.fourstar;
      default:
        return '';
    }
  }

  Color _getPlanIconBg(AfiaPlanType type) {
    switch (type) {
      case AfiaPlanType.basic:
        return const Color(0x1A27AE60); // light orange
      case AfiaPlanType.sport:
        return const Color(0x1AFFB37A); // light blue
      case AfiaPlanType.family:
        return const Color(0x1AFF9CB1); // light pink
      case AfiaPlanType.premium:
        return const Color(0x1ACDB8FF); // light green
    }
  }
}
