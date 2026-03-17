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

  static bool isValidAfiaId(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    final normalized = value.trim().toUpperCase();

    // Remove non-alphanumeric characters (e.g., dashes)
    final cleaned = normalized.replaceAll(RegExp(r'[^A-Z0-9]'), '');

    // Some Afia IDs are generated as pure digits; others may include an "AFIA" prefix.
    final withoutPrefix = cleaned.startsWith('AFIA') ? cleaned.substring(4) : cleaned;

    // Afia IDs are expected to be numeric and of a plausible length (6-10 digits).
    return RegExp(r'^\d{6,10}$').hasMatch(withoutPrefix);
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
}
