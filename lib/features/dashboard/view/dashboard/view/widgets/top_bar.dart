import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:afiawellness/features/notifications/viewmodel/notification_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';

// import '../../viewmodel/home_provider.dart';
import 'package:go_router/go_router.dart';

class TopBar extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onNotificationTap;

  const TopBar({super.key, this.onMenuTap, this.onNotificationTap});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border(
              bottom: BorderSide(
                color: AppColors.cardBorderGray.withOpacity(0.5),
                width: 0.6,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                icon: SvgPicture.asset(
                  AppImages.menu,
                  width: 24.w,
                  height: 24.h,
                ),
                onPressed: onMenuTap ?? () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Expanded(
                child: Center(
                  child: SvgPicture.asset(
                    AppImages.logo,
                    height: 32.h,
                    color: AppColors.stableGreen,
                  ),
                ),
              ),
              Row(
                children: [
                  Consumer<NotificationViewModel>(
                    builder: (context, notifProvider, child) {
                      final hasNotifications =
                          notifProvider.notifications.isNotEmpty;

                      return Stack(
                        children: [
                          IconButton(
                            icon: SvgPicture.asset(
                              AppImages.bell,
                              width: 24.w,
                              height: 24.h,
                            ),
                            onPressed: onNotificationTap ?? () {},
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          if (hasNotifications)
                            Positioned(
                              top: 8.h,
                              right: 10.w,
                              child: Container(
                                width: 8.w,
                                height: 8.h,
                                decoration: BoxDecoration(
                                  color: AppColors.attentionOrange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  SizedBox(width: 6.w),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      final user = authProvider.user;
                      final avatar =
                          user?.userMetadata?["avatar_url"] ??
                          user?.userMetadata?["picture"];

                      return Row(
                        children: [
                          Stack(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  try {
                                    final homeViewModel =
                                        Provider.of<HomeProvider>(
                                          context,
                                          listen: false,
                                        );
                                    homeViewModel.updateBottomNavIndex(0);
                                  } catch (_) {}

                                  // Avoid re-entrant navigator operations from tap handlers.
                                  // If we are already on Home, tab update above is enough.
                                  try {
                                    if (GoRouterState.of(context).matchedLocation ==
                                        AppRoutes.home) {
                                      return;
                                    }
                                  } catch (_) {}

                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    if (!context.mounted) return;
                                    try {
                                      final current =
                                          GoRouterState.of(context).matchedLocation;
                                      if (current != AppRoutes.home) {
                                        context.go(AppRoutes.home);
                                      }
                                    } catch (_) {}
                                  });
                                },
                                child: Container(
                                  width: 36.w,
                                  height: 36.h,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: avatar == null
                                        ? const LinearGradient(
                                            colors: [
                                              AppColors
                                                  .onboardingOuterGreenStart,
                                              AppColors.onboardingOuterGreenEnd,
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                    border: Border.all(
                                      color: AppColors.white,
                                      width: 1.8.w,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.cardShadowDark
                                            .withOpacity(0.1),
                                        offset: Offset(0, 1),
                                        blurRadius: 2,
                                        spreadRadius: -1,
                                      ),
                                      BoxShadow(
                                        color: AppColors.cardShadowDark
                                            .withOpacity(0.1),
                                        offset: Offset(0, 1),
                                        blurRadius: 3,
                                        spreadRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: avatar != null
                                        ? Image.network(
                                            avatar,
                                            width: 36.w,
                                            height: 36.h,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                decoration: const BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      AppColors
                                                          .onboardingOuterGreenStart,
                                                      AppColors
                                                          .onboardingOuterGreenEnd,
                                                    ],
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                  ),
                                                ),
                                                child: Center(
                                                  child: SvgPicture.asset(
                                                    AppImages.pers,
                                                    width: 20.w,
                                                    height: 20.h,
                                                    color:
                                                        AppColors.stableGreen,
                                                  ),
                                                ),
                                              );
                                            },
                                          )
                                        : Container(
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  AppColors
                                                      .onboardingOuterGreenStart,
                                                  AppColors
                                                      .onboardingOuterGreenEnd,
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                            ),
                                            child: Center(
                                              child: SvgPicture.asset(
                                                AppImages.pers,
                                                width: 20.w,
                                                height: 20.h,
                                                color: AppColors.stableGreen,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),

                              Positioned(
                                bottom: 2,
                                right: 2,
                                child: Container(
                                  width: 10.w,
                                  height: 10.h,
                                  decoration: BoxDecoration(
                                    color: AppColors.stableGreen,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
