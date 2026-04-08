import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/features/settings/viewmodel/settings_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/validation_utils.dart';
import 'package:afiawellness/features/profile/view/widgets/delete_confirm_dialog.dart';

class SettingsController {
  final BuildContext context;
  final SettingsViewModel viewModel;

  SettingsController({required this.context, required this.viewModel});

  Future<void> handleSavePersonalInfo({
    required GlobalKey<FormState> formKey,
    required String name,
    required String phone,
  }) async {
    if (!formKey.currentState!.validate()) return;

    final normalizedName = name.trim();
    final normalizedPhone = phone.trim();

    final nameError = ValidationUtils.validateFullName(normalizedName);
    if (nameError != null) {
      NotificationService.showWarning(context, nameError);
      return;
    }

    final phoneError = ValidationUtils.validatePhoneNumber(
      normalizedPhone,
      required: true,
    );
    if (phoneError != null) {
      NotificationService.showWarning(context, phoneError);
      return;
    }

    final persistedName = viewModel.userName.trim();
    final persistedPhone = viewModel.userPhone.trim();
    if (normalizedName == persistedName && normalizedPhone == persistedPhone) {
      return;
    }

    final ok = await viewModel.savePersonalInfo(
      name: normalizedName,
      phone: normalizedPhone,
    );
    if (ok) {
      NotificationService.show(
        context,
        AppStrings.profileUpdated.tr(),
        backgroundColor: AppColors.primaryGreen,
      );
    } else {
      NotificationService.showError(context, AppStrings.saveFailed.tr());
    }
  }

  Future<void> handleSavePreferences({
    required GlobalKey<FormState> formKey,
    required String age,
    required String weight,
  }) async {
    if (!formKey.currentState!.validate()) return;

    final normalizedAge = age.trim();
    final normalizedWeight = weight.trim();

    final ageError = ValidationUtils.validateAge(
      normalizedAge,
      required: true,
    );
    if (ageError != null) {
      NotificationService.showWarning(context, ageError);
      return;
    }

    final weightError = ValidationUtils.validateWeight(
      normalizedWeight,
      required: true,
    );
    if (weightError != null) {
      NotificationService.showWarning(context, weightError);
      return;
    }

    if (normalizedAge == (viewModel.age ?? '').trim() &&
        normalizedWeight == (viewModel.weight ?? '').trim()) {
      return;
    }

    final ok = await viewModel.savePreferences(
      age: normalizedAge,
      weight: normalizedWeight,
    );
    if (ok) {
      NotificationService.show(
        context,
        AppStrings.profileUpdated.tr(),
        backgroundColor: AppColors.primaryGreen,
      );
    } else {
      NotificationService.showError(context, AppStrings.saveFailed.tr());
    }
  }

  Future<void> handleChangePassword({
    required GlobalKey<FormState> formKey,
    required String oldPassword,
    required String newPassword,
    required VoidCallback onSuccess,
  }) async {
    if (!formKey.currentState!.validate()) return;

    final currentPassword = oldPassword.trim();
    final updatedPassword = newPassword.trim();

    if (currentPassword.isEmpty || updatedPassword.isEmpty) {
      NotificationService.showWarning(
        context,
        AppStrings.enterCurrentAndNewPassword.tr(),
      );
      return;
    }

    final passwordError = ValidationUtils.validateNewPassword(
      currentPassword: currentPassword,
      newPassword: updatedPassword,
    );
    if (passwordError != null) {
      NotificationService.showWarning(context, passwordError);
      return;
    }

    final ok = await viewModel.updatePassword(currentPassword, updatedPassword);
    if (ok) {
      NotificationService.show(
        context,
        AppStrings.passwordUpdated.tr(),
        backgroundColor: AppColors.primaryGreen,
      );
      onSuccess();
    } else {
      NotificationService.showError(
        context,
        AppStrings.passwordUpdateFailed.tr(),
      );
    }
  }

  Future<void> handleDeleteAccount() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => DeleteConfirmDialog(
        title: AppStrings.deleteAccount.tr(),
        message: AppStrings.deleteAccountConfirm.tr(),
        onDelete: () async {
          await Future.delayed(const Duration(milliseconds: 500));
        },
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );

    if (shouldDelete == true) {
      final ok = await viewModel.deleteAccount();
      if (!ok) {
        if (context.mounted) {
          NotificationService.showError(
            context,
            AppStrings.deleteAccountFailed.tr(),
          );
        }
      }
    }
  }

  void handleLanguageSelection() {
    // Navigation to language selection screen if needed
  }
}
