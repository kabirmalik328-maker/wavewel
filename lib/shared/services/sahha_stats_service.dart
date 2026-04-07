import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/features/dashboard/view/stats/model/sahha_stat_model.dart';

class SahhaStatsService {
  // these are overridable for unit testing
  static Future<bool> Function() authCheck = SahhaDataService.isAuthenticated;
  static Future<String> Function({
    required SahhaSensor sensor,
    required DateTime startDateTime,
    required DateTime endDateTime,
  })
  statsFetcher = SahhaFlutter.getStats;

  static const Duration _minimumRange = Duration(seconds: 1);
  static const Duration _minimumExerciseRange = Duration(minutes: 1);

  static bool _isInvalidTimeRangeMessage(String message) {
    final lower = message.toLowerCase();
    return lower.contains('end time needs be after start time') ||
        lower.contains('end time needs be after start');
  }

  static ({DateTime start, DateTime end}) _normalizeRange(
    DateTime start,
    DateTime end, {
    SahhaSensor? sensor,
  }) {
    var normalizedStart = start.toUtc();
    var normalizedEnd = end.toUtc();

    if (!normalizedStart.isBefore(normalizedEnd)) {
      normalizedEnd = normalizedStart.add(_minimumRange);
    }

    // Some native SDK paths compare with second precision, so force end to be
    // at least the next second when timestamps collapse after truncation.
    final startSecond = normalizedStart.millisecondsSinceEpoch ~/ 1000;
    final endSecond = normalizedEnd.millisecondsSinceEpoch ~/ 1000;
    if (endSecond <= startSecond) {
      normalizedEnd = DateTime.fromMillisecondsSinceEpoch(
        (startSecond + _minimumRange.inSeconds) * 1000,
        isUtc: true,
      );
    }

    // Exercise requests can be validated with minute-level granularity by the
    // platform SDK, so ensure end lands in a later minute bucket.
    if (sensor == SahhaSensor.exercise) {
      final startMinute = normalizedStart.millisecondsSinceEpoch ~/ 60000;
      final endMinute = normalizedEnd.millisecondsSinceEpoch ~/ 60000;
      if (endMinute <= startMinute) {
        normalizedEnd = normalizedStart.add(_minimumExerciseRange);
      }
    }

    return (start: normalizedStart, end: normalizedEnd);
  }

  static List<SahhaStat> parseStatsFromResponse(dynamic result) {
    return _parseResult(result);
  }

  static void _trackEvent(String event, Map<String, dynamic> properties) {
    if (kDebugMode) {
      debugPrint('ðŸ“ˆ Analytics Event: $event');
      debugPrint('    Properties: ${properties.toString()}');
    }
    // TODO: Integrate with real analytics backend when available.
  }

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
        debugPrint('âŒ PARSE ERROR: $e');
        debugPrint('ðŸ“ STACK: $stack');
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
          debugPrint('âŒ Item parse failed: $e');
          debugPrint('ðŸ“ STACK: $stack');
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
    final normalized = _normalizeRange(start, end, sensor: sensor);
    final retryStart = normalized.start;
    final retryEnd = normalized.end;

