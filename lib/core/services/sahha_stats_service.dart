import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/features/sensors/model/sahha_stat_model.dart';

class SahhaStatsService {
  static ({DateTime start, DateTime end}) _normalizeRange(
    DateTime start,
    DateTime end,
  ) {
    var s = start;
    var e = end;

    // Keep as local timezone to avoid potential timezone edge-case in SDK
    // e.g., some Sahha plugins may expect local DateTime values.
    s = s.toLocal();
    e = e.toLocal();

    final now = DateTime.now().toLocal();

    if (s.isAfter(now)) {
      if (kDebugMode) debugPrint('⚠️ SahhaStatsService: start date is in future, clamping to now-1m.');
      s = now.subtract(const Duration(minutes: 1));
    }

    if (e.isAfter(now)) {
      if (kDebugMode) debugPrint('⚠️ SahhaStatsService: end date is in future, clamping to now.');
      e = now;
    }

    if (!s.isBefore(e)) {
      if (kDebugMode) debugPrint('⚠️ SahhaStatsService: start is not before end, resetting start to end-5m.');
      s = e.subtract(const Duration(minutes: 5));
    }

    if (!e.isAfter(s)) {
      e = s.add(const Duration(seconds: 1));
    }

    return (start: s, end: e);
  }

  static Future<List<SahhaStat>> getStats(
    SahhaSensor sensor,
    DateTime start,
    DateTime end,
  ) async {
    final isAuthenticated = await SahhaDataService.isAuthenticated();
    if (!isAuthenticated) {
      if (kDebugMode) {
        debugPrint(
          '⚠️ Skipping SahhaFlutter.getStats for ${sensor.name}: SDK not authenticated',
        );
      }
      return [];
    }

    final normalized = _normalizeRange(start, end);

    dynamic res;
    try {
      res = await SahhaFlutter.getStats(
        sensor: sensor,
        startDateTime: normalized.start,
        endDateTime: normalized.end,
      ).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      if (kDebugMode)
        debugPrint('⚠️ SahhaFlutter.getStats timed out for ${sensor.name}');
      return [];
    } catch (e) {
      if (kDebugMode)
        debugPrint(
          '⚠️ SahhaFlutter.getStats unavailable for ${sensor.name}: $e',
        );
      return [];
    }

    if (res == null) return [];

    List<dynamic> arr = [];
    if (res is String) {
      try {
        final decoded = jsonDecode(res);
        if (decoded is List) {
          arr = decoded;
        } else if (decoded is Map && decoded['stats'] is List)
          arr = decoded['stats'];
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
        final map = item is String
            ? jsonDecode(item) as Map<String, dynamic>
            : Map<String, dynamic>.from(item as Map);
        out.add(SahhaStat.fromJson(map));
      } catch (_) {}
    }
    return out;
  }

  static Future<Map<String, List<SahhaStat>>> getTodaysStats() async {
    final isAuthenticated = await SahhaDataService.isAuthenticated();
    if (!isAuthenticated) {
      if (kDebugMode) {
        debugPrint(
          '⚠️ Skipping local stats fetch: Sahha SDK not authenticated',
        );
      }
      return {};
    }

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final nowEnd = now.add(const Duration(seconds: 1));

    final Map<String, List<SahhaStat>> results = {};

    final sensors = [
      SahhaSensor.steps,
      SahhaSensor.sleep,
      SahhaSensor.heart_rate,
      SahhaSensor.exercise,
    ];

    for (final sensor in sensors) {
      try {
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

  static double getAggregatedValue(List<SahhaStat> stats) {
    if (stats.isEmpty) return 0.0;

    double total = 0.0;
    for (final stat in stats) {
      total += stat.value;
    }

    return total;
  }
}
