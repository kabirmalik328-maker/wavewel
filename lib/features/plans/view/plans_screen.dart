import 'package:afiawellness/core/components/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveScaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const _PlansAppBar(),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            children: [
              SizedBox(height: 8.h),

              const _PlansHeader(),

              SizedBox(height: 22.h),

              // BASIC (Current)
              AfiaPlanCard(
                type: AfiaPlanType.basic,
                title: AppStrings.afiaBasic.tr(),
                description:
                    'Your current active plan. Daily wellness monitoring and basic insights.',
                price: AppStrings.free.tr(),
                features: const [
                  'Basic health monitoring',
                  'Steps & calories tracking',
                  '1 connected device',
                  '1 profile',
                ],
                isCurrent: true,
                buttonText: 'Active Now',
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

              // SPORT (Coming Soon)
              AfiaPlanCard(
                type: AfiaPlanType.sport,
                title: AppStrings.afiaSport.tr(),
                description:
                    'Real-time exercise metrics, pro coaching, and performance analytics.',
                price: '\$9.99/mo',
                features: const [
                  'All Basic features',
                  'Advanced workout tracking',
                  'Custom training plans',
                  '3 connected devices',
                  'Performance analytics',
                ],
                isComingSoon: true,
                buttonText: AppStrings.comingSoon.tr(),
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

              // FAMILY (Coming Soon)
              AfiaPlanCard(
                type: AfiaPlanType.family,
                title: AppStrings.afiaFamily.tr(),
                description:
                    'Complete family wellness plan. Shared tracking and secure data sharing.',
                price: '\$24.99/mo',
                features: const [
                  'All Sport features',
                  'Up to 6 profiles',
                  'Unlimited devices',
                  'Family member tracking',
                  'Family health reports',
                  'Consent management',
                ],
                isComingSoon: true,
                buttonText: AppStrings.comingSoon.tr(),
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

              // PREMIUM (Coming Soon)
              AfiaPlanCard(
                type: AfiaPlanType.premium,
                title: AppStrings.afiaPremium.tr(),
                description:
                    'The ultimate experience. AI insights, health consultations, and priority support.',
                price: '\$49.99/mo',
                features: const [
                  'All Family features',
                  'AI-powered analytics',
                  'Health consultations',
                  'Personalized nutrition',
                  '24/7 priority support',
                  'Early feature access',
                ],
                isComingSoon: true,
                buttonText: AppStrings.comingSoon.tr(),
                onPressed: () {},
              ),

              SizedBox(height: 22.h),

              const AfiaWhyChooseCard(),

              SizedBox(height: 28.h),
            ],
          ),
        ),
      ),
    );
  }
}

/// ------------------------------
/// AppBar (Image-like)
/// ------------------------------
class _PlansAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PlansAppBar();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Color(0xffFFFFFF).withOpacity(0.95),
      elevation: 0,
      centerTitle: true,
      title: Text(
        AppStrings.afiaPlans.tr(),
        style: AppTextStyles.heading3.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
      leadingWidth: 64.w,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.w),
        child: _RoundIconButton(
          icon: Icons.arrow_back,
          onTap: () => Navigator.maybePop(context),
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 12.w),
          child: _RoundIconButton(
            icon: Icons.menu_rounded,
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Container(
          width: 44.w,
          height: 44.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.textPrimary, size: 22.sp),
        ),
      ),
    );
  }
}

/// ------------------------------
/// Header (Crown + Title + Subtitle)
/// ------------------------------
class _PlansHeader extends StatelessWidget {
  const _PlansHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CrownBadge(),
        SizedBox(height: 14.h),
        Text(
          AppStrings.choosePerfectPlan.tr(),
          style: AppTextStyles.heading2.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 10.h),
        Text(
          AppStrings.planSubtitle.tr(),
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CrownBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64.w,
      height: 64.w,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7F0),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Icon(
        Icons.crop,
        color: AppColors.primaryGreen,
        size: 30.sp,
      ),
    );
  }
}

/// ------------------------------
/// Plan Card (Complete custom widget)
/// ------------------------------
enum AfiaPlanType { basic, sport, family, premium }

class AfiaPlanCard extends StatelessWidget {
  final AfiaPlanType type;
  final String title;
  final String description;
  final String price;
  final List<String> features;
  final bool isCurrent;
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
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PlanTopRow(
                accent: theme.accent,
                icon: theme.icon,
                title: title,
                description: description,
              ),
              SizedBox(height: 14.h),

              // Only show price for non-coming-soon (like your image)
              if (!isComingSoon)
                Text(
                  price,
                  style: AppTextStyles.heading1.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),

              if (!isComingSoon) SizedBox(height: 10.h),

              Divider(
                color: AppColors.textSecondary.withOpacity(0.12),
                height: 22.h,
              ),

              _PlanFeatureList(
                accent: theme.accent,
                features: features,
              ),

              SizedBox(height: 6.h),

