// import 'package:afiawellness/features/dashboard/viewmodel/home_provider.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
// import '../viewmodel/home_provider.dart';
import 'home_floating_action_button.dart';


class HomeBottomNavBar extends StatelessWidget {
  final HomeViewModelBase provider;
  final ValueChanged<int>? onIndexChanged;
  final bool transparentBackground;
  final int? selectedIndexOverride;

  const HomeBottomNavBar({
    super.key,
    required this.provider,
    this.onIndexChanged,
    this.transparentBackground = false,
    this.selectedIndexOverride,
  });

  @override
  Widget build(BuildContext context) {
    context.locale;
    final selectedIndex =
        selectedIndexOverride ?? provider.selectedBottomNavIndex;
    final navBackgroundColor = transparentBackground
        ? AppColors.transparent
        : AppColors.white;
    final navShadow = transparentBackground
        ? const <BoxShadow>[]
        : <BoxShadow>[
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ];

    return SafeArea(
      top: false,
      child: Material(
        color: AppColors.transparent,
        child: SizedBox(
          height: 118.h,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              const Positioned.fill(
                child: ColoredBox(color: AppColors.transparent),
              ),
              Container(
                height: 86.h,
                decoration: BoxDecoration(
                  color: navBackgroundColor,
                  boxShadow: navShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _NavItem(
                        selected: selectedIndex == 0,
                        label: AppStrings.profile.tr(),
                        svgPath: AppImages.pers,
                        labelSize: 12.sp,
                        labelWeight: FontWeight.w400,
                        onTap: () {
                          debugPrint('HomeBottomNavBar: profile tab tapped');
                          if (onIndexChanged != null) {
                            onIndexChanged!(0);
                          } else {
                            provider.updateBottomNavIndex(0);
                          }
                        },
                      ),
                    ),

                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          debugPrint('HomeBottomNavBar: home tab tapped');
                          if (onIndexChanged != null) {
                            onIndexChanged!(1);
                          } else {
                            provider.updateBottomNavIndex(1);
                          }
                        },
                        child: SizedBox.expand(
                          child: Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(height: 14.h),
                                Text(
                                  AppStrings.home.tr(),
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: selectedIndex == 1
                                        ? AppColors.stableGreen
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    Expanded(
                      child: _NavItem(
                        selected: selectedIndex == 2,
                        label: AppStrings.exercise.tr(),
                        svgPath: AppImages.exercise,
                        labelSize: 12.sp,
                        labelWeight: FontWeight.w400,
                        onTap: () {
                          debugPrint('HomeBottomNavBar: exercise tab tapped');
                          if (onIndexChanged != null) {
                            onIndexChanged!(2);
                          } else {
                            provider.updateBottomNavIndex(2);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              Positioned(
                bottom: 48.h,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () {
                    debugPrint('HomeBottomNavBar: FAB tapped (home)');
                    if (onIndexChanged != null) {
                      onIndexChanged!(1);
                    } else {
                      provider.updateBottomNavIndex(1);
                    }
                  },
                  child: SizedBox(
                    width: 64.w,
                    height: 64.h,
                    child: HomeFloatingActionButton(
                      selected: selectedIndex == 1,
                      transparentBackground: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final bool selected;
  final String label;
  final String svgPath;
  final VoidCallback onTap;
  final double labelSize;
  final FontWeight labelWeight;

  const _NavItem({
    required this.selected,
    required this.label,
    required this.svgPath,
    required this.onTap,
    required this.labelSize,
    required this.labelWeight,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.stableGreen : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            svgPath,
            width: 24.w,
            height: 24.h,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          SizedBox(height: 4.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: labelSize,
                fontWeight: labelWeight,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}