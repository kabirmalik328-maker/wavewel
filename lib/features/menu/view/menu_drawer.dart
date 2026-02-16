import 'package:afiawellness/core/config/app_routes.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/authentication/viewmodel/biometric_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/components/biometric_dialog.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_images.dart';

class MenuDrawer extends StatelessWidget {
  const MenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    final user = authProvider.user;
    final displayName =
        user?.userMetadata?["full_name"]?.toString() ??
        user?.userMetadata?["name"]?.toString() ??
        "User";

    final email = user?.email ?? "user@email.com";

    return Drawer(
      backgroundColor: AppColors.white.withOpacity(0.95),
      child: SafeArea(
        child: Column(
          children: [
            // ----------------------------
            // HEADER
            // ----------------------------
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  SvgPicture.asset(
                    AppImages.logo,
                    height: 32.h,
                    width: 32.w,

                    color: AppColors.primaryGreen,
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
            SizedBox(height: 18.h),

            // ----------------------------
            // USER PROFILE SECTION
            // ----------------------------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Container(
                    width: 48.w,
                    height: 48.w,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Builder(
                        builder: (_) {
                          final avatar =
                              user?.userMetadata?["avatar_url"] ??
                              user?.userMetadata?["picture"];

                          if (avatar != null &&
                              avatar.toString().trim().isNotEmpty) {
                            return ClipOval(
                              child: Image.network(
                                avatar.toString(),
                                width: 48.w,
                                height: 48.w,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  AppIcons.person,
                                  color: AppColors.primaryGreen,
                                  size: 24.sp,
                                ),
                              ),
                            );
                          }

                          return Icon(
                            AppIcons.person,
                            color: AppColors.primaryGreen,
                            size: 24.sp,
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: AppTextStyles.drawerUserName,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          email,
                          style: AppTextStyles.drawerUserEmail,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 26.h),

            // ----------------------------
            // MENU ITEMS
            // ----------------------------
            _buildMenuItem(
              context,
              svgAsset: 'assets/images/pers.svg',
              label: AppStrings.profile.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.profile);
              },
            ),

            _buildMenuItem(
              context,
              svgAsset: 'assets/images/plans.svg',
              label: AppStrings.plans.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.plans);
              },
            ),

            _buildMenuItem(
              context,
              svgAsset: 'assets/images/relative.svg',
              label: AppStrings.relatives.tr(),
              onTap: () => Navigator.pop(context),
            ),

            _buildMenuItem(
              context,
              svgAsset: 'assets/images/device.svg',
              label: AppStrings.devices.tr(),
              onTap: () => Navigator.pop(context),
            ),

            _buildMenuItem(
              context,
              svgAsset: 'assets/images/market.svg',
              label: AppStrings.marketplace.tr(),
              onTap: () => Navigator.pop(context),
            ),

            // ----------------------------
            // BIOMETRIC SWITCH
            // ----------------------------
            Consumer<BiometricProvider>(
              builder: (context, bioProvider, _) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 6.h,
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        AppImages.bio,
                        width: 24.w,
                        height: 24.h,
                        colorFilter: const ColorFilter.mode(
                          AppColors.textPrimary,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'biometric_login'.tr(),
                          style: AppTextStyles.menuItem,
                        ),
                      ),
                      Switch(
                        value: bioProvider.enabled,
                        activeColor: AppColors.primaryGreen,
                        activeTrackColor: AppColors.primaryGreen.withOpacity(
                          0.35,
                        ),
                        onChanged: bioProvider.isLoading
                            ? null
                            : (value) async {
                                if (value) {
                                  await _enableBiometricFromDrawer(context);
                                } else {
                                  await bioProvider.setEnabled(false);
                                }
                              },
                      ),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: 15.h),

            Divider(height: 1.h, color: AppColors.borderLight),
            SizedBox(height: 2.h),

            // ----------------------------
            // LOGOUT
            // ----------------------------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 16.h),
              child: TextButton(
                onPressed: () async {
                  Navigator.pop(context);

                  final auth = context.read<AuthProvider>();
                  await auth.signOut();

                  if (!context.mounted) return;
                  context.push(AppRoutes.signin);
                },
                child: Row(
                  children: [
                    Container(
                      height: 35.98.h,
                      width: 35.98.w,

                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Icon(
                          AppIcons.logout,
                          color: AppColors.error,
                          size: 24.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      AppStrings.logout.tr(),
                      style: AppTextStyles.menuItem.copyWith(
                        color: AppColors.error,
                        fontSize: 16.sp,
                        fontFamily: AppTextStyles.menuItem.fontFamily,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 10.h),

            Container(
              height: 64.59.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Text(
                  AppStrings.afiaHealthVersion.tr(),
                  style: AppTextStyles.menuVersion,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------
  // Enable biometrics from drawer (FIXED)
  // ----------------------------
  Future<void> _enableBiometricFromDrawer(BuildContext context) async {
    final bioProvider = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

    // Must be logged in
    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in first.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    bioProvider.setLoading(true);

    bool dialogOpen = false;
    void safePop() {
      if (dialogOpen && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
        dialogOpen = false;
      }
    }

    try {
      // scanning dialog
      BiometricDialog.show(
        context,
        state: BiometricState.scanning,
        onCancel: () => Navigator.of(context).pop(),
        onUsePassword: () => Navigator.of(context).pop(),
      );
      dialogOpen = true;

      final localAuth = LocalAuthentication();
      final canCheck = await localAuth.canCheckBiometrics;
      final supported = await localAuth.isDeviceSupported();

      if (!context.mounted) return;

      if (!canCheck || !supported) {
        safePop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.biometricNotAvailable.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final ok = await localAuth.authenticate(
        localizedReason: 'biometric_login'.tr(),
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (!context.mounted) return;

      safePop();

      if (!ok) {
        BiometricDialog.show(
          context,
          state: BiometricState.failed,
          onTryAgain: () {
            Navigator.of(context).pop();
            _enableBiometricFromDrawer(context);
          },
          onUsePassword: () => Navigator.of(context).pop(),
        );
        return;
      }

      // success dialog
      BiometricDialog.show(
        context,
        state: BiometricState.success,
        onUsePassword: () => Navigator.of(context).pop(),
      );
      dialogOpen = true;

      await Future.delayed(const Duration(milliseconds: 600));
      if (!context.mounted) return;
      safePop();

      // Ensure credentials exist
      String? savedEmail = await bioProvider.getSavedEmail();
      String? savedPass = await bioProvider.getSavedPassword();
      var credsSaved = savedEmail != null && savedPass != null;

      // If not saved, try pending creds
      if (!credsSaved) {
        await bioProvider.saveIfAvailable(
          email: authProvider.pendingEmail ?? authProvider.user?.email,
          password: authProvider.pendingPassword,
        );

        savedEmail = await bioProvider.getSavedEmail();
        savedPass = await bioProvider.getSavedPassword();
        credsSaved = savedEmail != null && savedPass != null;
      }

      if (!credsSaved) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.biometricNoSavedCredentials.tr()),
            backgroundColor: AppColors.error,
          ),
        );

        if (kDebugMode) {
          debugPrint('BIOMETRIC (drawer): No credentials available to store');
        }
        return;
      }

      // Enable biometric
      await bioProvider.setEnabled(true);

      if (kDebugMode) {
        await bioProvider.debugPrintStored();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.biometricAuth.tr()),
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    } finally {
      if (context.mounted) bioProvider.setLoading(false);
    }
  }

  // ----------------------------
  // Drawer menu item widget
  // ----------------------------
  Widget _buildMenuItem(
    BuildContext context, {
    IconData? icon,
    String? svgAsset,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: Color(0xffF1F5F9),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Center(
                child: svgAsset != null
                    ? SvgPicture.asset(
                        svgAsset,
                        width: 20.w,
                        height: 20.h,
                        colorFilter: const ColorFilter.mode(
                          Color(0xff2D2D2D),
                          BlendMode.srcIn,
                        ),
                      )
                    : Icon(
                        icon ?? AppIcons.menu,
                        color: Color(0xff2D2D2D),
                        size: 20.sp,
                      ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.menuItem,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 22.sp,
            ),
          ],
        ),
      ),
    );
  }
}
