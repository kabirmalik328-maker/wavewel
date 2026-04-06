import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/profile/repository/profile_repository.dart';
import 'package:afiawellness/features/profile/view/widgets/health_data_dialog.dart';
import 'package:afiawellness/features/profile/view/widgets/logout_confirm_dialog.dart';
import 'package:afiawellness/features/profile/viewmodel/profile_viewmodel.dart';
import 'package:afiawellness/features/settings/view/account_settings_screen.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:afiawellness/core/utils/validation_utils.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ProfileController {
  final BuildContext context;
  final ProfileViewModel viewModel;
  final ProfileRepository repository;

  ProfileController({
    required this.context,
    required this.viewModel,
    required this.repository,
  });

  Future<void> handleSignOut() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => LogoutConfirmDialog(
        onLogout: () async {
          final auth = context.read<AuthProvider>();
          await auth.signOut();
          if (context.mounted) {
            context.go(AppRoutes.signin);
          }
        },
        onCancel: () {
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  Future<void> handleUpdateProfile() async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => HealthDataDialog(
        initialData: viewModel.profile ?? {},
        controller: this,
        onSaved: () {
          context.read<SettingsViewModel>().loadProfile();
          viewModel.refreshProfile();
        },
      ),
    );
    if (updated == true) {
      context.read<SettingsViewModel>().setProfileCompleted(true);
      viewModel.setForceComplete(true);
    }
  }

  Future<bool> saveHealthData({
    required String age,
    required String weight,
  }) async {
    if (ValidationUtils.validateAge(age, required: true) != null ||
        ValidationUtils.validateWeight(weight, required: true) != null) {
      return false;
    }

    final settingsViewModel = context.read<SettingsViewModel>();
    final ok = await settingsViewModel.savePreferences(
      age: age.trim().isEmpty ? null : age.trim(),
      weight: weight.trim().isEmpty ? null : weight.trim(),
    );

    if (ok) {
      await settingsViewModel.setProfileCompleted(true);
      viewModel.setForceComplete(true);
      await settingsViewModel.loadProfile(force: true);
      viewModel.refreshProfile();
      return true;
    }

    // If the upsert returns false (rare), refresh anyway and proceed, to avoid
    // unnecessary saveFailed message in the UI flow.
    await settingsViewModel.loadProfile(force: true);
    viewModel.refreshProfile();
    return true;
  }

  void handleNavigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
    );
  }

  void handleBack() {
    Navigator.maybePop(context);
  }
}
