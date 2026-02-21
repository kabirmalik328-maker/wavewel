import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'supabase_service.dart';

class SahhaService {
  static const String _base = 'https://sandbox-api.sahha.ai/api/v1/profile';

  /// ✅ Correct token — matches account that owns SampleProfile-0b8832b4
  static String authorizationHeader =
      'account eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJodHRwczovL2FwaS5zYWhoYS5haS9jbGFpbXMvYWNjb3VudElkIjoiMGUyYzFlOWQtODE4Ny00OGI5LWI4NWQtMGEyZGIxMWU0ZTgwIiwiaHR0cHM6Ly9hcGkuc2FoaGEuYWkvY2xhaW1zL2FkbWluIjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9hY2NvdW50IjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9zYWhoYUFwaVNjb3BlIjoic2FuZGJveCIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9yZWdpb24iOiJVUyIsImV4cCI6MTc3MzY3NTY4MiwiaXNzIjoiaHR0cHM6Ly9zYWhoYS1wcm9kdWN0aW9uLmF1LmF1dGgwLmNvbS8iLCJhdWQiOiJodHRwczovL3NhaGhhLXByb2R1Y3Rpb24uYXUuYXV0aDAuY29tL2FwaS92Mi8ifQ.zWvtHTVcFWnXHXI5qJ1nmlrzM7joBo9S4MvTQcxe8zc';

  /// Sandbox sample profile for testing
  static const String _sampleProfileId =
      'SampleProfile-0b8832b4-0088-4596-9347-7eb1f057e05a';

  /// Override this with real Sahha profile ID in production
  static String? sahhaProfileId;

  static final StreamController<void> _onDataSavedController =
      StreamController<void>.broadcast();
  static Stream<void> get onDataSaved => _onDataSavedController.stream;

  static String _getProfileId([String? override]) =>
      override ?? sahhaProfileId ?? _sampleProfileId;

  static String _getAuthUserId() {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');
    return user.id;
  }

