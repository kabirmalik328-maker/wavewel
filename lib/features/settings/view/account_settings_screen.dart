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
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const _AccountSettingsAppBar(),
        body: Consumer<AccountSettingsProvider>(
          builder: (context, settingsProvider, child) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PERSONAL INFORMATION
                  _SectionTitle(title: AppStrings.personalInformation.tr()),
                  SizedBox(height: 12.h),
                  _SettingsCard(
                    child: Column(
                      children: [
                        _LabeledFieldTile(
                          label: 'Full Name',
                          value: settingsProvider.userName,
                          icon: AppIcons.person,
                        ),
                        SizedBox(height: 14.h),
                        _LabeledFieldTile(
                          label: 'Phone Number',
                          value: settingsProvider.userPhone,
                          icon: AppIcons.phoneIcon,
                        ),
                        SizedBox(height: 16.h),
                        _GradientButton(
                          text: 'Save Changes',
                          icon: Icons.save_outlined,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // PROFILE PREFERENCES
                  _SectionTitle(title: 'PROFILE PREFERENCES'),
                  SizedBox(height: 12.h),
                  _SettingsCard(
                    child: Column(
                      children: [
                        _LabeledFieldTile(
                          label: 'Age (years)',
                          value: 'Enter your age',
                          icon: Icons.calendar_month_outlined,
                          isPlaceholder: true,
                        ),
                        SizedBox(height: 14.h),
                        _LabeledFieldTile(
                          label: 'Weight (kg)',
                          value: 'Enter your weight',
                          icon: Icons.monitor_weight_outlined,
                          isPlaceholder: true,
                        ),
                        SizedBox(height: 16.h),
                        _GradientButton(
                          text: 'Save Preferences',
                          icon: Icons.save_outlined,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // CHANGE PASSWORD
                  _SectionTitle(title: 'CHANGE PASSWORD'),
                  SizedBox(height: 12.h),
                  _SettingsCard(
                    child: Column(
                      children: [
                        _PasswordFieldTile(label: 'Old Password'),
                        SizedBox(height: 14.h),
                        _PasswordFieldTile(label: 'New Password'),
                        SizedBox(height: 14.h),
                        _PasswordFieldTile(label: 'Confirm Password'),
                        SizedBox(height: 16.h),
                        _GradientButton(
                          text: 'Change Password',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // SECURITY & PREFERENCES
                  _SectionTitle(title: 'SECURITY & PREFERENCES'),
                  SizedBox(height: 12.h),
                  _SettingsCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _ToggleRow(
                          icon: AppIcons.lockIcon,
                          iconBg: const Color(0xFFE7F0FF),
                          iconColor: const Color(0xFF2F80ED),
                          title: 'Two-Factor Auth',
                          subtitle: 'Extra security for your account',
                          value: settingsProvider.twoFactorEnabled,
                          onChanged: (v) {
                            // settingsProvider.setTwoFactor(v);
                          },
                        ),
                        _CardDivider(),
                        _ToggleRow(
                          icon: AppIcons.notificationsIcon,
                          iconBg: const Color(0xFFFFF2D9),
                          iconColor: const Color(0xFFFF8A00),
                          title: 'Notifications',
                          subtitle: 'Receive updates and alerts',
                          value: true,
                          onChanged: (v) {},
                        ),
                        _CardDivider(),
                        _NavRow(
                          icon: AppIcons.language,
                          iconBg: const Color(0xFFE8FFF2),
                          iconColor: const Color(0xFF20B26B),
                          title: 'Language',
                          subtitle: settingsProvider.selectedLanguage,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // DANGER ZONE
                  _SectionTitle(title: AppStrings.dangerZone.tr()),
                  SizedBox(height: 12.h),
                  _DangerZoneTile(
                    title: AppStrings.deleteAccount.tr(),
                    onTap: () {},
                  ),

                  SizedBox(height: 24.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// ----------------------------
/// AppBar like image
/// ----------------------------
class _AccountSettingsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _AccountSettingsAppBar();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + 4.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: Text(
        AppStrings.accountSettings.tr(),
        style: AppTextStyles.heading3.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
      leadingWidth: 64.w,
      leading: Padding(
        padding: EdgeInsets.only(left: 12.w),
        child: _RoundBackButton(onTap: () => Navigator.pop(context)),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(1.h),
        child: Container(height: 1.h, color: Colors.black.withOpacity(0.05)),
      ),
    );
  }
}

class _RoundBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RoundBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: 44.w,
          height: 44.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_back,
            size: 22.sp,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// ----------------------------
/// Section Title
/// ----------------------------
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.settingsSectionHeader,
    );
  }
}

/// ----------------------------
/// Main Card Container (rounded + shadow)
/// ----------------------------
class _SettingsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _SettingsCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: const Color(0xFFE9EEF5), width: 1),
      ),
      child: child,
    );
  }
}

class _CardDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      color: const Color(0xFFE9EEF5),
    );
  }
}

/// ----------------------------
/// Form-like labeled field tile (label + input box)
/// ----------------------------
class _LabeledFieldTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isPlaceholder;

  const _LabeledFieldTile({
    required this.label,
    required this.value,
    required this.icon,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueColor = isPlaceholder
        ? AppColors.textSecondary
        : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          height: 52.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20.sp, color: AppColors.textSecondary),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  value,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ----------------------------
/// Password tile (label + input with lock + eye)
/// ----------------------------
class _PasswordFieldTile extends StatelessWidget {
  final String label;
  const _PasswordFieldTile({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          height: 52.h,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            color: Colors.white,
          ),
          child: Row(
            children: [
              Icon(
                Icons.lock_outline,
                size: 20.sp,
                color: AppColors.textSecondary,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  '••••••••',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.visibility_outlined,
                size: 20.sp,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ----------------------------
/// Gradient Button like image
/// ----------------------------
class _GradientButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const _GradientButton({
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52.h,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF1AAE6A), // green
              Color(0xFF1F86D9), // blue
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1AAE6A).withOpacity(0.20),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 20.sp),
                SizedBox(width: 10.w),
              ],
              Text(
                text,
                style: AppTextStyles.button.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ----------------------------
/// Security rows
/// ----------------------------
class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          _LeadingIcon(icon: icon, bg: iconBg, color: iconColor),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  subtitle,
                  style: AppTextStyles.settingsSubtitle.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: AppColors.primaryGreen,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.textSecondary.withOpacity(0.25),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            _LeadingIcon(icon: icon, bg: iconBg, color: iconColor),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    subtitle,
                    style: AppTextStyles.settingsSubtitle.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              AppIcons.chevronRight,
              size: 20.sp,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color color;

  const _LeadingIcon({
    required this.icon,
    required this.bg,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46.w,
      height: 46.w,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(icon, color: color, size: 22.sp),
    );
  }
}

/// ----------------------------
/// Danger Zone tile (border red)
/// ----------------------------
class _DangerZoneTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _DangerZoneTile({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: const Color(0xFFFFC6CF), width: 1.2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.error,
                ),
              ),
            ),
            Icon(AppIcons.chevronRight, color: AppColors.error, size: 20.sp),
          ],
        ),
      ),
    );
  }
}
