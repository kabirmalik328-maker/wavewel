import 'package:afiawellness/features/dashboard/view/dashboard/controller/home_controller.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/services/home_service.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/ai_health_timeline_section.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/family_circle_section.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/todays_activity_section.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/top_bar.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/wellness_past_days_section.dart';

import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/profile/view/profile_screen.dart';
import 'package:afiawellness/features/dashboard/view/exercise/view/exercise_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer/view/menu_drawer_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeScreenContent();
  }
}

class _HomeScreenContent extends StatefulWidget {
  const _HomeScreenContent();

  @override
  State<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<_HomeScreenContent> {
  late HomeController _controller;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<HomeProvider>();
    _controller = HomeController(
      context: context,
      viewModel: viewModel,
      service: HomeService(),
    );
    _controller.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, viewModel, child) {
        return SafeArea(
          child: Scaffold(
            extendBody: true,
            backgroundColor: AppColors.backgroundColor,
            drawer: const MenuDrawer(),
            body: Stack(
              children: [
                Column(
                  children: [
                    Builder(
                      builder: (context) => TopBar(
                        onMenuTap: () => Scaffold.of(context).openDrawer(),
                        onNotificationTap: () {
                          Navigator.of(
                            context,
                          ).push(_createNotificationRoute());
                        },
                      ),
                    ),
                    if (viewModel.sahhaTablesMissing)
                      _buildSahhaMissingBanner(viewModel),
                    Expanded(
                      child: IndexedStack(
                        index: viewModel.selectedBottomNavIndex,
                        children: [
                          const ProfileScreen(
                            showHeader: true,
                            showBottomNavigation: false,
                            showTopBar: false,
                          ),
                          _buildHomeTab(viewModel),
                          const ExerciseScreen(showBottomNavigation: false),
                        ],
                      ),
                    ),
                  ],
                ),
                if (viewModel.isFetchingSahha) _buildLoadingOverlay(),
              ],
            ),
            bottomNavigationBar: HomeBottomNavBar(provider: viewModel),
            floatingActionButton: viewModel.selectedBottomNavIndex == 0
                ? null
                : FloatingActionButton(
                    onPressed: () => _controller.handleFetchHealthData(),
                    backgroundColor: AppColors.statusGreenGradientStart,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: const Icon(
                      AppIcons.cloudDownload,
                      color: AppColors.stableGreen,
                      size: 28,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildSahhaMissingBanner(HomeProvider viewModel) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: MaterialBanner(
        content: Text(
          '${AppStrings.sahhaTablesMissing.tr()}: ${viewModel.missingSahhaTables.join(', ')}.',
          style: const TextStyle(color: AppColors.white),
        ),
        backgroundColor: AppColors.attentionOrange,
        actions: [
          TextButton(
            onPressed: () => _controller.handleCopySql('SQL_STRING_HERE'),
            child: Text(
              AppStrings.copySql.tr(),
              style: const TextStyle(color: AppColors.white),
            ),
          ),
          TextButton(
            onPressed: () => _controller.checkSahhaTables(),
            child: Text(
              AppStrings.verify.tr(),
              style: const TextStyle(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Positioned.fill(
      child: Container(
        color: AppColors.black.withValues(alpha: 0.35),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.white),
            const SizedBox(height: 12),
            Text(
              AppStrings.fetchingHealthData.tr(),
              style: const TextStyle(color: AppColors.white),
            ),
          ],
        ),
      ),
    );
  }

  Route<dynamic> _createNotificationRoute() {
    return PageRouteBuilder<dynamic>(
      pageBuilder: (context, animation, secondaryAnimation) =>
          const NotificationScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: Curves.easeOut));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  Widget _buildHomeTab(HomeProvider viewModel) {
    return RefreshIndicator(
      onRefresh: () => _controller.loadData(),
      color: AppColors.stableGreen,
      child: SingleChildScrollView(
        key: ValueKey('home_tab_${viewModel.dataVersion}'),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AiHealthTimelineSection(),
            SizedBox(height: 16.h),
            const TodaysActivitySection(),
            SizedBox(height: 20.h),
            const WellnessPastDaysSection(),
            SizedBox(height: 20.h),
            FamilyCircleSection(provider: viewModel),
            SizedBox(height: 120.h),
          ],
        ),
      ),
    );
  }
}
