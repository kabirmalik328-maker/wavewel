import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final bool transparentBackground;
  final bool closeCurrentRouteBeforeGo;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    this.transparentBackground = false,
    this.closeCurrentRouteBeforeGo = false,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final homeProvider = context.read<HomeProvider>();

    return HomeBottomNavBar(
      provider: homeProvider,
      transparentBackground: transparentBackground,
      selectedIndexOverride: currentIndex,
      onIndexChanged: (index) => _handleTabNavigation(context, index),
    );
  }

  void _handleTabNavigation(BuildContext context, int index) {
    final homeProvider = context.read<HomeProvider>();
    if (homeProvider.selectedBottomNavIndex != index) {
      homeProvider.updateBottomNavIndex(index);
    }

    final router = GoRouter.of(context);
    String currentRoute = '';
    try {
      currentRoute = GoRouterState.of(context).matchedLocation;
    } catch (_) {
      currentRoute = '';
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

    if (currentRoute == targetRoute && !closeCurrentRouteBeforeGo) {
      return;
    }

    if (closeCurrentRouteBeforeGo && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }

    router.go(targetRoute);
  }
}
