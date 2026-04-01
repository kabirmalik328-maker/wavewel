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
}
