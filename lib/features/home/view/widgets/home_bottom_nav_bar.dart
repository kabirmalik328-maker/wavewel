import 'package:afiawellness/features/profile/view/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_images.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';
// import '../../../profile/view/widgets/profile_bottom_sheet.dart';

class HomeBottomNavBar extends StatelessWidget {
  final HomeProvider provider;

  const HomeBottomNavBar({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowLight,
                blurRadius: 8,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: provider.selectedBottomNavIndex,
            onTap: (index) {
              if (index == 0) {
                // Show profile screen as a modal bottom sheet or navigate to it
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => ProfileScreen(),
                );
              } else {
                provider.updateBottomNavIndex(index);
              }
            },
            backgroundColor: AppColors.white,
            selectedItemColor: AppColors.stableGreen,
            unselectedItemColor: AppColors.textSecondary,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            selectedFontSize: 12.sp,
            unselectedFontSize: 12.sp,
            items: [
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: SvgPicture.asset(
                    AppImages.pers,
                    width: 24.w,
                    height: 24.h,
                    colorFilter: ColorFilter.mode(
                      provider.selectedBottomNavIndex == 0
                          ? AppColors.stableGreen
                          : AppColors.textSecondary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                label: AppStrings.profile.tr(),
              ),
              BottomNavigationBarItem(
                icon: SizedBox(height: 26.h),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: SvgPicture.asset(
                    AppImages.exercise,
                    width: 24.w,
                    height: 24.h,
                    colorFilter: ColorFilter.mode(
                      provider.selectedBottomNavIndex == 2
                          ? AppColors.stableGreen
                          : AppColors.textSecondary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                label: AppStrings.exercise.tr(),
              ),
            ],
          ),
        );
      },
    );
  }
}
