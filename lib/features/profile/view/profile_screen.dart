import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/config/app_routes.dart';
import '../viewmodel/profile_provider.dart';
import '../../settings/view/account_settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                AppIcons.menu,
                color: AppColors.textPrimary,
                size: 24.sp,
              ),
              onPressed: () {
                // Open menu drawer
              },
            ),
            actions: [
              IconButton(
                icon: Icon(
                  AppIcons.notifications,
                  color: AppColors.textPrimary,
                  size: 24.sp,
                ),
                onPressed: () {
                  // Open notifications drawer
                },
              ),
              SizedBox(width: 8.w),
            ],
          ),
          body: SafeArea(
            child: Consumer2<ProfileProvider, AuthProvider>(
              builder: (context, profileProvider, authProvider, child) {
                return SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User profile card
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadowLight,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60.w,
                              height: 60.w,
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Builder(builder: (ctx) {
                                  final avatar = authProvider.user?.userMetadata?["avatar_url"] ?? authProvider.user?.userMetadata?["picture"];
                                  if (avatar != null && avatar.toString().trim().isNotEmpty) {
                                    return ClipOval(
                                      child: Image.network(
                                        avatar.toString(),
                                        width: 60.w,
                                        height: 60.w,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => SvgPicture.asset(
                                          AppImages.pers,
                                          color: AppColors.primaryGreen,
                                          width: 30.w,
                                          height: 30.w,
                                        ),
                                      ),
                                    );
                                  }

                                  return SvgPicture.asset(
                                    AppImages.pers,
                                    color: AppColors.primaryGreen,
                                    width: 30.w,
                                    height: 30.w,
                                  );
                                }),
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    authProvider.user?.userMetadata?['full_name'] ?? 
                                    authProvider.user?.email?.split('@').first ?? 
                                    'User',
                                    style: AppTextStyles.profileName,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    authProvider.user?.email ?? 'No email',
                                    style: AppTextStyles.profileSubtitle,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24.h),

                      // Devices section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.devices.tr(),
                            style: AppTextStyles.sectionHeader,
                          ),
                          TextButton(
                            onPressed: () {
                              // Navigate to devices screen
                            },
                            child: Text(
                              AppStrings.viewAll.tr(),
                              style: AppTextStyles.sectionLink,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12.h),

                      // Device card
                      if (profileProvider.devices.isNotEmpty)
                        ...profileProvider.devices.map(
                          (device) => Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.shadowLight,
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40.w,
                                  height: 40.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryGreen.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Icon(
                                    AppIcons.watchIcon,
                                    color: AppColors.primaryGreen,
                                    size: 24.sp,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        device.name,
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (device.description != null) ...[
                                        SizedBox(height: 2.h),
                                        Text(
                                          device.description!,
                                          style: AppTextStyles.settingsSubtitle,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  AppIcons.chevronRight,
                                  color: AppColors.textSecondary,
                                  size: 20.sp,
                                ),
                              ],
                            ),
                          ),
                        ),

                      SizedBox(height: 12.h),

                      // Account Settings
                      InkWell(
                        onTap: () {
                          // Navigate to account settings
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AccountSettingsScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadowLight,
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40.w,
                                height: 40.w,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Icon(
                                  AppIcons.settings,
                                  color: AppColors.primaryBlue,
                                  size: 24.sp,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  AppStrings.accountSettings.tr(),
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Icon(
                                AppIcons.chevronRight,
                                color: AppColors.textSecondary,
                                size: 20.sp,
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 24.h),

                      // Sign Out button
                      Center(
                        child: TextButton(
                          onPressed: () async {
                            // 1) Supabase/Auth logout
                            final authProvider = context.read<AuthProvider>();
                            await authProvider.signOut();

                            if (!context.mounted) return;

                            // 2) Navigate to SignIn (aap push chah rahe ho)
                            context.push(AppRoutes.signin);
                          },
                          child: Text(
                            AppStrings.signOut.tr(),
                            style: AppTextStyles.sectionLink.copyWith(
                              color: AppColors.error,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