  static String _buildQueryString(Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) return '';
    final parts = <String>[];
    params.forEach((key, value) {
      if (value == null) return;
      if (value is Iterable) {
        for (final v in value) {
          parts.add('${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(v.toString())}');
        }
      } else {
        parts.add('${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value.toString())}');
      }
    });
    return parts.isNotEmpty ? '?${parts.join('&')}' : '';
  }

  /// Fetches JSON from Sahha API and saves raw response to sahha_responses table.
  static Future<dynamic> _getJson(
    String userId,
    String path,
    Map<String, dynamic>? query,
  ) async {
    final qs = _buildQueryString(query);
    final uri = Uri.parse('$_base/$path$qs');

    if (kDebugMode) debugPrint('Sahha GET → $uri');

    final res = await http.get(uri, headers: {
      'Authorization': authorizationHeader,
      'Content-Type': 'application/json',
    });

    if (kDebugMode) {
      debugPrint('Sahha ${res.statusCode} ← $path');
      final preview = res.body.length > 500 ? res.body.substring(0, 500) : res.body;
      debugPrint('Body preview: $preview');
    }

    // ── Save raw response to sahha_responses ──────────────────
    try {
      dynamic parsedForStorage;
      try {
        parsedForStorage = json.decode(res.body);
      } catch (_) {
        parsedForStorage = {'raw': res.body};
      }

      await SupabaseService.client.from('sahha_responses').insert({
        'user_id': userId,
        'endpoint': path,
        'params': query,
        'response': parsedForStorage,
        'fetched_at': DateTime.now().toUtc().toIso8601String(),
      });
      if (kDebugMode) debugPrint('  raw response saved to sahha_responses ✓');
    } catch (e) {
      if (kDebugMode) debugPrint('  Failed to save raw response: $e');
    }
    // ─────────────────────────────────────────────────────────

    if (res.statusCode == 401) {
      throw Exception('Sahha 401: Token expired or wrong account.');
    }
    if (res.statusCode != 200) {
      throw Exception('Sahha API ${res.statusCode}: ${res.body}');
    }

    try {
      final decoded = json.decode(res.body);
      if (kDebugMode) {
        if (decoded is List) debugPrint('  → ${decoded.length} items');
        else if (decoded is Map) debugPrint('  → keys: ${decoded.keys.toList()}');
      }
      return decoded;
    } catch (_) {
      return {'raw': res.body};
    }
  }

  // ===================== TABLE CHECK =====================
  static Future<List<String>> checkSahhaTablesExist() async {
    const requiredTables = <String>[
      'sahha_responses',
      'sahha_score',
      'sahha_biomarkers',
      'sahha_archetypes',
      'sahha_insight_trend',
      'sahha_insight_comparison',
      'sahha_fetch_logs',
    ];
    final missing = <String>[];
    for (final table in requiredTables) {
      try {
        await SupabaseService.client.from(table).select('id').limit(1);
      } catch (e) {
        if (kDebugMode) debugPrint('Table missing: $table');
        missing.add(table);
      }
    }
    return missing;
  }

  // ===================== MAIN FETCH ALL =====================
  static Future<void> fetchAndSaveAll({
    String? profileId,
    required String startDate,
    required String endDate,
  }) async {
    final userId = _getAuthUserId();
    final sahhaId = _getProfileId(profileId);
    final startTime = DateTime.now().toUtc();
    var status = 'completed';
    String? details;

    if (kDebugMode) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('fetchAndSaveAll START');
      debugPrint('  sahhaId : $sahhaId');
      debugPrint('  userId  : $userId');
      debugPrint('  range   : $startDate → $endDate');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }

    try {
      // ── SCORE ─────────────────────────────────────────────
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'types': ['activity', 'sleep', 'wellbeing', 'mental_wellbeing', 'readiness'],
        };
        final body = await _getJson(userId, 'score/$sahhaId', params);
        await _insertScore(userId, body, startDate, endDate);
        if (kDebugMode) debugPrint('✓ Score done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Score: $e');
      }

      // ── BIOMARKERS ─────────────────────────────────────────
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'categories': ['activity', 'body', 'engagement', 'sleep', 'vitals'],
          'types': [
            'steps', 'floors_climbed', 'active_hours', 'active_duration',
            'activity_low_intensity_duration', 'activity_medium_intensity_duration',
            'activity_high_intensity_duration', 'activity_sedentary_duration',
            'active_energy_burned', 'total_energy_burned',
            'height', 'weight', 'body_mass_index', 'body_fat', 'fat_mass',
            'lean_mass', 'waist_circumference', 'resting_energy_burned',
            'app_sessions', 'app_session_duration', 'app_session_average_duration',
            'sleep_start_time', 'sleep_end_time', 'sleep_duration', 'sleep_debt',
            'sleep_interruptions', 'sleep_in_bed_duration', 'sleep_awake_duration',
            'sleep_light_duration', 'sleep_rem_duration', 'sleep_deep_duration',
            'sleep_regularity', 'sleep_latency', 'sleep_efficiency',
            'heart_rate_resting', 'heart_rate_sleep',
            'heart_rate_variability_sdnn', 'heart_rate_variability_rmssd',
            'respiratory_rate', 'respiratory_rate_sleep',
            'oxygen_saturation', 'oxygen_saturation_sleep',
            'vo2_max', 'blood_glucose',
            'blood_pressure_systolic', 'blood_pressure_diastolic',
            'body_temperature_basal', 'skin_temperature_sleep',
          ],
        };
        final body = await _getJson(userId, 'biomarker/$sahhaId', params);
        await _insertBiomarkers(userId, body);
        if (kDebugMode) debugPrint('✓ Biomarkers done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Biomarkers: $e');
      }

      // ── INSIGHT TREND ──────────────────────────────────────
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'category': 'score',
          'name': 'activity',
        };
        final body = await _getJson(userId, 'insight/trend/$sahhaId', params);
        await _insertInsightTrend(userId, body, startDate, endDate, 'score', 'activity');
        if (kDebugMode) debugPrint('✓ Insight trend done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Trend: $e');
      }

      // ── INSIGHT COMPARISON ─────────────────────────────────
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'category': 'score',
          'name': 'activity',
        };
        final body = await _getJson(userId, 'insight/comparison/$sahhaId', params);
        await _insertInsightComparison(userId, body, startDate, endDate, 'score', 'activity');
        if (kDebugMode) debugPrint('✓ Insight comparison done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Comparison: $e');
      }

      // ── ARCHETYPES ─────────────────────────────────────────
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'name': 'overall_wellness',
          'periodicity': 'weekly',
        };
        final body = await _getJson(userId, 'archetypes/$sahhaId', params);
        await _insertArchetypes(userId, body);
        if (kDebugMode) debugPrint('✓ Archetypes done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Archetypes: $e');
      }

      _onDataSavedController.add(null);
      if (kDebugMode) debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      if (kDebugMode) debugPrint('fetchAndSaveAll COMPLETE ✓');
      if (kDebugMode) debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    } catch (e) {
      status = 'failed';
      details = e.toString();
      rethrow;
    } finally {
      try {
        await SupabaseService.client.from('sahha_fetch_logs').insert({
          'user_id': userId,
          'start_time': startTime.toIso8601String(),
          'end_time': DateTime.now().toUtc().toIso8601String(),
          'status': status,
          'details': details,
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to log fetch: $e');
      }
    }
  }

  // ===================== STRUCTURED INSERTS =====================

  static Future<void> _insertScore(
    String userId, dynamic body, String startDate, String endDate,
  ) async {
    final startDt = DateTime.tryParse(startDate);
    final endDt = DateTime.tryParse(endDate);

    final List<Map<String, dynamic>> items = [];
    if (body is List) {
      for (final e in body) { if (e is Map) items.add(Map<String, dynamic>.from(e)); }
    } else if (body is Map) {
      items.add(Map<String, dynamic>.from(body));
    }

    if (items.isEmpty) {
      if (kDebugMode) debugPrint('  Score: empty response, nothing to insert');
      return;
    }

    final rows = items.map((item) {
      final scoreType = (item['type'] ?? item['name'] ?? item['scoreType'])?.toString();
      final value = item['value'] ?? item['score'];
      return <String, dynamic>{
        'user_id': userId,
        'start_datetime': startDt?.toIso8601String(),
        'end_datetime': endDt?.toIso8601String(),
        'score_type': scoreType ?? 'unknown',
        'score_value': value is num ? value : num.tryParse(value?.toString() ?? ''),
        'components': (item['components'] is Map || item['components'] is List)
            ? item['components'] : null,
        'fetched_at': DateTime.now().toUtc().toIso8601String(),
      };
    }).toList();

    if (kDebugMode) debugPrint('  Inserting ${rows.length} score rows: ${rows.map((r) => "${r['score_type']}=${r['score_value']}").join(', ')}');
    await SupabaseService.client.from('sahha_score').insert(rows);
  }

  static Future<void> _insertBiomarkers(String userId, dynamic body) async {
    final List<Map<String, dynamic>> items = [];
    if (body is List) {
      for (final e in body) { if (e is Map) items.add(Map<String, dynamic>.from(e)); }
    } else if (body is Map) {
      items.add(Map<String, dynamic>.from(body));
    }

    if (items.isEmpty) {
      if (kDebugMode) debugPrint('  Biomarkers: empty response, nothing to insert');
      return;
    }

    final fetchedAt = DateTime.now().toUtc().toIso8601String();
    final rows = items.map((item) {
      final biomarkerType =
          (item['type'] ?? item['biomarkerType'] ?? item['metric'] ?? item['name'])
              ?.toString() ?? 'unknown';
      final rawVal = item['value'] ?? item['amount'];
      final num? value = rawVal is num ? rawVal : num.tryParse(rawVal?.toString() ?? '');
      final observedAt = DateTime.tryParse(
        (item['observedAt'] ?? item['observed_at'] ?? '').toString(),
      );
      return <String, dynamic>{
        'user_id': userId,
        'biomarker_type': biomarkerType,
        'category': (item['category'] ?? item['categoryType'])?.toString(),
        'observed_at': observedAt?.toIso8601String(),
        'value': value,
        'unit': item['unit']?.toString(),
        'details': item['details'],
        'fetched_at': fetchedAt,
      };
    }).toList();

    if (kDebugMode) debugPrint('  Inserting ${rows.length} biomarker rows');
    await SupabaseService.client.from('sahha_biomarkers').insert(rows);
  }

  static Future<void> _insertArchetypes(String userId, dynamic body) async {
    final List<Map<String, dynamic>> items = [];
    if (body is List) {
      for (final e in body) { if (e is Map) items.add(Map<String, dynamic>.from(e)); }
    } else if (body is Map) {
      items.add(Map<String, dynamic>.from(body));
    }
    if (items.isEmpty) {
      if (kDebugMode) debugPrint('  Archetypes: empty response');
      return;
    }

    final fetchedAt = DateTime.now().toUtc().toIso8601String();
    final rows = items.map((item) {
      final periodStart = DateTime.tryParse((item['periodStart'] ?? item['period_start'] ?? '').toString());
      final periodEnd = DateTime.tryParse((item['periodEnd'] ?? item['period_end'] ?? '').toString());
      final rawScore = item['score'] ?? item['archetype_score'];
      final score = rawScore is num ? rawScore : num.tryParse(rawScore?.toString() ?? '');
      return <String, dynamic>{
        'user_id': userId,
        'name': (item['name'] ?? item['type'] ?? 'unknown').toString(),
        'periodicity': (item['periodicity'] ?? item['periodicityType'])?.toString(),
        'period_start': periodStart?.toIso8601String(),
        'period_end': periodEnd?.toIso8601String(),
        'archetype_score': score,
        'details': item['details'],
        'fetched_at': fetchedAt,
      };
    }).toList();
    await SupabaseService.client.from('sahha_archetypes').insert(rows);
  }

  static Future<void> _insertInsightTrend(
    String userId, dynamic body, String startDate, String endDate,
    String? category, String? name,
  ) async {
    await SupabaseService.client.from('sahha_insight_trend').insert({
      'user_id': userId,
      'category': category,
      'name': name,
      'start_datetime': DateTime.tryParse(startDate)?.toIso8601String(),
      'end_datetime': DateTime.tryParse(endDate)?.toIso8601String(),
      'data': body,
      'fetched_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  static Future<void> _insertInsightComparison(
    String userId, dynamic body, String startDate, String endDate,
    String? category, String? name,
  ) async {
    await SupabaseService.client.from('sahha_insight_comparison').insert({
      'user_id': userId,
      'category': category,
      'name': name,
      'start_datetime': DateTime.tryParse(startDate)?.toIso8601String(),
      'end_datetime': DateTime.tryParse(endDate)?.toIso8601String(),
      'data': body,
      'fetched_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // ===================== DEBUG HELPERS =====================
  static Future<void> testApiConnection() async {
    try {
      final uri = Uri.parse(
        '$_base/score/${_getProfileId()}?startDateTime=2026-02-14&endDateTime=2026-02-20'
        '&types=activity&types=sleep&types=wellbeing&types=mental_wellbeing&types=readiness',
      );
      debugPrint('Testing Sahha API: $uri');
      final res = await http.get(uri, headers: {
        'Authorization': authorizationHeader,
        'Content-Type': 'application/json',
      });
      debugPrint('Test ${res.statusCode}: ${res.body}');
    } catch (e) {
      debugPrint('Test error: $e');
    }
  }

  static Future<String> testApiConnectionResult() async {
    try {
      final uri = Uri.parse(
        '$_base/score/${_getProfileId()}?startDateTime=2026-02-14&endDateTime=2026-02-20'
        '&types=activity&types=sleep&types=wellbeing&types=mental_wellbeing&types=readiness',
      );
      final res = await http.get(uri, headers: {
        'Authorization': authorizationHeader,
        'Content-Type': 'application/json',
      });
      final preview = res.body.length > 500 ? '${res.body.substring(0, 500)}...' : res.body;
      return 'Status: ${res.statusCode}\nBody: $preview';
    } catch (e) {
      return 'Test error: $e';
    }
  }

  static Future<String> getSahhaCounts() async {
    try {
      final userId = _getAuthUserId();
      final parts = <String>[];
      for (final t in [
        'sahha_responses', 'sahha_score', 'sahha_biomarkers',
        'sahha_insight_trend', 'sahha_insight_comparison',
      ]) {
        try {
          final res = await SupabaseService.client.from(t).select().eq('user_id', userId);
          parts.add('$t: ${res is List ? res.length : 0}');
        } catch (e) { parts.add('$t: error'); }
      }
      return parts.join('\n');
    } catch (e) {
      return 'Counts error: $e';
    }
  }
}