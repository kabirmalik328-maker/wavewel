import 'package:afiawellness/core/components/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';

import 'widgets/plans_app_bar.dart';
import 'widgets/plans_header.dart';
import 'widgets/afia_plan_card.dart';
import 'widgets/afia_why_choose_card.dart';
import '../../menu/view/menu_drawer_screen.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveScaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const PlansAppBar(),
        drawer: const MenuDrawer(),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            children: [
              SizedBox(height: 8.h),
              const PlansHeader(),
              SizedBox(height: 34.h),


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
                iconBgColor: Color(0xFFFFF4E6),
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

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
                iconBgColor: Color(0xFFEAF7FF),
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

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
                iconBgColor: Color(0xFFFFEEF2),
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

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
                iconBgColor: Color(0xFFEAF7F0),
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