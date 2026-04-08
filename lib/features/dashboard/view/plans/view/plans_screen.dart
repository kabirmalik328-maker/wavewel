import 'package:afiawellness/shared/components/responsive_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

import 'widgets/plans_app_bar.dart';
import 'widgets/plans_header.dart';
import 'widgets/afia_plan_card.dart';
import 'widgets/afia_why_choose_card.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/dashboard/view/widgets/app_bottom_navigation.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ResponsiveScaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const PlansAppBar(),
        drawer: const MenuDrawer(),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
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
                description: AppStrings.basicPlanDesc.tr(),
                price: AppStrings.free.tr(),
                priceFontSize: 24,
                features: [
                  AppStrings.basicPlanFeature1.tr(),
                  AppStrings.basicPlanFeature2.tr(),
                  AppStrings.basicPlanFeature3.tr(),
                  AppStrings.basicPlanFeature4.tr(),
                ],
                isCurrent: true,
                buttonText: AppStrings.activateNow.tr(),
                iconBgColor: AppColors.lightOrangeBackground,
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

              AfiaPlanCard(
                type: AfiaPlanType.sport,
                title: AppStrings.afiaSport.tr(),
                description: AppStrings.sportPlanDesc.tr(),
                price: AppStrings.sportPlanPriceMonthly.tr(),
                features: [
                  AppStrings.sportPlanFeature1.tr(),
                  AppStrings.sportPlanFeature2.tr(),
                  AppStrings.sportPlanFeature3.tr(),
                  AppStrings.sportPlanFeature4.tr(),
                  AppStrings.sportPlanFeature5.tr(),
                ],
                isComingSoon: true,
                buttonText: AppStrings.comingSoon.tr(),
                iconBgColor: AppColors.lightBlueBackground,
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

              AfiaPlanCard(
                type: AfiaPlanType.family,
                title: AppStrings.afiaFamily.tr(),
                description: AppStrings.familyPlanDesc.tr(),
                price: AppStrings.familyPlanPriceMonthly.tr(),
                features: [
                  AppStrings.familyPlanFeature1.tr(),
                  AppStrings.familyPlanFeature2.tr(),
                  AppStrings.familyPlanFeature3.tr(),
                  AppStrings.familyPlanFeature4.tr(),
                  AppStrings.familyPlanFeature5.tr(),
                  AppStrings.familyPlanFeature6.tr(),
                ],
                isComingSoon: true,
                buttonText: AppStrings.comingSoon.tr(),
                iconBgColor: AppColors.lightPinkBackground,
                onPressed: () {},
              ),

              SizedBox(height: 16.h),

              AfiaPlanCard(
                type: AfiaPlanType.premium,
                title: AppStrings.afiaPremium.tr(),
                description: AppStrings.premiumPlanDesc.tr(),
                price: AppStrings.premiumPlanPriceMonthly.tr(),
                features: [
                  AppStrings.premiumPlanFeature1.tr(),
                  AppStrings.premiumPlanFeature2.tr(),
                  AppStrings.premiumPlanFeature3.tr(),
                  AppStrings.premiumPlanFeature4.tr(),
                  AppStrings.premiumPlanFeature5.tr(),
                  AppStrings.premiumPlanFeature6.tr(),
                ],
                isComingSoon: true,
                buttonText: AppStrings.comingSoon.tr(),
                iconBgColor: AppColors.lightGreenBg,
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

