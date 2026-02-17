import 'package:afiawellness/core/config/app_routes.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/authentication/viewmodel/biometric_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/components/biometric_dialog.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';

import 'widgets/drawer_header.dart';
import 'widgets/drawer_user_section.dart';
import 'widgets/drawer_menu_item.dart';
import 'widgets/drawer_biometric_switch_row.dart';
import 'widgets/drawer_logout_button.dart';
import 'widgets/drawer_version_tile.dart';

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

    final avatar =
        user?.userMetadata?["avatar_url"] ?? user?.userMetadata?["picture"];

    return Drawer(
      backgroundColor: AppColors.white.withOpacity(0.95),
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeaderBar(
              onClose: () => Navigator.pop(context),
            ),
            Divider(height: 1.h, color: AppColors.borderLight),
            SizedBox(height: 18.h),

            DrawerUserSection(
              displayName: displayName,
              email: email,
              avatarUrl: avatar?.toString(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.profile);
              },
            ),

            SizedBox(height: 26.h),

            // DrawerMenuItem(
            //   svgAsset: 'assets/images/pers.svg',
            //   label: AppStrings.profile.tr(),
            //   onTap: () {
            //     Navigator.pop(context);
            //     context.push(AppRoutes.profile);
            //   },
            // ),
            DrawerMenuItem(
              svgAsset: 'assets/images/plans.svg',
              label: AppStrings.plans.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.plans);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/relative.svg',
              label: AppStrings.relatives.tr(),
              onTap: () => Navigator.pop(context),
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/device.svg',
              label: AppStrings.Wearables.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.wearables);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/market.svg',
              label: AppStrings.AfiaStore.tr(),
              onTap: () => Navigator.pop(context),
            ),

            // Biometric switch row
            DrawerBiometricSwitchRow(
              onEnableRequested: () => _enableBiometricFromDrawer(context),
            ),

            SizedBox(height: 15.h),
            Divider(height: 1.h, color: AppColors.borderLight),
            SizedBox(height: 2.h),

            DrawerLogoutButton(
              onLogout: () async {
                Navigator.pop(context);

                final auth = context.read<AuthProvider>();
                await auth.signOut();

                if (!context.mounted) return;
                context.push(AppRoutes.signin);
              },
            ),

            SizedBox(height: 10.h),

            const DrawerVersionTile(),
          ],
        ),
      ),
    );
  }

  // ----------------------------
  // Enable biometrics from drawer (same logic, moved here)
  // ----------------------------
  Future<void> _enableBiometricFromDrawer(BuildContext context) async {
    final bioProvider = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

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

      BiometricDialog.show(
        context,
        state: BiometricState.success,
        onUsePassword: () => Navigator.of(context).pop(),
      );
      dialogOpen = true;

      await Future.delayed(const Duration(milliseconds: 600));
      if (!context.mounted) return;
      safePop();

      String? savedEmail = await bioProvider.getSavedEmail();
      String? savedPass = await bioProvider.getSavedPassword();
      var credsSaved = savedEmail != null && savedPass != null;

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
}