import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/features/dashboard/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/dashboard/viewmodel/home_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavigation({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final homeProvider = context.watch<HomeProvider>();

    if (homeProvider.selectedBottomNavIndex != currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final provider = context.read<HomeProvider>();
        if (provider.selectedBottomNavIndex != currentIndex) {
          provider.updateBottomNavIndex(currentIndex);
        }
      });
    }

    return HomeBottomNavBar(
      provider: homeProvider,
      onIndexChanged: (index) => _handleTabNavigation(context, index),
    );
  }

  void _handleTabNavigation(BuildContext context, int index) {
    final homeProvider = context.read<HomeProvider>();
    if (homeProvider.selectedBottomNavIndex != index) {
      homeProvider.updateBottomNavIndex(index);
    }

    final String targetRoute;
    switch (index) {
      case 0:
        targetRoute = AppRoutes.profile;
        break;
      case 2:
        targetRoute = AppRoutes.exercise;
        break;
      case 1:
      default:
        targetRoute = AppRoutes.home;
        break;
    }

    context.go(targetRoute);
  }
}

