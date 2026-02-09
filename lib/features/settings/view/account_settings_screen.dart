import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../viewmodel/account_settings_provider.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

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
                AppIcons.arrowBack,
                color: AppColors.textPrimary,
                size: 24.sp,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              AppStrings.accountSettings.tr(),
              style: AppTextStyles.drawerTitle,
            ),
            centerTitle: false,
          ),
          body: SafeArea(
            child: Consumer<AccountSettingsProvider>(
              builder: (context, settingsProvider, child) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PERSONAL INFORMATION
                    _buildSectionHeader(AppStrings.personalInformation.tr()),
                    SizedBox(height: 12.h),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.person,
                      iconColor: AppColors.primaryGreen,
                      iconBackground: AppColors.primaryGreen.withOpacity(0.1),
                      title: AppStrings.name.tr(),
                      subtitle: settingsProvider.userName,
                      onTap: () {
                        // Navigate to edit name
                      },
                    ),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.emailOutlined,
                      iconColor: AppColors.primaryBlue,
                      iconBackground: AppColors.primaryBlue.withOpacity(0.1),
                      title: AppStrings.email.tr(),
                      subtitle: settingsProvider.userEmail,
                      onTap: () {
                        // Navigate to edit email
                      },
                    ),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.phoneIcon,
                      iconColor: AppColors.attentionOrange,
                      iconBackground:
                          AppColors.attentionOrange.withOpacity(0.1),
                      title: AppStrings.phone.tr(),
                      subtitle: settingsProvider.userPhone,
                      onTap: () {
                        // Navigate to edit phone
                      },
                    ),

                    SizedBox(height: 24.h),

                    // SECURITY
                    _buildSectionHeader(AppStrings.security.tr()),
                    SizedBox(height: 12.h),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.lockIcon,
                      iconColor: AppColors.primaryGreen,
                      iconBackground: AppColors.primaryGreen.withOpacity(0.1),
                      title: AppStrings.password.tr(),
                      subtitle: AppStrings.passwordHidden.tr(),
                      onTap: () {
                        // Navigate to change password
                      },
                    ),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.shieldIcon,
                      iconColor: AppColors.primaryBlue,
                      iconBackground: AppColors.primaryBlue.withOpacity(0.1),
                      title: AppStrings.twoFactorAuth.tr(),
                      subtitle: settingsProvider.twoFactorEnabled
                          ? AppStrings.enabled.tr()
                          : AppStrings.disabled.tr(),
                      onTap: () {
                        // Navigate to two-factor settings
                      },
                    ),

                    SizedBox(height: 24.h),

                    // PREFERENCES
                    _buildSectionHeader(AppStrings.preferences.tr()),
                    SizedBox(height: 12.h),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.notificationsIcon,
                      iconColor: AppColors.primaryGreen,
                      iconBackground: AppColors.primaryGreen.withOpacity(0.1),
                      title: AppStrings.notifications.tr(),
                      onTap: () {
                        // Navigate to notification preferences
                      },
                    ),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.language,
                      iconColor: AppColors.primaryBlue,
                      iconBackground: AppColors.primaryBlue.withOpacity(0.1),
                      title: AppStrings.language.tr(),
                      subtitle: settingsProvider.selectedLanguage,
                      onTap: () {
                        // Navigate to language selection
                      },
                    ),

                    SizedBox(height: 24.h),

                    // DANGER ZONE
                    _buildSectionHeader(AppStrings.dangerZone.tr()),
                    SizedBox(height: 12.h),

                    _buildSettingItem(
                      context,
                      icon: AppIcons.deleteIcon,
                      iconColor: AppColors.error,
                      iconBackground: AppColors.error.withOpacity(0.1),
                      title: AppStrings.deleteAccount.tr(),
                      titleColor: AppColors.error,
                      onTap: () {
                        // Show delete account confirmation
                      },
                    ),

                    SizedBox(height: 80.h), // Bottom padding for FAB
                  ],
                ),
              );
            },
          ),
        ),);
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.settingsSectionHeader,
    );
  }

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String title,
    String? subtitle,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 22.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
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
    );
  }
}
