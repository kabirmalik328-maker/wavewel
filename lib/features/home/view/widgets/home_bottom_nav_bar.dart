import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';

class HomeBottomNavBar extends StatelessWidget {
  final HomeProvider provider;

  const HomeBottomNavBar({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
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
          provider.updateBottomNavIndex(index);
        },
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.stableGreen,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: Icon(AppIcons.person),
            label: AppStrings.profile.tr(),
          ),
          BottomNavigationBarItem(
            icon: SizedBox(height: 24.h),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.schoolOutlined),
            label: AppStrings.learning.tr(),
          ),
        ],
      ),
    );
  }
}
