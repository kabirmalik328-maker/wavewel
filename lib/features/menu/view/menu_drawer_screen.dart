import 'package:afiawellness/core/config/app_routes.dart';
import 'package:afiawellness/core/services/notification_service.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/authentication/viewmodel/biometric_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart' as share_plus;

import '../../../core/components/biometric_dialog.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';

import 'widgets/drawer_header.dart';
import 'widgets/drawer_user_section.dart';
import 'widgets/drawer_menu_item.dart';
import 'widgets/drawer_biometric_switch_row.dart';
import 'widgets/drawer_logout_button.dart';
import 'widgets/drawer_version_tile.dart';
import '../../profile/view/widgets/logout_confirm_dialog.dart';

class MenuDrawer extends StatelessWidget {
  const MenuDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user         = authProvider.user;

    final displayName =
      user?.userMetadata?['full_name']?.toString() ??
      user?.userMetadata?['name']?.toString() ??
      'User';
    final email  = user?.email ?? 'user@email.com';
    final avatar = user?.userMetadata?['avatar_url'] ?? user?.userMetadata?['picture'];

    return Drawer(
      backgroundColor: AppColors.white.withOpacity(0.95),
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeaderBar(onClose: () => Navigator.pop(context)),
            Divider(height: 1.h, color: AppColors.borderLight),
            SizedBox(height: 18.h),

            FutureBuilder<Map<String, dynamic>?>(
              future: () async {
                try {
                  final res = await SupabaseService.getProfile();
                  if (res != null) return res;
                } catch (_) {}

                try {
                  final res = await SupabaseService.ensureAfiaId();
                  if (res != null) return res;
                } catch (_) {}

                try {
                  final uid = SupabaseService.currentUser?.id;
                  if (uid != null) {
                    final prefs = await SharedPreferences.getInstance();
                    final local = prefs.getString('local_afia_$uid');
                    if (local != null && local.isNotEmpty) return {'local_afia_id': local};
                  }
                } catch (_) {}
                return null;
              }(),
              builder: (ctx, snap) {
                final profile = snap.data;
                final afiaId = profile?['afia_id']?.toString();
                final localAfia = profile?['local_afia_id']?.toString();
                final sahhaId = profile?['sahha_profile_id']?.toString();

                if (kDebugMode) debugPrint('Drawer profile snap: state=${snap.connectionState} afia=$afiaId sahha=$sahhaId error=${snap.error}');

                return DrawerUserSection(
                  displayName: displayName,
                  email: email,
                  avatarUrl: avatar?.toString(),
                  afiaId: afiaId,
                  sahhaId: sahhaId,
                  afiaLabel: afiaId == null
                      ? (localAfia ?? (snap.connectionState == ConnectionState.waiting ? 'Generating Afia ID…' : null))
                      : null,
                  onShare: (afiaId ?? localAfia) == null
                      ? null
                      : () {
                          share_plus.Share.share('My Afia ID:${afiaId ?? localAfia}');
                        },
                  onCopy: (afiaId ?? localAfia) == null
                      ? null
                      : () async {
                          await Clipboard.setData(ClipboardData(text: (afiaId ?? localAfia)!));
                          if (ctx.mounted) {
                            NotificationService.show(
                              ctx,
                              AppStrings.afiaIdCopied.tr(),
                            );
                          }
                        },
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.profile);
                  },
                );
              },
            ),
            SizedBox(height: 26.h),

            DrawerMenuItem(
              svgAsset: 'assets/images/plans.svg',
              label:    AppStrings.plans.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.plans);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/relative.svg',
              label:    AppStrings.relatives.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.relatives);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/device.svg',
              label:    AppStrings.Wearables.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.wearables);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/device.svg',
              label:    AppStrings.sensors.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.sensors);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/device.svg',
              label:    AppStrings.samples.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.samples);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/device.svg',
              label:    AppStrings.stats.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.stats);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/device.svg',
              label:    AppStrings.biomarkers.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.biomarkers);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/device.svg',
              label:    AppStrings.scores.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.scores);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/pers.svg',
              label:    AppStrings.demographics.tr(),
              onTap: () {
                Navigator.pop(context);
                context.push(AppRoutes.demographics);
              },
            ),
            DrawerMenuItem(
              svgAsset: 'assets/images/market.svg',
              label:    AppStrings.AfiaStore.tr(),
              onTap:    () => Navigator.pop(context),
            ),

            DrawerBiometricSwitchRow(
              onEnableRequested: () => _enableBiometricFromDrawer(context),
            ),

            SizedBox(height: 15.h),
            Divider(height: 1.h, color: AppColors.borderLight),
            SizedBox(height: 2.h),

            DrawerLogoutButton(
              onLogout: () async {
                await showDialog(
                  context: context,
                  barrierDismissible: true,
                  builder: (ctx) => LogoutConfirmDialog(
                    onLogout: () async {
                      Navigator.of(ctx).pop();
                      final auth = context.read<AuthProvider>();
                      await auth.signOut();
                      if (!context.mounted) return;
                      context.go(AppRoutes.signin);
                    },
                    onCancel: () {
                      Navigator.of(ctx).pop();
                    },
                  ),
                );
                return;
              },
            ),

            SizedBox(height: 10.h),
            const DrawerVersionTile(),
          ],
        ),
      ),
    );
  }

