import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/home/view/widgets/family_circle_section.dart';
import 'package:afiawellness/features/home/view/widgets/health_score_card.dart';
import 'package:afiawellness/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/home/view/widgets/status_card.dart';
import 'package:afiawellness/features/home/view/widgets/todays_activity_section.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_header.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_info_card.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_option_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/profile_logout_tile.dart';
import 'package:afiawellness/features/profile/view/widgets/afia_member_card.dart';
import 'package:afiawellness/features/exercise/view/exercise_screen.dart';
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
            return SafeArea(
              child: Scaffold(
                extendBody:
                    true, // ✅ important for center floating home button overlap
                backgroundColor: AppColors.backgroundColor,
                drawer: const MenuDrawer(),
                endDrawer: const NotificationsDrawer(),
              
                body: SafeArea(
                  child: Column(
                    children: [
                      // Show TopBar on Home and Exercise (hide on Profile)
                      if (provider.selectedBottomNavIndex != 0)
                        Builder(
                          builder: (context) => TopBar(
                            onMenuTap: () => Scaffold.of(context).openDrawer(),
                            onNotificationTap: () =>
                                Scaffold.of(context).openEndDrawer(),
                          ),
                        ),
              
                      // AnimatedSwitcher switches between Home, Profile, Exercise
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          transitionBuilder: (child, animation) {
                            final inAnim = Tween<Offset>(
                              begin: const Offset(0.0, 0.08),
                              end: Offset.zero,
                            ).animate(animation);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(position: inAnim, child: child),
                            );
                          },
                          child: _buildTabContent(provider),
                        ),
                      ),
                    ],
                  ),
                ),
              
                // ✅ New custom nav bar (Profile, Home center, Exercise) all clickable
                bottomNavigationBar: HomeBottomNavBar(provider: provider),
              ),
            );
          },
        );
      },
    );
  }

  // Returns the widget for the currently selected tab. Keyed for AnimatedSwitcher
  Widget _buildTabContent(HomeProvider provider) {
    switch (provider.selectedBottomNavIndex) {
      case 0: // Profile
        return SingleChildScrollView(
          key: const ValueKey('profile_tab'),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileHeader(
                name: 'Mohammad Ahmad',
                email: 'mohammad@example.com',
                onCompletePressed: () {},
                onBack: () => provider.updateBottomNavIndex(1),
              ),
              SizedBox(height: 12.h),
              ProfileInfoCard(
                afiaId: 'AFIA-2024-00123',
                name: 'Mohammad Ahmad',
                memberSince: 'January 15, 2024',
              ),
              SizedBox(height: 16.h),
              ProfileOptionTile(
                icon: AppIcons.settings,
                iconColor: AppColors.primaryBlue,
                iconBg: AppColors.lightBlueBackground,
                title: AppStrings.accountSettings.tr(),
                subtitle: AppStrings.manageInfoSecurity.tr(),
                onTap: () {},
              ),
              SizedBox(height: 12.h),
              ProfileLogoutTile(
                title: AppStrings.logout.tr(),
                subtitle: AppStrings.logoutSubtitle.tr(),
                onTap: () {},
              ),
              SizedBox(height: 12.h),
              const AfiaMemberCard(),
              SizedBox(height: 32.h),
            ],
          ),
        );

      case 2: // Exercise
        return SizedBox(
          key: const ValueKey('exercise_tab'),
          child: const ExerciseScreen(),
        );

      case 1: // Home (default)
      default:
        return SingleChildScrollView(
          key: const ValueKey('home_tab'),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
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
            ],
          ),
        );
    }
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
              colors: [
                AppColors.statusGreenGradientStart,
                AppColors.statusGreenGradientEnd,
              ],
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
              colors: [
                AppColors.statusOrangeGradientStart,
                AppColors.statusOrangeGradientEnd,
              ],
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
