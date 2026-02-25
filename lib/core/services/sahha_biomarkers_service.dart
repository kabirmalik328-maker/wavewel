import 'dart:convert';

import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/features/sensors/model/sahha_biomarker_model.dart';

class SahhaBiomarkersService {
  /// Fetch biomarkers for given categories/types and date range.
  static Future<List<SahhaBiomarker>> getBiomarkers({
    required List<SahhaBiomarkerCategory> categories,
    required List<SahhaBiomarkerType> types,
    required DateTime start,
    required DateTime end,
  }) async {
    final dynamic res = await SahhaFlutter.getBiomarkers(
      categories: categories,
      types: types,
      startDateTime: start,
      endDateTime: end,
    );

    if (res == null) return [];

    List<dynamic> arr = [];
    if (res is String) {
      try {
        final decoded = jsonDecode(res);
        if (decoded is List) arr = decoded;
        else if (decoded is Map && decoded['biomarkers'] is List) arr = decoded['biomarkers'];
      } catch (_) {
        return [];
      }
    } else if (res is List) {
      arr = res as List<dynamic>;
    } else if (res is Map && res['biomarkers'] is List) {
      arr = res['biomarkers'] as List<dynamic>;
    }

    final out = <SahhaBiomarker>[];
    for (final item in arr) {
      try {
        final map = item is String ? jsonDecode(item) as Map<String, dynamic> : Map<String, dynamic>.from(item as Map);
        out.add(SahhaBiomarker.fromJson(map));
      } catch (_) {}
    }
    return out;
  }
}
