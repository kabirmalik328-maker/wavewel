import 'dart:convert';

import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/features/sensors/model/sahha_sample_model.dart';

class SahhaSamplesService {
  /// Fetch samples for a sensor between [start] and [end].
  /// Returns an empty list if no samples found.
  static Future<List<SahhaSample>> getSamples(
    SahhaSensor sensor,
    DateTime start,
    DateTime end,
  ) async {
    final dynamic res = await SahhaFlutter.getSamples(
      sensor: sensor,
      startDateTime: start,
      endDateTime: end,
    );

    if (res == null) return [];

    List<dynamic> arr = [];
    if (res is String) {
      try {
        final decoded = jsonDecode(res);
        if (decoded is List) arr = decoded;
      } catch (_) {
        return [];
      }
    } else if (res is List) {
      arr = res as List<dynamic>;
    } else if (res is Map && res['samples'] is List) {
      arr = res['samples'] as List<dynamic>;
    }

    final out = <SahhaSample>[];
    for (final item in arr) {
      try {
        final map = item is String ? jsonDecode(item) as Map<String, dynamic> : Map<String, dynamic>.from(item as Map);
        out.add(SahhaSample.fromJson(map));
      } catch (_) {}
    }
    return out;
  }
}
