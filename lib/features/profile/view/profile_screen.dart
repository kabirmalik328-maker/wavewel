import 'package:afiawellness/core/components/responsive_scaffold.dart';
import 'package:afiawellness/core/config/app_routes.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/profile/viewmodel/profile_provider.dart';
import 'package:afiawellness/features/settings/view/account_settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.auth.currentUser;
    final userName = user?.userMetadata?['full_name'] ?? 'Mohammad Ahmad';
    final userEmail = user?.email ?? 'mohammad@example.com';
    final afiaId = 'AFIA-2024-00123';
    final memberSince = 'January 15, 2024';

    return SafeArea(
      child: ResponsiveScaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Header with back button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BackButton(color: AppColors.textPrimary),
                ),
              ),

              SizedBox(height: 16.h),

              // User Avatar
              Container(
                width: 96.w,
                height: 96.w,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.person_outline,
                        size: 48.sp,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.white,
                            width: 2.w,
                          ),
                        ),
                        child: Icon(
                          Icons.check,
                          color: AppColors.white,
                          size: 18.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16.h),

              // User Name
              Text(
                userName,
                style: AppTextStyles.heading2.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              SizedBox(height: 4.h),

              // User Email
              Text(
                userEmail,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),

              SizedBox(height: 16.h),

              // Complete Profile Button
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.lightOrangeBackground,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 16.sp,
                      color: AppColors.warning,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      AppStrings.completeYourProfile.tr(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32.h),

              // Main Content Card
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10.r,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Progress
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.profileProgress.tr().toUpperCase(),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          '0%',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 8.h),

                    // Progress description
                    Text(
                      AppStrings.completeHealthInfo.tr(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Account Information Section
                    Text(
                      AppStrings.accountInformation.tr().toUpperCase(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Afia ID
                    _InfoRow(
                      label: AppStrings.afiaId.tr(),
                      value: afiaId,
                      showCopy: true,
                    ),

                    SizedBox(height: 12.h),

                    // Name
                    _InfoRow(
                      label: AppStrings.name.tr(),
                      value: userName,
                    ),

                    SizedBox(height: 12.h),

                    // Member Since
                    _InfoRow(
                      label: AppStrings.memberSince.tr(),
                      value: memberSince,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16.h),

              // Account Settings
              _OptionTile(
                icon: AppIcons.settings,
                iconColor: AppColors.primaryBlue,
                iconBg: AppColors.lightBlueBackground,
                title: AppStrings.accountSettings.tr(),
                subtitle: AppStrings.manageInfoSecurity.tr(),
                onTap: () {
                  // Navigate to account settings
                },
              ),

              SizedBox(height: 12.h),

              // Logout
              _OptionTile(
                icon: Icons.logout,
                iconColor: AppColors.error,
                iconBg: AppColors.lightRedBackground,
                title: AppStrings.logout.tr(),
                subtitle: AppStrings.logoutSubtitle.tr(),
                onTap: () async {
                  await SupabaseService.signOut();
                  if (context.mounted) {
                    context.go(AppRoutes.signin);
                  }
                },
              ),

              SizedBox(height: 16.h),

              // Afia Member Section
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.languageSelectedBgStart,
                      AppColors.languageSelectedBgEnd,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppColors.primaryGreen,
                          size: 24.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          AppStrings.afiaMember.tr(),
                          style: AppTextStyles.heading3.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      AppStrings.afiaMemberWelcome.tr(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showCopy;

  const _InfoRow({
    required this.label,
    required this.value,
    this.showCopy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11.sp,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (showCopy)
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.content_copy,
                color: AppColors.white,
                size: 18.sp,
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 24.sp,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }
}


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
