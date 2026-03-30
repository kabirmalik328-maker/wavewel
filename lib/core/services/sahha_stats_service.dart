import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/features/sensors/model/sahha_stat_model.dart';

class SahhaStatsService {
  static List<dynamic> _extractArray(dynamic result) {
    try {
      if (result == null) return [];

      if (result is List) return result;

      if (result is String) {
        final decoded = jsonDecode(result);
        return _extractArray(decoded);
      }

      if (result is Map) {
        if (result['stats'] is List) return result['stats'] as List<dynamic>;
        if (result['data'] is List) return result['data'] as List<dynamic>;

        final expanded = <dynamic>[];
        for (final value in result.values) {
          if (value is List) expanded.addAll(value);
        }
        return expanded;
      }
    } catch (e, stack) {
      if (kDebugMode) {
        debugPrint('❌ PARSE ERROR: $e');
        debugPrint('📍 STACK: $stack');
      }
    }

    return [];
  }

  static List<SahhaStat> _parseResult(dynamic result) {
    final arr = _extractArray(result);
    final out = <SahhaStat>[];

    for (final item in arr) {
      try {
        final map = item is String
            ? jsonDecode(item) as Map<String, dynamic>
            : Map<String, dynamic>.from(item as Map);
        out.add(SahhaStat.fromJson(map));
      } catch (e, stack) {
        if (kDebugMode) {
          debugPrint('❌ Item parse failed: $e');
          debugPrint('📍 STACK: $stack');
        }
      }
    }

    return out;
  }

  static Future<List<SahhaStat>> _retryStats(
    SahhaSensor sensor,
    DateTime start,
    DateTime end,
  ) async {
    final retryStart = start.toUtc();
    final retryEnd = end.toUtc();

    try {
      final fallbackRes = await SahhaFlutter.getStats(
        sensor: sensor,
        startDateTime: retryStart,
        endDateTime: retryEnd,
      ).timeout(const Duration(seconds: 20));
      return _parseResult(fallbackRes);
    } catch (e, stack) {
      if (kDebugMode) {
        debugPrint('❌ Retry failed for ${sensor.name}: $e');
        debugPrint('📍 STACK: $stack');
      }
      return [];
    }
  }

  static Future<List<SahhaStat>> getStats(
    SahhaSensor sensor,
    DateTime start,
    DateTime end,
  ) async {
    final isAuthenticated = await SahhaDataService.isAuthenticated();
    if (!isAuthenticated) {
      throw Exception('Sahha not authenticated');
    }

    final utcStart = start.toUtc();
    final utcEnd = end.toUtc();

    if (!utcStart.isBefore(utcEnd)) {
      throw Exception('Invalid date range: start >= end');
    }

    if (kDebugMode) {
      debugPrint('📡 REQUEST: ${sensor.name}');
      debugPrint('Start: $utcStart');
      debugPrint('End: $utcEnd');
    }

    try {
      final res = await SahhaFlutter.getStats(
        sensor: sensor,
        startDateTime: utcStart,
        endDateTime: utcEnd,
      ).timeout(const Duration(seconds: 20));

      if (kDebugMode) {
        debugPrint('📦 RAW RESPONSE: $res');
      }

      final parsed = _parseResult(res);

      if (kDebugMode) {
        debugPrint('✅ Parsed count: ${parsed.length}');
      }

      if (parsed.isEmpty) {
        if (kDebugMode) {
          debugPrint('⚠️ EMPTY RESPONSE — NOT FALLBACK YET');
        }
        return parsed;
      }

      return parsed;
    } catch (e, stack) {
      final message = e.toString();
      if (message.contains('getZoneOffset')) {
        if (kDebugMode) {
          debugPrint('⚠️ Device Health Connect outdated: $message');
          debugPrint('📍 STACK: $stack');
        }
        return [];
      }

      if (kDebugMode) {
        debugPrint('❌ ERROR: $e');
        debugPrint('📍 STACK: $stack');
      }
      return await _retryStats(sensor, utcStart, utcEnd);
    }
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
