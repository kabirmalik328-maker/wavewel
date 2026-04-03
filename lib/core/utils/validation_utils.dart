import 'package:easy_localization/easy_localization.dart';

import 'app_strings.dart';

class ValidationUtils {
  ValidationUtils._();

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterEmail.tr();
    }

    const pattern = r"^[\w\.+\-]+@[A-Za-z0-9\.-]+\.[A-Za-z]{2,}";
    final regExp = RegExp(pattern);

    if (!regExp.hasMatch(value.trim())) {
      return AppStrings.pleaseEnterValidEmail.tr();
    }

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterPassword.tr();
    }

    final pwd = value.trim();
    if (pwd.length < 8 ||
        !RegExp(r'[A-Za-z]').hasMatch(pwd) ||
        !RegExp(r'[0-9]').hasMatch(pwd)) {
      return AppStrings.pleaseEnterValidPassword.tr();
    }

    return null;
  }

  static String? validateNewPassword({
    required String? currentPassword,
    required String? newPassword,
  }) {
    final passwordError = validatePassword(newPassword);
    if (passwordError != null) {
      return passwordError;
    }

    final current = currentPassword?.trim() ?? '';
    final updated = newPassword?.trim() ?? '';
    if (current.isNotEmpty && current == updated) {
      return AppStrings.newPasswordMustDiffer.tr();
    }

    return null;
  }

  static bool isValidAfiaId(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    final normalized = value.trim().toUpperCase();

    // Remove non-alphanumeric characters (e.g., dashes)
    final cleaned = normalized.replaceAll(RegExp(r'[^A-Z0-9]'), '');

    // Some Afia IDs are generated as pure digits; others may include an "AFIA" prefix.
    final withoutPrefix = cleaned.startsWith('AFIA')
        ? cleaned.substring(4)
        : cleaned;

    // Afia IDs can contain letters (e.g. hex-style) or digits, and should be a plausible length.
    // Allow 5–10 alphanumeric characters after stripping prefix and non-alphanumerics.
    return RegExp(r'^[A-Z0-9]{5,10}$').hasMatch(withoutPrefix);
  }

  static String? validateAfiaId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterAfiaId.tr();
    }

    if (value.trim().length < 3) {
      return AppStrings.afiaIdMinThreeCharacters.tr();
    }

    if (!isValidAfiaId(value)) {
      return AppStrings.invalidAfiaId.tr();
    }

    return null;
  }

  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterFullName.tr();
    }

    final trimmed = value.trim();
    if (trimmed.length < 3) {
      return AppStrings.enterYourFullName.tr();
    }

    // Allow unicode letters and a few common separators in names.
    // Examples: "Mary Jane", "O'Connor", "Anne-Marie", "محمد علي".
    final fullNamePattern = RegExp(
      r"^[\p{L}][\p{L} .'-]*[\p{L}]$",
      unicode: true,
    );
    if (!fullNamePattern.hasMatch(trimmed)) {
      return AppStrings.pleaseEnterValidFullName.tr();
    }

    return null;
  }

  static String? validatePhoneNumber(String? value, {bool required = false}) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return required ? AppStrings.pleaseEnterYourPhoneNumber.tr() : null;
    }

    final normalized = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    final digits = normalized.replaceAll(RegExp(r'[^0-9]'), '');

    // E.164 numbers typically fall between 7 and 15 digits.
    if (digits.length < 7 || digits.length > 15) {
      return AppStrings.enterValidPhoneNumber.tr();
    }

    if (normalized.startsWith('+') && normalized.substring(1).contains('+')) {
      return AppStrings.enterValidPhoneNumber.tr();
    }

    return null;
  }

  static String? validateAge(
    String? value, {
    bool required = false,
    int min = 1,
    int max = 125,
  }) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return required ? AppStrings.pleaseEnterValidAge.tr() : null;
    }

    final age = int.tryParse(raw);
    if (age == null) {
      return AppStrings.pleaseEnterValidAge.tr();
    }

    if (age < min || age > max) {
      return AppStrings.ageMustBeBetween.tr(
        namedArgs: {'min': '$min', 'max': '$max'},
      );
    }

    return null;
  }

  static String? validateWeight(
    String? value, {
    bool required = false,
    double min = 20,
    double max = 300,
  }) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return required ? AppStrings.pleaseEnterValidWeight.tr() : null;
    }

    final weight = double.tryParse(raw);
    if (weight == null) {
      return AppStrings.pleaseEnterValidWeight.tr();
    }

    if (weight < min || weight > max) {
      final minText = min % 1 == 0 ? min.toStringAsFixed(0) : min.toString();
      final maxText = max % 1 == 0 ? max.toStringAsFixed(0) : max.toString();
      return AppStrings.weightMustBeBetween.tr(
        namedArgs: {'min': minText, 'max': maxText},
      );
    }

    return null;
  }
}