    try {
      final fallbackRes = await statsFetcher(
        sensor: sensor,
        startDateTime: retryStart,
        endDateTime: retryEnd,
      ).timeout(const Duration(seconds: 20));
      return _parseResult(fallbackRes);
    } catch (e) {
      if (_isInvalidTimeRangeMessage(e.toString())) {
        _trackEvent('sahha_stats_invalid_range', {
          'sensor': sensor.name,
          'start': retryStart.toIso8601String(),
          'end': retryEnd.toIso8601String(),
        });
        return [];
      }
      return [];
    }
  }

  static Future<List<SahhaStat>> getStats(
    SahhaSensor sensor,
    DateTime start,
    DateTime end,
  ) async {
    final isAuthenticated = await authCheck();
    if (!isAuthenticated) {
      _trackEvent('sahha_stats_auth_required', {
        'sensor': sensor.name,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      });
      throw Exception('Sahha not authenticated');
    }

    final normalized = _normalizeRange(start, end, sensor: sensor);
    final utcStart = normalized.start;
    final utcEnd = normalized.end;

    if (kDebugMode) {
      debugPrint('ðŸ“¡ REQUEST: ${sensor.name}');
      debugPrint('Start: $utcStart');
      debugPrint('End: $utcEnd');
    }

    try {
      final res = await statsFetcher(
        sensor: sensor,
        startDateTime: utcStart,
        endDateTime: utcEnd,
      ).timeout(const Duration(seconds: 20));

      if (kDebugMode) {
        debugPrint('ðŸ“¦ RAW RESPONSE: $res');
      }

      final parsed = _parseResult(res);

      if (kDebugMode) {
        debugPrint('âœ… Parsed count: ${parsed.length}');
      }

      if (parsed.isEmpty) {
        _trackEvent('sahha_stats_empty', {
          'sensor': sensor.name,
          'start': utcStart.toIso8601String(),
          'end': utcEnd.toIso8601String(),
        });

        if (kDebugMode) {
          debugPrint('âš ï¸ EMPTY RESPONSE â€” attempting 24h debug fallback');
        }

        final nowUtc = DateTime.now().toUtc();
        final fallbackStart = nowUtc.subtract(const Duration(hours: 24));
        if (kDebugMode) {
          debugPrint('ðŸ“¡ Debug fallback range: $fallbackStart -> $nowUtc');
        }

        try {
          final fallbackRes = await statsFetcher(
            sensor: sensor,
            startDateTime: fallbackStart,
            endDateTime: nowUtc,
          ).timeout(const Duration(seconds: 20));

          if (kDebugMode) {
            debugPrint('ðŸ“¦ Debug fallback RAW RESPONSE: $fallbackRes');
          }

          final fallbackParsed = _parseResult(fallbackRes);
          _trackEvent('sahha_stats_fallback', {
            'sensor': sensor.name,
            'fallback_count': fallbackParsed.length,
          });
          return fallbackParsed;
        } catch (e2, stack2) {
          if (kDebugMode) {
            debugPrint('âŒ Debug fallback failed: $e2');
            debugPrint('ðŸ“ STACK: $stack2');
          }
          return [];
        }
      }

      _trackEvent('sahha_stats_success', {
        'sensor': sensor.name,
        'count': parsed.length,
      });
      return parsed;
    } catch (e, stack) {
      final message = e.toString();
      if (_isInvalidTimeRangeMessage(message)) {
        _trackEvent('sahha_stats_invalid_range', {
          'sensor': sensor.name,
          'start': utcStart.toIso8601String(),
          'end': utcEnd.toIso8601String(),
        });
        return [];
      }

      if (message.contains('getZoneOffset')) {
        if (kDebugMode) {
          debugPrint('âš ï¸ Device Health Connect outdated: $message');
          debugPrint('ðŸ“ STACK: $stack');
        }
        _trackEvent('sahha_stats_error', {
          'sensor': sensor.name,
          'error': message,
        });
        return [];
      }

      if (kDebugMode) {
        debugPrint('âŒ ERROR: $e');
        debugPrint('ðŸ“ STACK: $stack');
      }
      _trackEvent('sahha_stats_error', {
        'sensor': sensor.name,
        'error': message,
      });
      return await _retryStats(sensor, utcStart, utcEnd);
    }
  }

  static Future<Map<String, List<SahhaStat>>> getTodaysStats() async {
    final isAuthenticated = await authCheck();
    if (!isAuthenticated) {
      _trackEvent('sahha_stats_todays_stats_auth_required', {});
      if (kDebugMode) {
        debugPrint(
          'âš ï¸ Skipping local stats fetch: Sahha SDK not authenticated',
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
            debugPrint('ðŸ“Š Local ${sensor.name}: ${stats.length} records');
            for (final stat in stats) {
              debugPrint('  - ${stat.type}: ${stat.value} ${stat.unit}');
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('âš ï¸ Failed to fetch ${sensor.name}: $e');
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
