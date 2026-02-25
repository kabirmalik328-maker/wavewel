import 'dart:convert';

import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/features/sensors/model/sahha_stat_model.dart';

class SahhaStatsService {
  /// Fetch stats for a sensor between [start] and [end].
  /// If start==end (both DateTime.now()), the SDK will return today's stat.
  static Future<List<SahhaStat>> getStats(
    SahhaSensor sensor,
    DateTime start,
    DateTime end,
  ) async {
    final dynamic res = await SahhaFlutter.getStats(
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
        else if (decoded is Map && decoded['stats'] is List) arr = decoded['stats'];
      } catch (_) {
        return [];
      }
    } else if (res is List) {
      arr = res as List<dynamic>;
    } else if (res is Map && res['stats'] is List) {
      arr = res['stats'] as List<dynamic>;
    }

    final out = <SahhaStat>[];
    for (final item in arr) {
      try {
        final map = item is String ? jsonDecode(item) as Map<String, dynamic> : Map<String, dynamic>.from(item as Map);
        out.add(SahhaStat.fromJson(map));
      } catch (_) {}
    }
    return out;
  }
}
