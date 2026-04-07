import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'package:easy_localization/easy_localization.dart';

import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/shared/components/biometric_dialog.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/biometric_provider.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer/viewmodel/menu_viewmodel.dart';
import 'package:afiawellness/features/profile/view/widgets/logout_confirm_dialog.dart';

class MenuController {
  final BuildContext context;
  final MenuViewModel viewModel;

  MenuController({required this.context, required this.viewModel});

  void handleNavigation(String route) {
    Navigator.pop(context);
    context.push(route);
  }

  void handleShareAfiaId(String? afiaId) {
    if (afiaId != null) {
      share_plus.Share.share(
        AppStrings.shareAfiaIdMessage.tr(namedArgs: {'id': afiaId}),
      );
    }
  }

  Future<void> handleCopyAfiaId(String? afiaId) async {
    if (afiaId != null) {
      await Clipboard.setData(ClipboardData(text: afiaId));
      if (context.mounted) {
        NotificationService.show(context, AppStrings.afiaIdCopied.tr());
      }
    }
  }

  Future<void> handleLogout() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => LogoutConfirmDialog(
        onLogout: () async {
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
  }

  Future<void> handleEnableBiometric() async {
    final bioProvider = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      NotificationService.show(
        context,
        AppStrings.pleaseSignInFirst.tr(),
        backgroundColor: AppColors.error,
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
      final canCheck = await localAuth.canCheckBiometrics;
      final supported = await localAuth.isDeviceSupported();

      if (!context.mounted) return;

      if (!canCheck || !supported) {
        safePop();
        NotificationService.show(
          context,
          AppStrings.biometricNotAvailable.tr(),
          backgroundColor: AppColors.error,
        );
        return;
      }

      final ok = await localAuth.authenticate(
        localizedReason: AppStrings.biometricAuthReason.tr(),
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
            handleEnableBiometric();
          },
          onUsePassword: () => Navigator.of(context).pop(),
        );
        return;
      }

      final token = await authProvider.getBiometricToken();
      if (!context.mounted) return;

      if (token == null) {
        NotificationService.show(
          context,
          AppStrings.biometricSessionUnavailable.tr(),
          backgroundColor: AppColors.error,
        );
        return;
      }

      final currentSession = SupabaseService.auth.currentSession;
      final authUserMetadataEmail = authProvider.user?.userMetadata?['email']
          ?.toString();
      final sessionMetadataEmail = currentSession?.user.userMetadata?['email']
          ?.toString();
      final userEmail =
          authProvider.user?.email ??
          currentSession?.user.email ??
          authUserMetadataEmail ??
          sessionMetadataEmail ??
          '';

      await bioProvider.saveCredentials(
        email: userEmail,
        accessToken: currentSession?.accessToken,
        refreshToken: currentSession?.refreshToken ?? token,
      );

      await bioProvider.setEnabled(true);

      // Ensure provider type is saved for biometric restore
      await authProvider.saveCurrentSessionTokens();

      if (context.mounted) {
        BiometricDialog.show(
          context,
          state: BiometricState.success,
          onUsePassword: () => Navigator.of(context).pop(),
        );
        dialogOpen = true;
      }

      await Future.delayed(const Duration(milliseconds: 1500));
      if (!context.mounted) return;
      safePop();

      NotificationService.show(
        context,
        AppStrings.biometricLoginEnabledSuccessfully.tr(),
        backgroundColor: AppColors.notificationSuccess,
      );
    } catch (e) {
      safePop();
      if (context.mounted) {
        NotificationService.show(
          context,
          '${AppStrings.errorOccurred.tr()}: ${e.toString()}',
          backgroundColor: AppColors.error,
        );
      }
    } finally {
      if (context.mounted) bioProvider.setLoading(false);
    }
  }
}