              _PlanActionButton(
                accent: theme.accent,
                text: buttonText,
                isCurrent: isCurrent,
                isComingSoon: isComingSoon,
                onPressed: onPressed,
              ),
            ],
          ),
        ),

        if (isCurrent)
          _CurrentPlanBadge(
            accent: theme.accent,
          ),

        if (isComingSoon)
          const _ComingSoonFloatingPill(),
      ],
    );
  }
}

class AfiaPlanTheme {
  final Color accent;
  final Color border;
  final Color background;
  final IconData icon;

  const AfiaPlanTheme({
    required this.accent,
    required this.border,
    required this.background,
    required this.icon,
  });

  factory AfiaPlanTheme.fromType(AfiaPlanType type) {
    switch (type) {
      case AfiaPlanType.basic:
        return AfiaPlanTheme(
          accent: AppColors.primaryGreen,
          border: AppColors.primaryGreen,
          background: const Color(0xFFEAF7F0),
          icon: Icons.health_and_safety_outlined,
        );
      case AfiaPlanType.sport:
        return const AfiaPlanTheme(
          accent: Color(0xFFFF7A00),
          border: Color(0xFFFFC08A),
          background: Color(0xFFFFF6ED),
          icon: Icons.bolt_rounded,
        );
      case AfiaPlanType.family:
        return const AfiaPlanTheme(
          accent: Color(0xFFFF2D55),
          border: Color(0xFFFF9CB1),
          background: Color(0xFFFFF2F5),
          icon: Icons.favorite_rounded,
        );
      case AfiaPlanType.premium:
        return const AfiaPlanTheme(
          accent: Color(0xFF9F7AFF),
          border: Color(0xFFCDB8FF),
          background: Color(0xFFF6F1FF),
          icon: Icons.star_rounded,
        );
    }
  }
}

class _PlanTopRow extends StatelessWidget {
  final Color accent;
  final IconData icon;
  final String title;
  final String description;

  const _PlanTopRow({
    required this.accent,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44.w,
          height: 44.w,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Icon(icon, color: accent, size: 22.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.heading3.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                description,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanFeatureList extends StatelessWidget {
  final Color accent;
  final List<String> features;

  const _PlanFeatureList({
    required this.accent,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: features
          .map(
            (f) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                children: [
                  Container(
                    width: 22.w,
                    height: 22.w,
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, size: 14.sp, color: accent),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      f,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary.withOpacity(0.75),
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _PlanActionButton extends StatelessWidget {
  final Color accent;
  final String text;
  final bool isCurrent;
  final bool isComingSoon;
  final VoidCallback onPressed;

  const _PlanActionButton({
    required this.accent,
    required this.text,
    required this.isCurrent,
    required this.isComingSoon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = isCurrent || isComingSoon;

    final bg = isCurrent
        ? const Color(0xFFE5EAF0) // image-like for Active Now
        : (isComingSoon ? accent.withOpacity(0.55) : accent);

    final fg = isCurrent ? const Color(0xFF607089) : Colors.white;

    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: disabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: bg,
          disabledBackgroundColor: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
        child: Text(
          text,
          style: AppTextStyles.button.copyWith(
            fontWeight: FontWeight.w800,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _CurrentPlanBadge extends StatelessWidget {
  final Color accent;

  const _CurrentPlanBadge({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -14.h,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check, color: Colors.white, size: 16.sp),
              SizedBox(width: 8.w),
              Text(
                'CURRENT PLAN',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonFloatingPill extends StatelessWidget {
  const _ComingSoonFloatingPill();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 88.h,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: AppColors.textSecondary.withOpacity(0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('🎉', style: TextStyle(fontSize: 14.sp)),
              SizedBox(width: 8.w),
              Text(
                'Coming Soon',
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ------------------------------
/// Why Choose Card (single container like image)
/// ------------------------------
class AfiaWhyChooseCard extends StatelessWidget {
  const AfiaWhyChooseCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            AppStrings.whyChooseAfia.tr(),
            style: AppTextStyles.heading3.copyWith(
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: const [
              Expanded(
                child: _WhyItem(
                  icon: Icons.shield_outlined,
                  color: Color(0xFF20B26B),
                  title: 'Safe & Secure',
                  subtitle: 'Your data protected',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _WhyItem(
                  icon: Icons.trending_up,
                  color: Color(0xFF2F80ED),
                  title: 'Advanced Tracking',
                  subtitle: 'Real-time insights',
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: const [
              Expanded(
                child: _WhyItem(
                  icon: Icons.people_outline,
                  color: Color(0xFFFF2D55),
                  title: 'Family Friendly',
                  subtitle: 'Shared plans',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _WhyItem(
                  icon: Icons.star_outline,
                  color: Color(0xFF9F7AFF),
                  title: 'Premium Support',
                  subtitle: '24/7 assistance',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WhyItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _WhyItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 46.w,
          height: 46.w,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Icon(icon, color: color, size: 22.sp),
        ),
        SizedBox(height: 10.h),
        Text(
          title,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4.h),
        Text(
          subtitle,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11.sp,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}