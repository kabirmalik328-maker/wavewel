import 'dart:convert';

import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/features/demographics/model/demographic_model.dart';

class SahhaDemographicService {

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

  static Future<bool> postDemographic(Demographic demographic) async {
    final err = validateDemographic(demographic);
    if (err != null) throw ArgumentError(err);

    // Check authentication status first
    try {
      final isAuth = await SahhaFlutter.isAuthenticated();
      if (!isAuth) {
        throw Exception('Sahha is not authenticated. Please authenticate first.');
      }
    } catch (authErr) {
      throw Exception('Authentication check failed: $authErr');
    }

    final payload = demographic.toJson();

    try {
      final res = await SahhaFlutter.postDemographic(payload);
      if (res is String) return res.toString().toLowerCase() == 'true';
      return res == true;
    } catch (e) {
      rethrow;
    }
  }

  static Future<Demographic?> getDemographic() async {
    try {
      final res = await SahhaFlutter.getDemographic();
      if (res == null) return null;

      Map<String, dynamic>? map;
      try {
        final decoded = jsonDecode(res);
        if (decoded is Map<String, dynamic>) map = decoded;
      } catch (_) {

      }
    
      if (map == null) return null;

      return Demographic.fromJson(map);
    } catch (e) {
      rethrow;
    }
  }
}