Future<void> _enableBiometricFromDrawer(BuildContext context) async {
    final bioProvider  = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      _showSnack(context, AppStrings.pleaseSignInFirst.tr(), AppColors.error);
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
      
      if (context.mounted) {
        BiometricDialog.show(
          context,
          state: BiometricState.scanning,
          onCancel: () {
            dialogOpen = false;
            Navigator.of(context).pop();
          },
          onUsePassword: () {
            dialogOpen = false;
            Navigator.of(context).pop();
          },
        );
        dialogOpen = true;
      }

final localAuth = LocalAuthentication();
      final canCheck  = await localAuth.canCheckBiometrics;
      final supported = await localAuth.isDeviceSupported();

      if (!context.mounted) return;

      if (!canCheck || !supported) {
        safePop();
        _showSnack(context, AppStrings.biometricNotAvailable.tr(), AppColors.error);
        return;
      }

      final ok = await localAuth.authenticate(
        localizedReason: AppStrings.biometricAuthReason.tr(),
        options: const AuthenticationOptions(
          stickyAuth:    true,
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

if (kDebugMode) debugPrint('Biometric auth OK – getting token from session…');

      final token = await authProvider.getBiometricToken();

      if (!context.mounted) return;

      if (token == null) {
        _showSnack(
          context,
          'Could not get session token. Please sign out and sign in again.',
          AppColors.error,
        );
        return;
      }

      if (kDebugMode) debugPrint('✅ Got token, length: ${token.length}');

final currentSession = SupabaseService.auth.currentSession;
      final userEmail =
          authProvider.user?.email ?? currentSession?.user.email ?? '';

      await bioProvider.saveCredentials(
        email:        userEmail,
        accessToken:  currentSession?.accessToken,
        refreshToken: currentSession?.refreshToken ?? token,
      );

await bioProvider.setEnabled(true);

      if (kDebugMode) {
        await bioProvider.debugPrintStored();
        final valid = await bioProvider.validateStoredCredentials();
        debugPrint('Stored credentials valid: $valid');
      }

      if (!context.mounted) return;

BiometricDialog.show(
        context,
        state: BiometricState.success,
        onUsePassword: () => Navigator.of(context).pop(),
      );
      dialogOpen = true;

      await Future.delayed(const Duration(milliseconds: 1500));
      if (!context.mounted) return;
      safePop();

      _showSnack(context, 'Biometric login enabled successfully ✅', AppColors.success);
    } catch (e) {
      if (kDebugMode) debugPrint('Error enabling biometric: $e');
      safePop();
      if (context.mounted) {
        _showSnack(context, '${AppStrings.errorOccurred.tr()}: ${e.toString()}', AppColors.error);
      }
    } finally {
      if (context.mounted) bioProvider.setLoading(false);
    }
  }

  void _showSnack(BuildContext context, String message, Color color) {
    if (!context.mounted) return;
    NotificationService.show(context, message, backgroundColor: color);
  }
}
