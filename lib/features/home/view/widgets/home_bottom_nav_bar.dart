// profile screen opened inline via HomeProvider selection
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_images.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../viewmodel/home_provider.dart';
import 'home_floating_action_button.dart';

class HomeBottomNavBar extends StatelessWidget {
  final HomeProvider provider;

  const HomeBottomNavBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final selectedIndex = provider.selectedBottomNavIndex;

    // ✅ same label style for ALL (Profile/Home/Exercise)
    final double labelSize = 12.sp;
    final FontWeight labelWeight = FontWeight.w400;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: 104.h,
        child: Stack(
          
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Bottom white bar
            Container(
              height: 76.h,
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Profile
                  Expanded(
                    child: _NavItem(
                      selected: selectedIndex == 0,
                      label: AppStrings.profile.tr(),
                      svgPath: AppImages.pers,
                      labelSize: labelSize,
                      labelWeight: labelWeight,
                      onTap: () => provider.updateBottomNavIndex(0),
                    ),
                  ),

                  // ✅ Center label ONLY (aligned baseline with others)
                  Expanded(
                    child: InkWell(
                      onTap: () => provider.updateBottomNavIndex(1),
                      child: Padding(
                        padding: EdgeInsets.only(top: 10.h),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // reserve icon space so text line matches left/right
                            // SizedBox(height: 28.h),
                            SizedBox(height: 16.h),
                            Text(
                              AppStrings.home.tr(),
                              style: AppTextStyles.bodySmall.copyWith(
                                fontSize: labelSize,
                                fontWeight: labelWeight,
                                color: (selectedIndex == 1)
                                    ? AppColors.stableGreen
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Exercise
                  Expanded(
                    child: _NavItem(
                      selected: selectedIndex == 2,
                      label: AppStrings.exercise.tr(),
                      svgPath: AppImages.exercise,
                      labelSize: labelSize,
                      labelWeight: labelWeight,
                      onTap: () => provider.updateBottomNavIndex(2),
                    ),
                  ),
                ],
              ),
            ),

            // Center floating Home circle button (clickable)
            Positioned(
              
              bottom: 44.h, // ✅ this sets circle above label like image
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => provider.updateBottomNavIndex(1),
                child: HomeFloatingActionButton(
                  selected: selectedIndex == 1,
                  transparentBackground: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------
// Internal nav item (Profile/Exercise)
// ----------------------------------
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
      child: Padding(
        padding: EdgeInsets.only(top: 0.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              svgPath,
              width: 24.w,
              height: 24.h,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: labelSize,
                fontWeight: labelWeight,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
