import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/home/view/widgets/family_circle_section.dart';
import 'package:afiawellness/features/home/view/widgets/health_score_card.dart';
import 'package:afiawellness/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/home/view/widgets/home_floating_action_button.dart';
import 'package:afiawellness/features/home/view/widgets/status_card.dart';
import 'package:afiawellness/features/home/view/widgets/todays_activity_section.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/home/view/widgets/wellness_trend_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../viewmodel/home_provider.dart';
import '../../menu/view/menu_drawer.dart';
import '../../notifications/view/notifications_drawer.dart';
import '../../profile/view/profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeProvider(),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Consumer<HomeProvider>(
          builder: (context, provider, child) {
            // Handle navigation based on bottom nav index
            if (provider.selectedBottomNavIndex == 0) {
              return const ProfileScreen();
            }

            return SafeArea(
              child: Scaffold(
                backgroundColor: AppColors.backgroundColor,
                drawer: const MenuDrawer(),
                endDrawer: const NotificationsDrawer(),
                body: SafeArea(
                  child: Column(
                    children: [
                      Builder(
                        builder: (context) => TopBar(
                          onMenuTap: () {
                            Scaffold.of(context).openDrawer();
                          },
                          onNotificationTap: () {
                            Scaffold.of(context).openEndDrawer();
                          },
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildStatusCards(provider),
                              SizedBox(height: 16.h),
                              _buildHealthAndWellnessCards(provider),
                              SizedBox(height: 20.h),
                              FamilyCircleSection(provider: provider),
                              SizedBox(height: 20.h),
                              TodaysActivitySection(provider: provider),
                              SizedBox(height: 80.h),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: HomeBottomNavBar(provider: provider),
                floatingActionButton: HomeFloatingActionButton(),
                floatingActionButtonLocation:
                    FloatingActionButtonLocation.centerDocked,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusCards(HomeProvider provider) {
    return Row(
      children: [
        Expanded(
          child: StatusCard(
            icon: AppIcons.checkCircleOutline,
            iconColor: AppColors.stableGreen,
            backgroundColor: AppColors.statusGreenBackground.withOpacity(0.8),
            gradient: const LinearGradient(
              colors: [AppColors.statusGreenGradientStart, AppColors.statusGreenGradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderColor: AppColors.statusGreenBorder.withOpacity(0.8),
            iconAsset: AppImages.check,
            titleStyle: AppTextStyles.statusCardTitleGreen,
            valueStyle: AppTextStyles.statusCardValueGreen,
            descriptionStyle: AppTextStyles.statusCardDescription,
            title: AppStrings.currentStatus.tr(),
            value: provider.currentStatus,
            description: provider.currentStatusDescription,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: StatusCard(
            icon: AppIcons.warningAmber,
            iconColor: AppColors.attentionOrange,
            backgroundColor: AppColors.statusOrangeBackground.withOpacity(0.8),
            gradient: const LinearGradient(
              colors: [AppColors.statusOrangeGradientStart, AppColors.statusOrangeGradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderColor: AppColors.statusOrangeBorder.withOpacity(0.8),
            iconAsset: AppImages.invalid,
            center: true,
            titleStyle: AppTextStyles.statusCardTitleOrange,
            valueStyle: AppTextStyles.statusCardValueOrange,
            descriptionStyle: AppTextStyles.statusCardDescription,
            title: AppStrings.futureOutlook.tr(),
            value: provider.futureOutlook,
            description: provider.futureOutlookDescription,
          ),
        ),
      ],
    );
  }

  Widget _buildHealthAndWellnessCards(HomeProvider provider) {
    return Row(
      children: [
        Expanded(child: HealthScoreCard(provider: provider)),
        SizedBox(width: 12.w),
        Expanded(child: WellnessTrendCard(provider: provider)),
      ],
    );
  }
}
