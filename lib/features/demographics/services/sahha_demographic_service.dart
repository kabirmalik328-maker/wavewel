import 'dart:convert';

import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/features/demographics/model/demographic_model.dart';

class SahhaDemographicService {
  /// Validates demographic according to rules from spec.
  static String? validateDemographic(Demographic d) {
    if (d.age != null && !Demographic.isValidAge(d.age)) {
      return 'Age must be between 1 and 99';
    }

    if (d.birthDate != null && !Demographic.isValidBirthDate(d.birthDate)) {
      return 'Birth date must be in YYYY-MM-DD format';
    }

    if (d.gender != null) {
      final g = d.gender!.toLowerCase();
      final allowed = ['male', 'female', 'gender diverse'];
      if (!allowed.contains(g)) return 'Gender must be male, female or gender diverse';
    }

    if (d.country != null) {
      if (!RegExp(r'^[A-Za-z]{2}\$').hasMatch(d.country!)) {
        return 'Country must be a 2-letter ISO code';
      }
    }

    if (d.birthCountry != null) {
      if (!RegExp(r'^[A-Za-z]{2}\$').hasMatch(d.birthCountry!)) {
        return 'Birth country must be a 2-letter ISO code';
      }
    }

    return null;
  }

  /// Posts demographic to Sahha SDK. Returns true on success.
  static Future<bool> postDemographic(Demographic demographic) async {
    final err = validateDemographic(demographic);
    if (err != null) throw ArgumentError(err);

    final payload = demographic.toJson();

    // Ensure string keys/values per SDK expectations
    try {
      final res = await SahhaFlutter.postDemographic(payload);
      // SDK may return bool/ string/ map; treat non-exception as success
      if (res is bool) return res;
      if (res is String) return res.toString().toLowerCase() == 'true';
      return true;
    } catch (e) {
      rethrow;
    }
  }

  /// Retrieves demographic from Sahha SDK, returns null if none.
  static Future<Demographic?> getDemographic() async {
    try {
      final res = await SahhaFlutter.getDemographic();
      if (res == null) return null;

      Map<String, dynamic>? map;
      if (res is String) {
        try {
          final decoded = jsonDecode(res);
          if (decoded is Map<String, dynamic>) map = decoded;
        } catch (_) {
          // not JSON; give up
        }
      } else if (res is Map) {
        map = Map<String, dynamic>.from(res as Map);
      }

      if (map == null) return null;

      return Demographic.fromJson(map);
    } catch (e) {
      rethrow;
    }
  }
}
