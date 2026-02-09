import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_images.dart';
import '../../profile/viewmodel/profile_provider.dart';

class MenuDrawer extends StatelessWidget {
  const MenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Drawer(
          backgroundColor: AppColors.white,
          child: SafeArea(
            child: Column(
              children: [
                // Header with close button and logo
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        AppImages.logo,
                        height: 32.h,
                        width: 32.w,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          AppStrings.afia.toUpperCase(),
                          style: AppTextStyles.drawerTitle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(AppIcons.close, size: 24.sp),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                Divider(height: 1.h, color: AppColors.borderLight),

                SizedBox(height: 24.h),

                // User Profile Section
                Consumer<ProfileProvider>(
                  builder: (context, profileProvider, child) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Icon(
                                AppIcons.person,
                                color: AppColors.primaryGreen,
                                size: 24.sp,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profileProvider.userName,
                                  style: AppTextStyles.drawerUserName,
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  profileProvider.userEmail,
                                  style: AppTextStyles.drawerUserEmail,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: 32.h),

                // Menu Items
                _buildMenuItem(
                  context,
                  icon: AppIcons.person,
                  label: AppStrings.profile.tr(),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to profile screen
                  },
                ),

                _buildMenuItem(
                  context,
                  icon: AppIcons.plans,
                  label: AppStrings.plans.tr(),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to plans screen
                  },
                ),

                _buildMenuItem(
                  context,
                  icon: AppIcons.relatives,
                  label: AppStrings.relatives.tr(),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to relatives screen
                  },
                ),

                _buildMenuItem(
                  context,
                  icon: AppIcons.devices,
                  label: AppStrings.devices.tr(),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to devices screen
                  },
                ),

                _buildMenuItem(
                  context,
                  icon: AppIcons.marketplace,
                  label: AppStrings.marketplace.tr(),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to marketplace screen
                  },
                ),

                const Spacer(),

                // Logout Button
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  child: InkWell(
                    onTap: () {
                      // Handle logout
                      Navigator.pop(context);
                    },
                    child: Row(
                      children: [
                        Icon(
                          AppIcons.logout,
                          color: AppColors.error,
                          size: 24.sp,
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          AppStrings.logout.tr(),
                          style: AppTextStyles.menuItem.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16.h),

                // Version Info
                Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: Text(
                    AppStrings.afiaHealthVersion.tr(),
                    style: AppTextStyles.menuVersion,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.textPrimary,
              size: 24.sp,
            ),
            SizedBox(width: 12.w),
            Text(
              label,
              style: AppTextStyles.menuItem,
            ),
            const Spacer(),
            Icon(
              AppIcons.chevronRight,
              color: AppColors.textSecondary,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
}
