import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import 'supabase_service.dart';

class SahhaService {
  static const String _base = 'https://sandbox-api.sahha.ai/api/v1/profile';

  // NOTE: Replace with your real token before production.
  static String authorizationHeader =
      'account eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJodHRwczovL2FwaS5zYWhoYS5haS9jbGFpbXMvYWNjb3VudElkIjoiODU0ZGI5ZWYtM2MyZi00M2Q0LWEwOGEtNTU4ZWEyZTVmM2ExIiwiaHR0cHM6Ly9hcGkuc2FoaGEuYWkvY2xhaW1zL2FkbWluIjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9hY2NvdW50IjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9zYWhoYUFwaVNjb3BlIjoic2FuZGJveCIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9yZWdpb24iOiJVUyIsImV4cCI6MTc3MzU4MTUzNSwiaXNzIjoiaHR0cHM6Ly9zYWhoYS1wcm9kdWN0aW9uLmF1LmF1dGgwLmNvbS8iLCJhdWQiOiJodHRwczovL3NhaGhhLXByb2R1Y3Rpb24uYXUuYXV0aDAuY29tL2FwaS92Mi8ifQ.Ef0atPzN2x8d0zKDPod7_l2LPmf5b-B-Fh795KXy6LA';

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
    return parts.join('&');
  }

  /// Return a list of missing Sahha tables (empty list when all present).
  static Future<List<String>> checkSahhaTablesExist() async {
    final required = [
      'sahha_responses',
      'sahha_score',
      'sahha_biomarkers',
      'sahha_insight_trend',
    ];

    final missing = <String>[];
    for (final table in required) {
      try {
        await SupabaseService.client.from(table).select('id').limit(1).maybeSingle();
      } catch (e) {
        if (kDebugMode) debugPrint('Sahha table check failed for $table: $e');
        missing.add(table);
      }
    }
    return missing;
  }

  /// Ensure required tables exist and throw if any are missing.
  static Future<void> _ensureSahhaTablesExist() async {
    final missing = await checkSahhaTablesExist();
    if (missing.isNotEmpty) throw Exception('Missing Sahha tables: ${missing.join(', ')}');
  }

  /// Fetch one endpoint and save raw response to `sahha_responses` table.
  static Future<void> _fetchAndSave({
    required String profileId,
    required String path,
    Map<String, dynamic>? queryParameters,
    required String endpointName,
  }) async {
    final qs = _buildQueryString(queryParameters);
    final uriString = '$_base/$path${qs.isNotEmpty ? '?$qs' : ''}';
    final uri = Uri.parse(uriString);

    try {
      final res = await http.get(uri, headers: {'Authorization': authorizationHeader});
      if (kDebugMode) debugPrint('Sahha GET $uri -> ${res.statusCode}');

      dynamic body;
      try {
        body = json.decode(res.body);
      } catch (_) {
        body = {'raw': res.body};
      }

      // Save raw response for full fidelity
      await SupabaseService.client.from('sahha_responses').insert([
        {
          'user_id': profileId,
          'endpoint': endpointName,
          'params': queryParameters,
          'response': body,
          'fetched_at': DateTime.now().toUtc().toIso8601String(),
        }
      ]);

      // Best-effort structured inserts per endpoint
      try {
        if (endpointName == 'score') {
          await _insertScore(profileId, body, queryParameters);
        } else if (endpointName == 'biomarker') {
          await _insertBiomarkers(profileId, body);
        } else if (endpointName == 'archetypes') {
          await _insertArchetypes(profileId, body);
        } else if (endpointName == 'demographic') {
          await _insertDemographic(profileId, body);
        } else if (endpointName == 'deviceInformation') {
          await _insertDeviceInformation(profileId, body);
        } else if (endpointName == 'insight_trend') {
          await _insertInsightTrend(profileId, body, queryParameters);
        } else if (endpointName == 'insight_comparison') {
          await _insertInsightComparison(profileId, body, queryParameters);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Structured insert error for $endpointName: $e');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Sahha fetch error for $path: $e');
    }
  }

  /// Calls a list of Sahha endpoints and stores raw responses. Records a single fetch log.
  static Future<void> fetchAndSaveAll({
    required String profileId,
    required String startDate,
    required String endDate,
  }) async {
    final startTime = DateTime.now().toUtc();
    var status = 'completed';
    String? details;

    // Ensure Sahha-related DB tables exist before attempting inserts so failures
    // are surfaced to the caller (and UI) instead of being silently logged.
    try {
      await _ensureSahhaTablesExist();
    } catch (e) {
      // Surface an explicit error so callers (UI) can react
      throw Exception('Database not initialised for Sahha integration: $e');
    }

    try {
      // Score endpoint with repeated `types`
      await _fetchAndSave(
        profileId: profileId,
        path: 'score/$profileId',
        queryParameters: {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'types': ['activity', 'sleep', 'wellbeing', 'mental_wellbeing', 'readiness'],
        },
        endpointName: 'score',
      );

      // Biomarker with many repeated `types` and categories
      await _fetchAndSave(
        profileId: profileId,
        path: 'biomarker/$profileId',
        queryParameters: {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'categories': ['activity', 'body', 'engagement', 'sleep', 'vitals'],
          'types': [
            'steps',
            'floors_climbed',
            'active_hours',
            'active_duration',
            'activity_low_intensity_duration',
            'activity_medium_intensity_duration',
            'activity_high_intensity_duration',
            'activity_sedentary_duration',
            'active_energy_burned',
            'total_energy_burned',
            'height',
            'weight',
            'body_mass_index',
            'body_fat',
            'fat_mass',
            'lean_mass',
            'waist_circumference',
            'resting_energy_burned',
            'app_sessions',
            'app_session_duration',
            'app_session_average_duration',
            'sleep_start_time',
            'sleep_end_time',
            'sleep_duration',
            'sleep_debt',
            'sleep_interruptions',
            'sleep_in_bed_duration',
            'sleep_awake_duration',
            'sleep_light_duration',
            'sleep_rem_duration',
            'sleep_deep_duration',
            'sleep_regularity',
            'sleep_latency',
            'sleep_efficiency',
            'heart_rate_resting',
            'heart_rate_sleep',
            'heart_rate_variability_sdnn',
            'heart_rate_variability_rmssd',
            'respiratory_rate',
            'respiratory_rate_sleep',
            'oxygen_saturation',
            'oxygen_saturation_sleep',
            'vo2_max',
            'blood_glucose',
            'blood_pressure_systolic',
            'blood_pressure_diastolic',
            'body_temperature_basal',
            'skin_temperature_sleep'
          ]
        },
        endpointName: 'biomarker',
      );

      // Archetypes
      await _fetchAndSave(
        profileId: profileId,
        path: 'archetypes/$profileId',
        queryParameters: {'startDateTime': startDate, 'endDateTime': endDate, 'name': 'overall_wellness', 'periodicity': 'monthly'},
        endpointName: 'archetypes',
      );

      // Demographic
      await _fetchAndSave(
        profileId: profileId,
        path: 'demographic/$profileId',
        queryParameters: {'endDateTime': endDate},
        endpointName: 'demographic',
      );

      // Device Information
      await _fetchAndSave(
        profileId: profileId,
        path: 'deviceInformation/$profileId',
        queryParameters: {},
        endpointName: 'deviceInformation',
      );

      // Insight trend
      await _fetchAndSave(
        profileId: profileId,
        path: 'insight/trend/$profileId',
        queryParameters: {'category': 'score', 'name': 'activity', 'startDateTime': startDate, 'endDateTime': endDate},
        endpointName: 'insight_trend',
      );

      // Insight comparison
      await _fetchAndSave(
        profileId: profileId,
        path: 'insight/comparison/$profileId',
        queryParameters: {'category': 'score', 'name': 'activity', 'startDateTime': startDate, 'endDateTime': endDate},
        endpointName: 'insight_comparison',
      );
    } catch (e) {
      status = 'failed';
      details = e.toString();
      if (kDebugMode) debugPrint('fetchAndSaveAll error: $e');
    } finally {
      final endTime = DateTime.now().toUtc();
      try {
        await SupabaseService.client.from('sahha_fetch_logs').insert([
          {
            'user_id': profileId,
            'start_time': startTime.toIso8601String(),
            'end_time': endTime.toIso8601String(),
            'status': status,
            'details': details,
          }
        ]);
      } catch (_) {}
    }
  }

  // Structured parsers and insert helpers
  static Future<void> _insertScore(String userId, dynamic body, Map<String, dynamic>? params) async {
    try {
      final items = <dynamic>[];
      if (body is Map && body['scores'] != null && body['scores'] is List) {
        items.addAll(body['scores']);
      } else if (body is Map && body['data'] != null && body['data'] is List) {
        items.addAll(body['data']);
      } else if (body is Map && body['score'] != null) {
        items.add(body['score']);
      }

      if (items.isEmpty && body is Map) {
        final mapped = _scoreFromMap(body, params, userId);
        if (mapped != null) await SupabaseService.client.from('sahha_score').insert([mapped]);
        return;
      }

      final rows = <Map<String, dynamic>>[];
      for (final it in items) {
        final mapped = _scoreFromMap(it, params, userId);
        if (mapped != null) rows.add(mapped);
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_score').insert(rows);
    } catch (_) {}
  }

  static Map<String, dynamic>? _scoreFromMap(dynamic m, Map<String, dynamic>? params, String userId) {
    try {
      if (m == null) return null;
      final start = params?['startDateTime'];
      final end = params?['endDateTime'];
      final scoreType = m['type'] ?? m['name'] ?? null;
      final value = m['value'] ?? m['score'] ?? m['score_value'] ?? null;
      final components = m['components'] ?? m['breakdown'] ?? null;

      return {
        'user_id': userId,
        'start_datetime': start,
        'end_datetime': end,
        'score_type': scoreType,
        'score_value': value,
        'components': components,
        'response': m,
      };
    } catch (_) {
      return null;
    }
  }

  static Future<void> _insertBiomarkers(String userId, dynamic body) async {
    try {
      final items = <dynamic>[];
      if (body is Map && body['biomarkers'] is List) items.addAll(body['biomarkers']);
      if (body is Map && body['data'] is List) items.addAll(body['data']);
      if (body is List) items.addAll(body);

      final rows = <Map<String, dynamic>>[];
      for (final it in items) {
        try {
          final type = it['type'] ?? it['name'] ?? it['biomarkerType'] ?? null;
          final category = it['category'] ?? it['categories'] ?? null;
          final ts = it['timestamp'] ?? it['observed_at'] ?? it['time'] ?? it['date'] ?? null;
          final value = it['value'] ?? it['measurement'] ?? null;
          final unit = it['unit'] ?? it['uom'] ?? null;
          final details = it['details'] ?? it;
          if (type == null && value == null) continue;
          rows.add({
            'user_id': userId,
            'biomarker_type': type,
            'category': category,
            'observed_at': ts,
            'value': value,
            'unit': unit,
            'details': details,
            'response': it,
          });
        } catch (_) {}
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_biomarkers').insert(rows);
    } catch (_) {}
  }

  static Future<void> _insertArchetypes(String userId, dynamic body) async {
    try {
      final items = <dynamic>[];
      if (body is Map && body['archetypes'] is List) items.addAll(body['archetypes']);
      else if (body is List) items.addAll(body);
      else if (body is Map) items.add(body);

      final rows = <Map<String, dynamic>>[];
      for (final it in items) {
        rows.add({
          'user_id': userId,
          'name': it['name'] ?? it['archetype'] ?? null,
          'periodicity': it['periodicity'] ?? null,
          'period_start': it['startDateTime'] ?? null,
          'period_end': it['endDateTime'] ?? null,
          'archetype_score': it['score'] ?? it['value'] ?? null,
          'details': it,
          'response': it,
        });
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_archetypes').insert(rows);
    } catch (_) {}
  }

  static Future<void> _insertDemographic(String userId, dynamic body) async {
    try {
      await SupabaseService.client.from('sahha_demographic').insert([
        {
          'user_id': userId,
          'data': body,
          'response': body,
        }
      ]);
    } catch (_) {}
  }

  static Future<void> _insertDeviceInformation(String userId, dynamic body) async {
    try {
      final devices = <dynamic>[];
      if (body is Map && body['devices'] is List) devices.addAll(body['devices']);
      else if (body is List) devices.addAll(body);
      else if (body is Map) devices.add(body);

      final rows = <Map<String, dynamic>>[];
      for (final d in devices) {
        rows.add({
          'user_id': userId,
          'device_id': d['id'] ?? d['device_id'] ?? null,
          'vendor': d['vendor'] ?? d['manufacturer'] ?? null,
          'model': d['model'] ?? null,
          'os': d['os'] ?? d['platform'] ?? null,
          'last_seen': d['last_seen'] ?? d['lastSeen'] ?? null,
          'info': d,
          'response': d,
        });
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_device_information').insert(rows);
    } catch (_) {}
  }

  static Future<void> _insertInsightTrend(String userId, dynamic body, Map<String, dynamic>? params) async {
    try {
      await SupabaseService.client.from('sahha_insight_trend').insert([
        {
          'user_id': userId,
          'category': params?['category'] ?? body['category'] ?? null,
          'name': params?['name'] ?? body['name'] ?? null,
          'start_datetime': params?['startDateTime'] ?? null,
          'end_datetime': params?['endDateTime'] ?? null,
          'data': body,
          'response': body,
        }
      ]);
    } catch (_) {}
  }

  static Future<void> _insertInsightComparison(String userId, dynamic body, Map<String, dynamic>? params) async {
    try {
      await SupabaseService.client.from('sahha_insight_comparison').insert([
        {
          'user_id': userId,
          'category': params?['category'] ?? body['category'] ?? null,
          'name': params?['name'] ?? body['name'] ?? null,
          'start_datetime': params?['startDateTime'] ?? null,
          'end_datetime': params?['endDateTime'] ?? null,
          'data': body,
          'response': body,
        }
      ]);
    } catch (_) {}
  }
}