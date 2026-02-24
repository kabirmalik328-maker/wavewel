import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class SahhaService {
  static const String _base = 'https://sandbox-api.sahha.ai/api/v1/profile';

    // NOTE: keep this token here for sandbox use only (sandbox account token)
    static String authorizationHeader =
      'account eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJodHRwczovL2FwaS5zYWhoYS5haS9jbGFpbXMvYWNjb3VudElkIjoiMTVkZjA0NzYtNGNhZC00MWJiLWExYzAtMTE3Mzg0ZGFlNGJlIiwiaHR0cHM6Ly9hcGkuc2FoaGEuYWkvY2xhaW1zL2FkbWluIjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9hY2NvdW50IjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGEuYWkvY2xhaW1zL3NhaGhhQXBpU2NvcGUiOiJzYW5kYm94IiwiaHR0cHM6Ly9hcGkuc2FoaGEuYWkvY2xhaW1zL3JlZ2lvbiI6IlVTIiwiZXhwIjoxNzczOTA4MjI0LCJpc3MiOiJodHRwczovL3NhaGhhLXByb2R1Y3Rpb24uYXUuYXV0aDAuY29tLyIsImF1ZCI6Imh0dHBzOi8vc2FoaGEtcHJvZHVjdGlvbi5hdS5hdXRoMC5jb20vYXBpL3YyLyJ9.ifrlGlFSgCUTUla_xaG60mXd8-WiHSRUvTLdrtDPjr8';

    static const String _sampleProfileId =
      'SampleProfile-6e230c30-44ff-4ebd-b06d-25a395e6282f';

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

  /// Perform GET request, save raw response to `sahha_responses`, and return parsed JSON or {'raw': body}.
  static Future<dynamic> _getJson(
    String userId,
    String path,
    Map<String, dynamic>? query,
  ) async {
    final qs = _buildQueryString(query);
    final uri = Uri.parse('$_base/$path$qs');

    if (kDebugMode) debugPrint('Sahha GET → $uri');

    http.Response res;
    try {
      res = await http
          .get(uri, headers: {'Authorization': authorizationHeader, 'Accept': 'application/json'})
          .timeout(const Duration(seconds: 30));
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sahha GET failed for $uri: $e');
        debugPrint('$st');
      }
      rethrow;
    }

    if (kDebugMode) {
      debugPrint('Sahha ${res.statusCode} ← $path');
      final preview = res.body.length > 500 ? res.body.substring(0, 500) : res.body;
      debugPrint('Body preview: $preview');
    }

    // Save raw response (best-effort)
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
      if (kDebugMode) debugPrint('  raw response saved to sahha_responses ✓ (len=${res.body.length})');
    } catch (e) {
      if (kDebugMode) debugPrint('  Failed to save raw response: $e');
    }

    if (res.statusCode == 401) {
      throw Exception('Sahha 401: Token expired or wrong account.');
    }
    if (res.statusCode != 200) {
      throw Exception('Sahha API ${res.statusCode}: ${res.body}');
    }

    try {
      final decoded = json.decode(res.body);
      if (kDebugMode) {
        if (decoded is List) {
          debugPrint('  → ${decoded.length} items');
        } else if (decoded is Map) debugPrint('  → keys: ${decoded.keys.toList()}');
      }
      return decoded;
    } catch (_) {
      return {'raw': res.body};
    }
  }

  /// Check minimal Sahha tables exist.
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

  static Future<void> _ensureSahhaTablesExist() async {
    final missing = await checkSahhaTablesExist();
    if (missing.isNotEmpty) throw Exception('Missing Sahha tables: ${missing.join(', ')}');
  }

  /// Fetch a single Sahha endpoint and save raw response + optionally perform structured inserts.
  static Future<void> _fetchAndSave({
    required String profileId,
    required String path,
    Map<String, dynamic>? queryParameters,
    required String endpointName,
  }) async {
    final qs = _buildQueryString(queryParameters);
    final uriString = '$_base/$path${qs.isNotEmpty ? qs : ''}';
    final uri = Uri.parse(uriString);
    if (kDebugMode) debugPrint('Sahha fetch: $uri');

    try {
      final res = await http.get(uri, headers: {'Authorization': authorizationHeader}).timeout(const Duration(seconds: 30));
      if (kDebugMode) debugPrint('Sahha GET $uri -> ${res.statusCode}');

      dynamic body;
      try {
        body = json.decode(res.body);
      } catch (_) {
        body = {'raw': res.body};
      }

      // Save raw response
      try {
        await SupabaseService.client.from('sahha_responses').insert({
          'user_id': profileId,
          'endpoint': endpointName,
          'params': queryParameters,
          'response': body,
          'fetched_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to persist sahha_responses: $e');
      }

      // Best-effort structured inserts
      try {
        if (endpointName == 'score') {
          await _insertScore(profileId, body, queryParameters?['startDateTime']?.toString() ?? '', queryParameters?['endDateTime']?.toString() ?? '');
        } else if (endpointName == 'biomarker') {
          await _insertBiomarkers(profileId, body);
        } else if (endpointName == 'archetypes') {
          await _insertArchetypes(profileId, body);
        } else if (endpointName == 'demographic') {
          await _insertDemographic(profileId, body);
        } else if (endpointName == 'deviceInformation') {
          await _insertDeviceInformation(profileId, body);
        } else if (endpointName == 'insight_trend') {
          await _insertInsightTrend(profileId, body, queryParameters?['startDateTime']?.toString() ?? '', queryParameters?['endDateTime']?.toString() ?? '', queryParameters?['category']?.toString(), queryParameters?['name']?.toString());
        } else if (endpointName == 'insight_comparison') {
          await _insertInsightComparison(profileId, body, queryParameters?['startDateTime']?.toString() ?? '', queryParameters?['endDateTime']?.toString() ?? '', queryParameters?['category']?.toString(), queryParameters?['name']?.toString());
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Structured insert error for $endpointName: $e');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Sahha fetch error for $path: $e');
      rethrow;
    }
  }

  /// Calls a set of endpoints and logs the fetch. Returns counts of inserted items.
  static Future<Map<String, int>> fetchAndSaveAll({
    String? profileId,
    required String startDate,
    required String endDate,
  }) async {
    final userId = _getAuthUserId();
    final sahhaId = _getProfileId(profileId);
    final startTime = DateTime.now().toUtc();
    var status = 'completed';
    String? details;

    int scoreCount = 0;
    int biomarkerCount = 0;
    int trendCount = 0;
    int comparisonCount = 0;
    int archetypeCount = 0;

    if (kDebugMode) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('fetchAndSaveAll START');
      debugPrint('  sahhaId : $sahhaId');
      debugPrint('  userId  : $userId');
      debugPrint('  range   : $startDate → $endDate');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }

    try {
      await _ensureSahhaTablesExist();

      // Score
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'types': ['activity', 'sleep', 'wellbeing', 'mental_wellbeing', 'readiness'],
        };
        final body = await _getJson(userId, 'score/$sahhaId', params);
        scoreCount = await _insertScore(userId, body, startDate, endDate);
        if (kDebugMode) debugPrint('✓ Score done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Score: $e');
      }

      // Biomarkers
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'categories': ['activity', 'body', 'engagement', 'sleep', 'vitals'],
        };
        final body = await _getJson(userId, 'biomarker/$sahhaId', params);
        biomarkerCount = await _insertBiomarkers(userId, body);
        if (kDebugMode) debugPrint('✓ Biomarkers done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Biomarkers: $e');
      }

      // Insight trend
      try {
        final params = {'startDateTime': startDate, 'endDateTime': endDate, 'category': 'score', 'name': 'activity'};
        final body = await _getJson(userId, 'insight/trend/$sahhaId', params);
        trendCount = await _insertInsightTrend(userId, body, startDate, endDate, 'score', 'activity');
        if (kDebugMode) debugPrint('✓ Insight trend done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Trend: $e');
      }

      // Insight comparison
      try {
        final params = {'startDateTime': startDate, 'endDateTime': endDate, 'category': 'score', 'name': 'activity'};
        final body = await _getJson(userId, 'insight/comparison/$sahhaId', params);
        comparisonCount = await _insertInsightComparison(userId, body, startDate, endDate, 'score', 'activity');
        if (kDebugMode) debugPrint('✓ Insight comparison done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Comparison: $e');
      }

      // Archetypes
      try {
        final params = {'startDateTime': startDate, 'endDateTime': endDate, 'name': 'overall_wellness', 'periodicity': 'weekly'};
        final body = await _getJson(userId, 'archetypes/$sahhaId', params);
        archetypeCount = await _insertArchetypes(userId, body);
        if (kDebugMode) debugPrint('✓ Archetypes done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Archetypes: $e');
      }

      _onDataSavedController.add(null);
      if (kDebugMode) debugPrint('fetchAndSaveAll COMPLETE ✓');
    } catch (e) {
      status = AppStrings.failed.tr();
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

    return {
      'score': scoreCount,
      'biomarker': biomarkerCount,
      'trend': trendCount,
      'comparison': comparisonCount,
      'archetype': archetypeCount,
    };
  }

  // ---------------- Structured inserts ----------------
  static Future<int> _insertScore(String userId, dynamic body, String startDate, String endDate) async {
    final List<Map<String, dynamic>> rows = [];
    try {
      final List<dynamic> items = [];
      if (body is Map && body['scores'] is List) {
        items.addAll(body['scores']);
      } else if (body is Map && body['data'] is List) items.addAll(body['data']);
      else if (body is List) items.addAll(body);

      final startDt = DateTime.tryParse(startDate);
      final endDt = DateTime.tryParse(endDate);

      for (final it in items) {
        if (it is! Map) continue;
        final scoreType = (it['type'] ?? it['name'] ?? it['scoreType'])?.toString() ?? 'unknown';
        final rawVal = it['value'] ?? it['score'];
        final num? value = rawVal is num ? rawVal : num.tryParse(rawVal?.toString() ?? '');
        rows.add({
          'user_id': userId,
          'start_datetime': startDt?.toIso8601String(),
          'end_datetime': endDt?.toIso8601String(),
          'score_type': scoreType,
          'score_value': value,
          'components': it['components'],
          'response': it,
          'fetched_at': DateTime.now().toUtc().toIso8601String(),
        });
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_score').insert(rows);
      return rows.length;
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting score: $e');
      return 0;
    }
  }

  static Future<int> _insertBiomarkers(String userId, dynamic body) async {
    final List<Map<String, dynamic>> rows = [];
    try {
      final List<dynamic> items = [];
      if (body is Map && body['biomarkers'] is List) {
        items.addAll(body['biomarkers']);
      } else if (body is Map && body['data'] is List) items.addAll(body['data']);
      else if (body is List) items.addAll(body);

      final fetchedAt = DateTime.now().toUtc().toIso8601String();
      for (final it in items) {
        if (it is! Map) continue;
        final biomarkerType = (it['type'] ?? it['biomarkerType'] ?? it['metric'] ?? it['name'])?.toString() ?? 'unknown';
        final rawVal = it['value'] ?? it['amount'];
        final num? value = rawVal is num ? rawVal : num.tryParse(rawVal?.toString() ?? '');
        final observedAt = DateTime.tryParse((it['observedAt'] ?? it['observed_at'] ?? '').toString());
        rows.add({
          'user_id': userId,
          'biomarker_type': biomarkerType,
          'category': (it['category'] ?? it['categoryType'])?.toString(),
          'observed_at': observedAt?.toIso8601String(),
          'value': value,
          'unit': it['unit']?.toString(),
          'details': it['details'],
          'response': it,
          'fetched_at': fetchedAt,
        });
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_biomarkers').insert(rows);
      return rows.length;
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting biomarkers: $e');
      return 0;
    }
  }

  static Future<int> _insertArchetypes(String userId, dynamic body) async {
    final List<Map<String, dynamic>> rows = [];
    try {
      final List<dynamic> items = [];
      if (body is Map && body['archetypes'] is List) {
        items.addAll(body['archetypes']);
      } else if (body is List) items.addAll(body);
      else if (body is Map) items.add(body);

      final fetchedAt = DateTime.now().toUtc().toIso8601String();
      for (final it in items) {
        if (it is! Map) continue;
        final periodStart = DateTime.tryParse((it['periodStart'] ?? it['period_start'] ?? '').toString());
        final periodEnd = DateTime.tryParse((it['periodEnd'] ?? it['period_end'] ?? '').toString());
        final rawScore = it['score'] ?? it['archetype_score'];
        final score = rawScore is num ? rawScore : num.tryParse(rawScore?.toString() ?? '');
        rows.add({
          'user_id': userId,
          'name': (it['name'] ?? it['type'] ?? 'unknown').toString(),
          'periodicity': (it['periodicity'] ?? it['periodicityType'])?.toString(),
          'period_start': periodStart?.toIso8601String(),
          'period_end': periodEnd?.toIso8601String(),
          'archetype_score': score,
          'details': it['details'],
          'response': it,
          'fetched_at': fetchedAt,
        });
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_archetypes').insert(rows);
      return rows.length;
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting archetypes: $e');
      return 0;
    }
  }

  static Future<void> _insertDemographic(String userId, dynamic body) async {
    try {
      await SupabaseService.client.from('sahha_demographic').insert({'user_id': userId, 'data': body, 'response': body});
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting demographic: $e');
    }
  }

  static Future<int> _insertInsightTrend(String userId, dynamic body, String startDate, String endDate, String? category, String? name) async {
    try {
      await SupabaseService.client.from('sahha_insight_trend').insert({
        'user_id': userId,
        'category': category,
        'name': name,
        'start_datetime': DateTime.tryParse(startDate)?.toIso8601String(),
        'end_datetime': DateTime.tryParse(endDate)?.toIso8601String(),
        'data': body,
        'response': body,
        'fetched_at': DateTime.now().toUtc().toIso8601String(),
      });
      return 1;
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting insight_trend: $e');
      return 0;
    }
  }

  static Future<int> _insertInsightComparison(String userId, dynamic body, String startDate, String endDate, String? category, String? name) async {
    try {
      await SupabaseService.client.from('sahha_insight_comparison').insert({
        'user_id': userId,
        'category': category,
        'name': name,
        'start_datetime': DateTime.tryParse(startDate)?.toIso8601String(),
        'end_datetime': DateTime.tryParse(endDate)?.toIso8601String(),
        'data': body,
        'response': body,
        'fetched_at': DateTime.now().toUtc().toIso8601String(),
      });
      return 1;
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting insight_comparison: $e');
      return 0;
    }
  }

  static Future<void> _insertDeviceInformation(String userId, dynamic body) async {
    try {
      final devices = <dynamic>[];
      if (body is Map && body['devices'] is List) {
        devices.addAll(body['devices']);
      } else if (body is List) devices.addAll(body);
      else if (body is Map) devices.add(body);

      final rows = <Map<String, dynamic>>[];
      for (final d in devices) {
        if (d is! Map) continue;
        rows.add({
          'user_id': userId,
          'device_id': d['id'] ?? d['device_id'],
          'vendor': d['vendor'] ?? d['manufacturer'],
          'model': d['model'],
          'os': d['os'] ?? d['platform'],
          'last_seen': d['last_seen'] ?? d['lastSeen'],
          'info': d,
          'response': d,
        });
      }
      if (rows.isNotEmpty) await SupabaseService.client.from('sahha_device_information').insert(rows);
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting device information: $e');
    }
  }

  // ---------------- Debug helpers ----------------
  static Future<void> testApiConnection() async {
    try {
      final uri = Uri.parse('$_base/score/${_getProfileId()}?startDateTime=2026-02-14&endDateTime=2026-02-20&types=activity&types=sleep&types=wellbeing');
      debugPrint('Testing Sahha API: $uri');
      final res = await http.get(uri, headers: {'Authorization': authorizationHeader, 'Content-Type': 'application/json'}).timeout(const Duration(seconds: 30));
      debugPrint('Test ${res.statusCode}: ${res.body}');
    } catch (e) {
      debugPrint('Test error: $e');
    }
  }

  static Future<String> testApiConnectionResult() async {
    try {
      final uri = Uri.parse('$_base/score/${_getProfileId()}?startDateTime=2026-02-14&endDateTime=2026-02-20&types=activity&types=sleep&types=wellbeing');
      final res = await http.get(uri, headers: {'Authorization': authorizationHeader, 'Content-Type': 'application/json'}).timeout(const Duration(seconds: 30));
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
        'sahha_responses', 'sahha_score', 'sahha_biomarkers', 'sahha_insight_trend', 'sahha_insight_comparison',
      ]) {
        try {
          final res = await SupabaseService.client.from(t).select().eq('user_id', userId);
          parts.add('$t: ${res.length}');
        } catch (e) {
          parts.add('$t: error');
        }
      }
      return parts.join('\n');
    } catch (e) {
      return 'Counts error: $e';
    }
  }
}
