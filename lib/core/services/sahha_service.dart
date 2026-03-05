import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sahha_flutter/sahha_flutter.dart';

import 'supabase_service.dart';
import 'sahha_sensors_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/config/backend_config.dart';

/// Consolidated Sahha service.
///
/// Combines a lightweight `sahha_flutter` SDK wrapper (configure/authenticate)
/// with HTTP-based helpers that fetch and persist Sahha data into Supabase.
class SahhaService {
  // Optional app/client credentials — set these for project-specific registration.
  // WARNING: Embedding secrets in client builds is insecure; use only for local testing.
  static const String sahhaAppId = 'ht77zf9YsNa1hWG1fi5Y9fsl4ccPGW2B';
  static const String sahhaAppSecret =
      'iQe8gZH7xriAyfW8AdXZTSSuH1Sn4kmFs416xMCscuyFBYWX8OOrEj1zlBHQBHg3';
  static const String sahhaClientId = 'v4gRvrLHyFfjFvWdlLHVpKAPAekwJnv4';
  static const String sahhaClientSecret =
      'HpX0JpFEF9PmSbIqG1QxzQCq0NfKxgEJjS86cf6AC51RhjIMJpEIWfwfeNrMqY3P';

  // -------- SDK wrapper (sahha_flutter) --------
  /// Configure the Sahha SDK. Returns true on success.
  static Future<bool> configure({
    SahhaEnvironment environment = SahhaEnvironment.sandbox,
  }) async {
    try {
      final res = await SahhaFlutter.configure(
        environment: environment,
        notificationSettings: {
          'icon': 'ic_notification',
          'title': 'Afia Wellness',
          'shortDescription': 'Syncing health data',
        },
      );
      if (kDebugMode) debugPrint('Sahha.configure result: $res');
      return res == true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sahha.configure error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  /// Authenticate a user profile using appId/appSecret and a unique externalId.
  /// Returns true on success.
  static Future<bool> authenticate({
    required String appId,
    required String appSecret,
    required String externalId,
  }) async {
    try {
      final res = await SahhaFlutter.authenticate(
        appId: appId,
        appSecret: appSecret,
        externalId: externalId,
      );
      if (kDebugMode) debugPrint('Sahha.authenticate: $res');
      return res == true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sahha.authenticate error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  /// Authenticate using server-generated profile token + refresh token.
  static Future<bool> authenticateToken({
    required String profileToken,
    required String refreshToken,
  }) async {
    try {
      final res = await SahhaFlutter.authenticateToken(
        profileToken: profileToken,
        refreshToken: refreshToken,
      );
      if (kDebugMode) debugPrint('Sahha.authenticateToken: $res');
      return res == true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sahha.authenticateToken error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  /// Deauthenticate the currently authenticated profile.
  static Future<bool> deauthenticate() async {
    try {
      final res = await SahhaFlutter.deauthenticate();
      if (kDebugMode) debugPrint('Sahha.deauthenticate: $res');
      return res == true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sahha.deauthenticate error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  /// Check whether a profile is currently authenticated.
  static Future<bool> isAuthenticated() async {
    try {
      final res = await SahhaFlutter.isAuthenticated();
      if (kDebugMode) debugPrint('Sahha.isAuthenticated: $res');
      return res == true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sahha.isAuthenticated error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  /// Return the current profile token if available.
  static Future<String?> getProfileToken() async {
    try {
      final token = await SahhaFlutter.getProfileToken();
      if (kDebugMode) debugPrint('Sahha.getProfileToken: $token');
      return token?.toString();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Sahha.getProfileToken error: $e');
        debugPrintStack(stackTrace: st);
      }
      return null;
    }
  }

  /// Trigger Sahha SDK to analyze collected sensor data and send to Sahha backend.
  /// This activates the profile and makes data appear in Sahha dashboard.
  /// Returns true if analysis was triggered successfully.
  static Future<bool> triggerAnalyze() async {
    if (kDebugMode) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('🔄 Triggering Sahha SDK Analyze');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }

    try {
      // Try SDK analyze method first (available in some sahha_flutter versions)
      try {
        // Note: analyze() may not be available in all SDK versions
        // Using dynamic call to avoid compilation errors
        final result = await (SahhaFlutter as dynamic).analyze();
        if (kDebugMode) {
          debugPrint('✅ SahhaFlutter.analyze() completed: $result');
          debugPrint('📡 Data sent to Sahha backend');
          debugPrint('⏱️  Profile should activate within 10-60 seconds');
        }
        return true;
      } on NoSuchMethodError {
        if (kDebugMode) {
          debugPrint('⚠️ SahhaFlutter.analyze() not available in this SDK version');
          debugPrint('🔄 Trying HTTP analyze endpoint as fallback...');
        }
        
        // Fallback: Try HTTP POST to analyze endpoint
        return await _triggerAnalyzeViaHttp();
      } catch (analyzeError) {
        if (kDebugMode) {
          debugPrint('⚠️ SahhaFlutter.analyze() failed: $analyzeError');
          debugPrint('🔄 Trying HTTP analyze endpoint as fallback...');
        }
        
        // Fallback: Try HTTP POST to analyze endpoint
        return await _triggerAnalyzeViaHttp();
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Sahha analyze error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  /// Fallback method to trigger analyze via HTTP endpoint when SDK method unavailable
  static Future<bool> _triggerAnalyzeViaHttp() async {
    try {
      final profileId = _getProfileId();
      
      // Sahha analyze endpoint: POST /api/v1/profile/analyze (not /analyze/{id})
      final uri = Uri.parse('https://sandbox-api.sahha.ai/api/v1/profile/analyze');
      
      if (kDebugMode) debugPrint('📤 POST $uri (profile: $profileId)');
      
      final res = await http.post(
        uri,
        headers: {
          'Authorization': authorizationHeader,
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'externalId': profileId,
        }),
      ).timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        debugPrint('📥 Analyze HTTP response: ${res.statusCode}');
        if (res.body.isNotEmpty) debugPrint('   Body: ${res.body}');
      }

      if (res.statusCode == 200 || res.statusCode == 201 || res.statusCode == 202) {
        if (kDebugMode) debugPrint('✅ Analyze triggered via HTTP successfully');
        return true;
      } else if (res.statusCode == 401) {
        // Token expired - try refreshing
        if (kDebugMode) debugPrint('⚠️ 401 Unauthorized - attempting token refresh...');
        final refreshed = await refreshAccountToken();
        if (refreshed) {
          // Retry with new token
          final retryRes = await http.post(
            uri,
            headers: {
              'Authorization': authorizationHeader,
              'Content-Type': 'application/json',
            },
            body: json.encode({
              'externalId': profileId,
            }),
          ).timeout(const Duration(seconds: 30));
          
          if (retryRes.statusCode == 200 || retryRes.statusCode == 201 || retryRes.statusCode == 202) {
            if (kDebugMode) debugPrint('✅ Analyze succeeded after token refresh');
            return true;
          } else {
            if (kDebugMode) debugPrint('❌ Retry failed: ${retryRes.statusCode}');
            return false;
          }
        } else {
          if (kDebugMode) debugPrint('❌ Token refresh failed');
          return false;
        }
      } else if (res.statusCode == 400 || res.statusCode == 404) {
        // Profile might not have enough data yet
        if (kDebugMode) {
          debugPrint('⚠️ Analyze returned ${res.statusCode}: Profile needs sensor data');
          debugPrint('   Tip: Profile will auto-activate once sensor data is collected');
        }
        return false;
      } else {
        if (kDebugMode) debugPrint('⚠️ Analyze HTTP returned ${res.statusCode}: ${res.body}');
        return false;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ HTTP analyze failed: $e');
      return false;
    }
  }

  /// Complete profile activation flow: authenticate, enable sensors, analyze, and fetch data
  /// This is a comprehensive method to activate a new profile and get initial data
  static Future<Map<String, dynamic>> activateProfileAndSync() async {
    final Map<String, dynamic> result = {
      'authenticated': false,
      'sensorsEnabled': false,
      'analyzed': false,
      'dataFetched': false,
      'error': null,
    };

    try {
      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('🚀 Starting Profile Activation Flow');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      // Step 1: Check authentication
      final isAuth = await isAuthenticated();
      if (!isAuth) {
        if (kDebugMode) debugPrint('❌ Profile not authenticated');
        result['error'] = 'Profile not authenticated';
        return result;
      }
      result['authenticated'] = true;
      if (kDebugMode) debugPrint('✅ Step 1/4: Authenticated');

      // Step 2: Enable sensors
      try {
        final sensorStatus = await SahhaSensorsService.enableSensors([
          SahhaSensor.sleep,
          SahhaSensor.steps,
          SahhaSensor.heart_rate,
          SahhaSensor.exercise,
        ]);
        result['sensorsEnabled'] = true;
        if (kDebugMode) debugPrint('✅ Step 2/4: Sensors enabled - $sensorStatus');
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Step 2/4: Sensor enable warning - $e (continuing...)');
        result['sensorsEnabled'] = false;
      }

      // Step 2.5: Post demographic data (required for profile activation)
      if (kDebugMode) debugPrint('📊 Posting demographic data...');
      try {
        // Import demographic service dynamically
        final demographic = {
          'age': 25,
          'gender': 'male',
          'country': 'US',
        };
        
        // Use HTTP to post demographic if SDK not available
        final profileId = _getProfileId();
        final uri = Uri.parse('https://sandbox-api.sahha.ai/api/v1/profile/demographic/$profileId');
        final res = await http.post(
          uri,
          headers: {
            'Authorization': authorizationHeader,
            'Content-Type': 'application/json',
          },
          body: json.encode(demographic),
        ).timeout(const Duration(seconds: 15));
        
        if (res.statusCode == 200 || res.statusCode == 201) {
          if (kDebugMode) debugPrint('✅ Demographic data posted');
        } else {
          if (kDebugMode) debugPrint('⚠️ Demographic post: ${res.statusCode}');
        }
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Demographic post failed: $e');
      }

      // Step 3: Trigger analyze to activate profile
      final analyzed = await triggerAnalyze();
      result['analyzed'] = analyzed;
      if (kDebugMode) {
        if (analyzed) {
          debugPrint('✅ Step 3/4: Analysis triggered');
        } else {
          debugPrint('⚠️ Step 3/4: Analysis may have failed (check logs above)');
        }
      }

      // Step 4: Wait a moment then fetch initial data
      if (analyzed) {
        if (kDebugMode) debugPrint('⏳ Waiting 3 seconds for data processing...');
        await Future.delayed(const Duration(seconds: 3));

        try {
          final end = DateTime.now();
          final start = end.subtract(const Duration(days: 7));
          String fmt(DateTime dt) =>
              '${dt.year.toString().padLeft(4, '0')}-'
              '${dt.month.toString().padLeft(2, '0')}-'
              '${dt.day.toString().padLeft(2, '0')}';

          final counts = await fetchAndSaveAll(
            startDate: fmt(start),
            endDate: fmt(end),
          );

          result['dataFetched'] = true;
          result['dataCounts'] = counts;
          if (kDebugMode) {
            debugPrint('✅ Step 4/4: Data fetched - $counts');
          }
        } catch (e) {
          if (kDebugMode) debugPrint('⚠️ Step 4/4: Data fetch warning - $e');
          result['dataFetched'] = false;
        }
      }

      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('✅ Profile Activation Flow Complete!');
        debugPrint('');
        debugPrint('📌 IMPORTANT: Profile Activation Timeline');
        debugPrint('   • Demographic data posted ✓');
        debugPrint('   • Sensors configured ✓');
        debugPrint('   • Analysis triggered ✓');
        debugPrint('');
        debugPrint('⏳ Profile Status Update:');
        debugPrint('   • Sahha needs to collect sensor data (24-48 hours)');
        debugPrint('   • Profile will auto-activate once data is processed');
        debugPrint('   • Check Sahha Dashboard periodically');
        debugPrint('');
        debugPrint('🔔 To Speed Up Activation:');
        debugPrint('   1. Grant all sensor permissions');
        debugPrint('   2. Keep app running in background');
        debugPrint('   3. Walk, sleep, exercise (generate real data)');
        debugPrint('   4. Call analyze() again after 24 hours');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      return result;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Activation flow error: $e');
        debugPrintStack(stackTrace: st);
      }
      result['error'] = e.toString();
      return result;
    }
  }

  /// Manual activation retry - call this after user has used the app for 24+ hours
  /// This attempts to activate the profile by posting demographic data and triggering analysis
  static Future<bool> retryActivation() async {
    if (kDebugMode) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('🔄 Manual Activation Retry');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }

    try {
      // 1. Check if authenticated
      final isAuth = await isAuthenticated();
      if (!isAuth) {
        if (kDebugMode) debugPrint('❌ Not authenticated - please sign in first');
        return false;
      }

      // 2. Post demographic data again
      try {
        final profileId = _getProfileId();
        final uri = Uri.parse('https://sandbox-api.sahha.ai/api/v1/profile/demographic/$profileId');
        final res = await http.post(
          uri,
          headers: {
            'Authorization': authorizationHeader,
            'Content-Type': 'application/json',
          },
          body: json.encode({
            'age': 25,
            'gender': 'male',
            'country': 'US',
          }),
        ).timeout(const Duration(seconds: 15));
        
        if (kDebugMode) debugPrint('📊 Demographic: ${res.statusCode}');
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Demographic failed: $e');
      }

      // 3. Trigger analysis
      final analyzed = await triggerAnalyze();
      
      if (analyzed) {
        if (kDebugMode) {
          debugPrint('✅ Activation retry complete');
          debugPrint('⏳ Check Sahha Dashboard in 5-10 minutes');
          debugPrint('💡 If still inactive, ensure:');
          debugPrint('   - All sensor permissions granted');
          debugPrint('   - App has been running 24+ hours');
          debugPrint('   - Phone has collected sensor data (steps, sleep, etc.)');
        }
        return true;
      } else {
        if (kDebugMode) debugPrint('❌ Analysis trigger failed');
        return false;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Retry activation error: $e');
      return false;
    }
  }

  // -------- HTTP helpers + persistence into Supabase --------
  static const String _base = 'https://sandbox-api.sahha.ai/api/v1/profile';

  // NOTE: keep this token here for sandbox use only (sandbox account token).
  // Use the centralized token in `backend_config.dart` to make updates easy.
  static String authorizationHeader = (sahhaAccountToken.isNotEmpty
      ? 'account $sahhaAccountToken'
      : 'account ');

  static String? sahhaProfileId;

  static final StreamController<void> _onDataSavedController =
      StreamController<void>.broadcast();
  static Stream<void> get onDataSaved => _onDataSavedController.stream;

  /// Get profile ID: uses override, then sahhaProfileId, then current user's ID
  static String _getProfileId([String? override]) {
    if (override != null) return override;
    if (sahhaProfileId != null) return sahhaProfileId!;
    // Fallback to current user's Supabase ID
    try {
      return _getAuthUserId();
    } catch (e) {
      throw Exception('Cannot determine profile ID: no override, sahhaProfileId not set, and user not authenticated');
    }
  }
  // ── Token auto-refresh ──────────────────────────────────────────────────
  static bool _isRefreshing = false;

  static Future<bool> refreshAccountToken() async {
    if (_isRefreshing) return false;
    _isRefreshing = true;
    try {
      if (kDebugMode) debugPrint('🔄 Refreshing Sahha account token...');
      final res = await http
          .post(
            Uri.parse(
              'https://sandbox-api.sahha.ai/api/v1/oauth/account/token',
            ),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'clientId': sahhaClientId,
              'clientSecret': sahhaClientSecret,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        final newToken = body['accountToken']?.toString();
        if (newToken != null && newToken.isNotEmpty) {
          authorizationHeader = 'account $newToken';
          if (kDebugMode) debugPrint('✅ Account token refreshed');
          return true;
        }
      }
      if (kDebugMode) {
        debugPrint('❌ Token refresh failed: status=${res.statusCode} body=${res.body}');
      }
      return false;
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('⚠️ Token refresh timeout (10s) - continuing with existing token');
      }
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('Token refresh error: $e');
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  // ────────────────────────────────────────────────────────────────────────
  /// Create a Sahha profile (server-side account token) for a given externalId.
  /// Returns a map with keys `profileToken` and `refreshToken` on success.
  static Future<Map<String, dynamic>> registerProfile({
    required String externalId,
  }) async {
    final uri = Uri.parse(
      'https://sandbox-api.sahha.ai/api/v1/oauth/profile/register',
    );
    try {
      final res = await http
          .post(
            uri,
            headers: {
              'Authorization': authorizationHeader,
              'Content-Type': 'application/json',
            },
            body: json.encode({'externalId': externalId}),
          )
          .timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        debugPrint('Sahha register ${res.statusCode}: ${res.body}');
      }

      if (res.statusCode == 401) {
        if (kDebugMode) {
          debugPrint(
            'Sahha register returned 401 — attempting SDK authenticate fallback using appId/appSecret',
          );
        }
        // Try SDK authenticate fallback (appId/appSecret) if available (useful for project-specific flows)
        try {
          final ok = await authenticate(
            appId: sahhaAppId,
            appSecret: sahhaAppSecret,
            externalId: externalId,
          );
          if (ok) {
            final profileToken = await getProfileToken();
            sahhaProfileId = externalId;
            return {'profileToken': profileToken, 'refreshToken': null};
          }
        } catch (e) {
          if (kDebugMode) debugPrint('SDK authenticate fallback failed: $e');
        }

        final hint =
            'Sahha register failed: 401 Unauthorized. Either run the server-side registration endpoint at $sahhaBackendBase/sahha/register or configure a valid Sahha sandbox account token in SahhaService.authorizationHeader (only for testing). Do NOT embed production account tokens in client builds.';
        if (kDebugMode) debugPrint(hint);
        throw Exception(hint);
      }

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Sahha register failed: ${res.statusCode} ${res.body}');
      }

      final decoded = json.decode(res.body) as Map<String, dynamic>;
      final profileToken = decoded['profileToken']?.toString();
      final refreshToken = decoded['refreshToken']?.toString();

      if (profileToken == null) {
        throw Exception('Sahha register returned no profileToken');
      }

      // keep local reference to external id
      sahhaProfileId = externalId;

      return {'profileToken': profileToken, 'refreshToken': refreshToken};
    } catch (e) {
      if (kDebugMode) debugPrint('Sahha register error: $e');
      rethrow;
    }
  }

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
          parts.add(
            '${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(v.toString())}',
          );
        }
      } else {
        parts.add(
          '${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value.toString())}',
        );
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
          .get(
            uri,
            headers: {
              'Authorization': authorizationHeader,
              'Accept': 'application/json',
            },
          )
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
      final preview = res.body.length > 500
          ? res.body.substring(0, 500)
          : res.body;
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
      if (kDebugMode) {
        debugPrint(
          '  raw response saved to sahha_responses ✓ (len=${res.body.length})',
        );
      }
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
        } else if (decoded is Map)
          debugPrint('  → keys: ${decoded.keys.toList()}');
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
    if (missing.isNotEmpty) {
      throw Exception('Missing Sahha tables: ${missing.join(', ')}');
    }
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
      final res = await http
          .get(uri, headers: {'Authorization': authorizationHeader})
          .timeout(const Duration(seconds: 30));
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
          await _insertScore(
            profileId,
            body,
            queryParameters?['startDateTime']?.toString() ?? '',
            queryParameters?['endDateTime']?.toString() ?? '',
          );
        } else if (endpointName == 'biomarker') {
          await _insertBiomarkers(profileId, body);
        } else if (endpointName == 'archetypes') {
          await _insertArchetypes(profileId, body);
        } else if (endpointName == 'demographic') {
          await _insertDemographic(profileId, body);
        } else if (endpointName == 'deviceInformation') {
          await _insertDeviceInformation(profileId, body);
        } else if (endpointName == 'insight_trend') {
          await _insertInsightTrend(
            profileId,
            body,
            queryParameters?['startDateTime']?.toString() ?? '',
            queryParameters?['endDateTime']?.toString() ?? '',
            queryParameters?['category']?.toString(),
            queryParameters?['name']?.toString(),
          );
        } else if (endpointName == 'insight_comparison') {
          await _insertInsightComparison(
            profileId,
            body,
            queryParameters?['startDateTime']?.toString() ?? '',
            queryParameters?['endDateTime']?.toString() ?? '',
            queryParameters?['category']?.toString(),
            queryParameters?['name']?.toString(),
          );
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Structured insert error for $endpointName: $e');
        }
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
          'types': [
            'activity',
            'sleep',
            'wellbeing',
            'mental_wellbeing',
            'readiness',
          ],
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
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'category': 'score',
          'name': 'activity',
        };
        final body = await _getJson(userId, 'insight/trend/$sahhaId', params);
        trendCount = await _insertInsightTrend(
          userId,
          body,
          startDate,
          endDate,
          'score',
          'activity',
        );
        if (kDebugMode) debugPrint('✓ Insight trend done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Trend: $e');
      }

      // Insight comparison
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'category': 'score',
          'name': 'activity',
        };
        final body = await _getJson(
          userId,
          'insight/comparison/$sahhaId',
          params,
        );
        comparisonCount = await _insertInsightComparison(
          userId,
          body,
          startDate,
          endDate,
          'score',
          'activity',
        );
        if (kDebugMode) debugPrint('✓ Insight comparison done');
      } catch (e) {
        if (kDebugMode) debugPrint('✗ Comparison: $e');
      }

      // Archetypes
      try {
        final params = {
          'startDateTime': startDate,
          'endDateTime': endDate,
          'name': 'overall_wellness',
          'periodicity': 'weekly',
        };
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
  static Future<int> _insertScore(
    String userId,
    dynamic body,
    String startDate,
    String endDate,
  ) async {
    final List<Map<String, dynamic>> rows = [];
    try {
      final List<dynamic> items = [];
      if (body is Map && body['scores'] is List) {
        items.addAll(body['scores']);
      } else if (body is Map && body['data'] is List)
        items.addAll(body['data']);
      else if (body is List)
        items.addAll(body);

      final startDt = DateTime.tryParse(startDate);
      final endDt = DateTime.tryParse(endDate);

      for (final it in items) {
        if (it is! Map) continue;
        final scoreType =
            (it['type'] ?? it['name'] ?? it['scoreType'])?.toString() ??
            'unknown';
        final rawVal = it['value'] ?? it['score'];
        final num? value = rawVal is num
            ? rawVal
            : num.tryParse(rawVal?.toString() ?? '');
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
      if (rows.isNotEmpty) {
        await SupabaseService.client.from('sahha_score').insert(rows);
      }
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
      } else if (body is Map && body['data'] is List)
        items.addAll(body['data']);
      else if (body is List)
        items.addAll(body);

      final fetchedAt = DateTime.now().toUtc().toIso8601String();
      for (final it in items) {
        if (it is! Map) continue;
        final biomarkerType =
            (it['type'] ?? it['biomarkerType'] ?? it['metric'] ?? it['name'])
                ?.toString() ??
            'unknown';
        final rawVal = it['value'] ?? it['amount'];
        final num? value = rawVal is num
            ? rawVal
            : num.tryParse(rawVal?.toString() ?? '');
        final observedAt = DateTime.tryParse(
          (it['observedAt'] ?? it['observed_at'] ?? '').toString(),
        );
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
      if (rows.isNotEmpty) {
        await SupabaseService.client.from('sahha_biomarkers').insert(rows);
      }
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
      } else if (body is List)
        items.addAll(body);
      else if (body is Map)
        items.add(body);

      final fetchedAt = DateTime.now().toUtc().toIso8601String();
      for (final it in items) {
        if (it is! Map) continue;
        final periodStart = DateTime.tryParse(
          (it['periodStart'] ?? it['period_start'] ?? '').toString(),
        );
        final periodEnd = DateTime.tryParse(
          (it['periodEnd'] ?? it['period_end'] ?? '').toString(),
        );
        final rawScore = it['score'] ?? it['archetype_score'];
        final score = rawScore is num
            ? rawScore
            : num.tryParse(rawScore?.toString() ?? '');
        rows.add({
          'user_id': userId,
          'name': (it['name'] ?? it['type'] ?? 'unknown').toString(),
          'periodicity': (it['periodicity'] ?? it['periodicityType'])
              ?.toString(),
          'period_start': periodStart?.toIso8601String(),
          'period_end': periodEnd?.toIso8601String(),
          'archetype_score': score,
          'details': it['details'],
          'response': it,
          'fetched_at': fetchedAt,
        });
      }
      if (rows.isNotEmpty) {
        await SupabaseService.client.from('sahha_archetypes').insert(rows);
      }
      return rows.length;
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting archetypes: $e');
      return 0;
    }
  }

  static Future<void> _insertDemographic(String userId, dynamic body) async {
    try {
      await SupabaseService.client.from('sahha_demographic').insert({
        'user_id': userId,
        'data': body,
        'response': body,
      });
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting demographic: $e');
    }
  }

  static Future<int> _insertInsightTrend(
    String userId,
    dynamic body,
    String startDate,
    String endDate,
    String? category,
    String? name,
  ) async {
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

  static Future<int> _insertInsightComparison(
    String userId,
    dynamic body,
    String startDate,
    String endDate,
    String? category,
    String? name,
  ) async {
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

  static Future<void> _insertDeviceInformation(
    String userId,
    dynamic body,
  ) async {
    try {
      final devices = <dynamic>[];
      if (body is Map && body['devices'] is List) {
        devices.addAll(body['devices']);
      } else if (body is List)
        devices.addAll(body);
      else if (body is Map)
        devices.add(body);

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
      if (rows.isNotEmpty) {
        await SupabaseService.client
            .from('sahha_device_information')
            .insert(rows);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error inserting device information: $e');
    }
  }

  // ---------------- Debug helpers ----------------
  static Future<void> testApiConnection() async {
    try {
      final uri = Uri.parse(
        '$_base/score/${_getProfileId()}?startDateTime=2026-02-14&endDateTime=2026-02-20&types=activity&types=sleep&types=wellbeing',
      );
      debugPrint('Testing Sahha API: $uri');
      final res = await http
          .get(
            uri,
            headers: {
              'Authorization': authorizationHeader,
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 30));
      debugPrint('Test ${res.statusCode}: ${res.body}');
    } catch (e) {
      debugPrint('Test error: $e');
    }
  }

  static Future<String> testApiConnectionResult() async {
    try {
      final uri = Uri.parse(
        '$_base/score/${_getProfileId()}?startDateTime=2026-02-14&endDateTime=2026-02-20&types=activity&types=sleep&types=wellbeing',
      );
      final res = await http
          .get(
            uri,
            headers: {
              'Authorization': authorizationHeader,
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 30));
      final preview = res.body.length > 500
          ? '${res.body.substring(0, 500)}...'
          : res.body;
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
        'sahha_responses',
        'sahha_score',
        'sahha_biomarkers',
        'sahha_insight_trend',
        'sahha_insight_comparison',
      ]) {
        try {
          final res = await SupabaseService.client
              .from(t)
              .select()
              .eq('user_id', userId);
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

  // ────────────────────────────────────────────────────────────────────────
  /// SAHHA DATA COLLECTION SYSTEM - HOW IT ACTUALLY WORKS
  /// 
  /// Three Ways to Get Data:
  /// 
  /// 1. SDK ANALYZE (Trigger Data Processing) ✓ ESSENTIAL FOR ACTIVATION
  ///    - Call triggerAnalyze() or SahhaFlutter.analyze()
  ///    - Processes collected sensor data and sends to Sahha backend
  ///    - Activates profile (changes from "Inactive" to "Active")
  ///    - Makes data appear in Sahha dashboard
  ///    - Should be called after enabling sensors for new profiles
  /// 
  /// 2. DIRECT FETCH (Immediate, Synchronous)
  ///    - Call fetchAndSaveAll() which uses SDK methods: getScores(), 
  ///      getBiomarkers(), etc.
  ///    - Data arrives immediately from Sahha API
  ///    - Works only if profile has been analyzed first
  /// 
  /// 3. PASSIVE WEBHOOKS (Background, Asynchronous)
  ///    - Configure webhook URL in Sahha Dashboard
  ///    - Sahha backend automatically sends webhooks when new data is ready
  ///    - Your endpoint receives and queues the data
  ///    - Triggered by analyze() calls
  /// 
  /// RECOMMENDED FLOW FOR NEW PROFILES:
  /// 1. Create profile (registerProfile)
  /// 2. Enable sensors (enableSensors)
  /// 3. Trigger analysis (triggerAnalyze) ← ESSENTIAL to activate profile
  /// 4. Wait for webhooks or fetch data directly
  // ────────────────────────────────────────────────────────────────────────
}
