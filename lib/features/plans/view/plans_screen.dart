import 'package:afiawellness/core/components/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveScaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: BackButton(color: AppColors.textPrimary),
          centerTitle: true,
          title: Text(
            AppStrings.afiaPlans.tr(),
            style: AppTextStyles.heading3.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.menu,
                color: AppColors.textPrimary,
                size: 24.sp,
              ),
              onPressed: () {},
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              SizedBox(height: 8.h),

              // Crown Icon
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.lightGreenBackground,
                      AppColors.globeGradientEnd,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.workspace_premium,
                  color: AppColors.primaryGreen,
                  size: 32.sp,
                ),
              ),

              SizedBox(height: 16.h),

              // Title
              Text(
                AppStrings.choosePerfectPlan.tr(),
                style: AppTextStyles.heading2.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 8.h),

              // Subtitle
              Text(
                AppStrings.planSubtitle.tr(),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 32.h),

              // Afia Basic Plan (Free)
              _PlanCard(
                name: AppStrings.afiaBasic.tr(),
                description: AppStrings.basicPlanDesc.tr(),
                price: AppStrings.free.tr(),
                color: AppColors.primaryGreen,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.statusGreenGradientStart,
                    AppColors.statusGreenGradientEnd,
                  ],
                ),
                borderColor: AppColors.statusGreenBorder,
                features: [
                  'Basic health monitoring',
                  'Track & Lifestyle insights',
                  '1 connected device',
                ],
                buttonText: AppStrings.activateNow.tr(),
                isCurrent: true,
                onTap: () {},
              ),

              SizedBox(height: 16.h),

              // Afia Sport Plan
              _PlanCard(
                name: AppStrings.afiaSport.tr(),
                description: AppStrings.sportPlanDesc.tr(),
                price: '\$9.99/mo',
                color: Color(0xFFFF7A00),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFF4E6),
                    Color(0xFFFFE8D6),
                  ],
                ),
                borderColor: Color(0xFFFFDAB3),
                features: [
                  'Advanced sports tracking',
                  'Workout',
                  'Footstep',
                  'Coming Soon',
                  'Performance analytics',
                ],
                buttonText: AppStrings.comingSoon.tr(),
                isComingSoon: true,
                onTap: () {},
              ),

              SizedBox(height: 16.h),

              // Afia Family Plan
              _PlanCard(
                name: AppStrings.afiaFamily.tr(),
                description: AppStrings.familyPlanDesc.tr(),
                price: '\$24.99/mo',
                color: Color(0xFFFF2D55),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFF0F3),
                    Color(0xFFFFE5EB),
                  ],
                ),
                borderColor: Color(0xFFFFCCD6),
                features: [
                  'Up to 5 members',
                  'Family dashboard',
                  'Health insights',
                  'Coming Soon',
                  'Shared health reports',
                ],
                buttonText: AppStrings.comingSoon.tr(),
                isComingSoon: true,
                onTap: () {},
              ),

              SizedBox(height: 16.h),

              // Afia Premium Plan
              _PlanCard(
                name: AppStrings.afiaPremium.tr(),
                description: AppStrings.premiumPlanDesc.tr(),
                price: '\$49.99/mo',
                color: Color(0xFF9F7AFF),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF5F0FF),
                    Color(0xFFEFE8FF),
                  ],
                ),
                borderColor: Color(0xFFDCC9FF),
                features: [
                  'All Family features',
                  'Priority support',
                  'Personalized wellness',
                  'Coming Soon',
                  'Early Access features',
                ],
                buttonText: AppStrings.comingSoon.tr(),
                isComingSoon: true,
                onTap: () {},
              ),

              SizedBox(height: 32.h),

              // Why Choose Afia
              Text(
                AppStrings.whyChooseAfia.tr(),
                style: AppTextStyles.heading3.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              SizedBox(height: 24.h),

              Row(
                children: [
                  Expanded(
                    child: _FeatureBox(
                      icon: Icons.shield_outlined,
                      color: AppColors.primaryGreen,
                      title: AppStrings.safeSecure.tr(),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _FeatureBox(
                      icon: Icons.track_changes,
                      color: AppColors.primaryBlue,
                      title: AppStrings.advancedTracking.tr(),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              Row(
                children: [
                  Expanded(
                    child: _FeatureBox(
                      icon: Icons.people_outline,
                      color: Color(0xFFFF2D55),
                      title: AppStrings.familyFriendly.tr(),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _FeatureBox(
                      icon: Icons.support_agent,
                      color: Color(0xFF9F7AFF),
                      title: AppStrings.premiumSupport.tr(),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String name;
  final String description;
  final String price;
  final Color color;
  final Gradient gradient;
  final Color borderColor;
  final List<String> features;
  final String buttonText;
  final bool isCurrent;
  final bool isComingSoon;
  final VoidCallback onTap;

  const _PlanCard({
    required this.name,
    required this.description,
    required this.price,
    required this.color,
    required this.gradient,
    required this.borderColor,
    required this.features,
    required this.buttonText,
    this.isCurrent = false,
    this.isComingSoon = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Plan Header
              Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.workspace_premium,
                      color: color,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: AppTextStyles.heading3.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          description,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11.sp,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

          SizedBox(height: 16.h),

          // Price
          if (!isComingSoon)
            Text(
              price,
              style: AppTextStyles.heading1.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),

          SizedBox(height: 16.h),

          // Features
          ...features.map((feature) {
            final isComingSoonFeature = feature.contains('Coming Soon');
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                children: [
                  Icon(
                    isComingSoonFeature ? Icons.schedule : Icons.check_circle,
                    color: isComingSoonFeature ? AppColors.textSecondary : color,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isComingSoonFeature
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        decoration: isComingSoonFeature
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),

          SizedBox(height: 16.h),

          // Button
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: isComingSoon ? null : onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: isComingSoon
                    ? AppColors.textSecondary.withOpacity(0.3)
                    : (isCurrent ? AppColors.white : color),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  side: isCurrent
                      ? BorderSide(color: color, width: 1.5)
                      : BorderSide.none,
                ),
              ),
              child: Text(
                buttonText,
                style: AppTextStyles.button.copyWith(
                  fontSize: 16.sp,
                  color: isComingSoon
                      ? AppColors.textSecondary
                      : (isCurrent ? color : AppColors.white),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),],
          
        )),

        // Current Plan Badge (top center) - visible when isCurrent
        if (isCurrent)
          Positioned(
            top: -10.h,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withOpacity(0.18),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Text(
                  'CURRENT PLAN',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FeatureBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;

  const _FeatureBox({
    required this.icon,
    required this.color,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
