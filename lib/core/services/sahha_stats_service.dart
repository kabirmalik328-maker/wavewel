import 'dart:convert';

import 'package:flutter/foundation.dart';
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
        if (decoded is List) {
          arr = decoded;
        } else if (decoded is Map && decoded['stats'] is List) arr = decoded['stats'];
      } catch (_) {
        return [];
      }
    } else if (res is List) {
      arr = res;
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

  /// Fetch today's stats for common health sensors (steps, sleep, heart rate)
  /// Returns a map of sensor type to stats list
  /// Note: SDK requires end time > start time (even by 1ms)
  static Future<Map<String, List<SahhaStat>>> getTodaysStats() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final nowEnd = now.add(const Duration(milliseconds: 1));

    final Map<String, List<SahhaStat>> results = {};

    // Fetch stats for each sensor
    final sensors = [
      SahhaSensor.steps,
      SahhaSensor.sleep,
      SahhaSensor.heart_rate,
      SahhaSensor.exercise,
    ];

    for (final sensor in sensors) {
      try {
        // Use start of day to current time for today's cumulative stats
        final stats = await getStats(sensor, startOfDay, nowEnd);
        if (stats.isNotEmpty) {
          results[sensor.name] = stats;
          if (kDebugMode) {
            debugPrint('📊 Local ${sensor.name}: ${stats.length} records');
            for (final stat in stats) {
              debugPrint('  - ${stat.type}: ${stat.value} ${stat.unit}');
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Failed to fetch ${sensor.name}: $e');
      }
    }

    return results;
  }

  /// Get aggregated value for a specific sensor from today's stats
  static double getAggregatedValue(List<SahhaStat> stats) {
    if (stats.isEmpty) return 0.0;
    
    // For most sensors, we want the sum (e.g., total steps)
    // For heart rate, we might want average instead
    double total = 0.0;
    for (final stat in stats) {
      total += stat.value;
    }
    
    return total;
  }
}
