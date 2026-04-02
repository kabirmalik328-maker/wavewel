import 'dart:math';
import 'dart:convert';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SahhaProfileManager {
  static const String _sahhaBaseUrl = 'https://sandbox-api.sahha.ai';

  static const String _accountToken =
      'account eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'
      '.eyJodHRwczovL2FwaS5zYWhyYS5haS9jbGFpbXMvYWNjb3VudElkIjoiMTVkZjA0NzYtNGNhZC00MWJiLWExYzAtMTE3Mzg0ZGFlNGJlIiwiaHR0cHM6Ly9hcGkuc2FoaGEuYWkvY2xhaW1zL2FkbWluIjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9hY2NvdW50IjoiVHJ1ZSIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9zYWhoYUFwaVNjb3BlIjoic2FuZGJveCIsImh0dHBzOi8vYXBpLnNhaGhhLmFpL2NsYWltcy9yZWdpb24iOiJVUyIsImV4cCI6MTc3MzkwODIyNCwiaXNzIjoiaHR0cHM6Ly9zYWhoYS1wcm9kdWN0aW9uLmF1LmF1dGgwLmNvbS8iLCJhdWQiOiJodHRwczovL3NhaGhhLXByb2R1Y3Rpb24uYXUuYXV0aDAuY29tL2FwaS92Mi8ifQ'
      '.ifrlGlFSgCUTUla_xaG60mXd8-WiHSRUvTLdrtDPjr8';

  static Future<String?> ensureProfile({
    required String userId,
    required dynamic supabase,
  }) async {
    try {
      final existing = await _getStoredProfileId(
        userId: userId,
        supabase: supabase,
      );
      if (existing != null && existing.isNotEmpty) {
        if (kDebugMode) debugPrint('âœ… SahhaProfile already exists: $existing');
        SahhaDataService.sahhaProfileId = existing;
        return existing;
      }

      final externalId = _generateExternalId(userId);
      if (kDebugMode) debugPrint('ðŸ†• Generated Sahha externalId: $externalId');

      final tokens = await _registerOnSahha(externalId);
      if (tokens == null) {
        if (kDebugMode) debugPrint('âŒ Sahha registration failed');
        return null;
      }

      final profileToken = tokens['profileToken']!;
      final refreshToken = tokens['refreshToken']!;

      await _saveToSupabase(
        userId: userId,
        externalId: externalId,
        profileToken: profileToken,
        refreshToken: refreshToken,
        supabase: supabase,
      );

      await _saveLocally(
        userId: userId,
        externalId: externalId,
        profileToken: profileToken,
        refreshToken: refreshToken,
      );

      try {
        await SahhaFlutter.authenticateToken(
          profileToken: profileToken,
          refreshToken: refreshToken,
        );
        if (kDebugMode) debugPrint('âœ… Sahha SDK authenticated');
      } catch (e) {
        if (kDebugMode) debugPrint('âš ï¸ SDK auth failed (non-fatal): $e');
      }

      SahhaDataService.sahhaProfileId = externalId;

      if (kDebugMode) debugPrint('âœ… Sahha profile ready: $externalId');
      return externalId;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ SahhaProfileManager.ensureProfile error: $e');
        debugPrintStack(stackTrace: st);
      }
      return null;
    }
  }

  static Future<Map<String, String?>> getLocalTokens(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'externalId': prefs.getString('sahha_ext_$userId'),
      'profileToken': prefs.getString('sahha_pt_$userId'),
      'refreshToken': prefs.getString('sahha_rt_$userId'),
    };
  }

  static String _generateExternalId(String userId) {
    final shortId = userId.replaceAll('-', '').substring(0, 8);
    return '${shortId}_${_uuidV4()}';
  }

  static String _uuidV4() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    return [
      bytes.sublist(0, 4).map(hex).join(),
      bytes.sublist(4, 6).map(hex).join(),
      bytes.sublist(6, 8).map(hex).join(),
      bytes.sublist(8, 10).map(hex).join(),
      bytes.sublist(10).map(hex).join(),
    ].join('-');
  }

  static Future<String?> _getStoredProfileId({
    required String userId,
    required dynamic supabase,
  }) async {
    try {
      final row = await supabase
          .from('profiles')
          .select('sahha_profile_id')
          .eq('id', userId)
          .maybeSingle();
      final id = row?['sahha_profile_id']?.toString();
      return (id != null && id.trim().isNotEmpty) ? id.trim() : null;
    } catch (e) {
      if (kDebugMode) debugPrint('_getStoredProfileId error: $e');
      return null;
    }
  }

  static Future<Map<String, String>?> _registerOnSahha(
    String externalId,
  ) async {
    final uri = Uri.parse('$_sahhaBaseUrl/api/v1/oauth/profile/register');
    try {
      final res = await http
          .post(
            uri,
            headers: {
              'Authorization': _accountToken,
              'Content-Type': 'application/json',
            },
            body: json.encode({'externalId': externalId}),
          )
          .timeout(const Duration(seconds: 20));

      if (kDebugMode) debugPrint('Sahha register: ${res.statusCode}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = json.decode(res.body) as Map;
        final pt = body['profileToken']?.toString();
        final rt = body['refreshToken']?.toString();
        if (pt != null) {
          return {'profileToken': pt, 'refreshToken': rt ?? ''};
        }
      }

      if (res.statusCode == 400) {
        if (kDebugMode) debugPrint('ExternalId exists, fetching token...');
        return await _getTokenForExisting(externalId);
      }

      if (kDebugMode) debugPrint('Sahha register body: ${res.body}');
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('_registerOnSahha error: $e');
      return null;
    }
  }

  static Future<Map<String, String>?> _getTokenForExisting(
    String externalId,
  ) async {
    final uri = Uri.parse('$_sahhaBaseUrl/api/v1/oauth/profile/token');
    try {
      final res = await http
          .post(
            uri,
            headers: {
              'Authorization': _accountToken,
              'Content-Type': 'application/json',
            },
            body: json.encode({
              'externalId': externalId,
              'readOnly': false,
              'lifetime': 86400,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map;
        return {
          'profileToken': body['profileToken']?.toString() ?? '',
          'refreshToken': body['refreshToken']?.toString() ?? '',
        };
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('_getTokenForExisting error: $e');
      return null;
    }
  }

  static Future<void> _saveToSupabase({
    required String userId,
    required String externalId,
    required String profileToken,
    required String refreshToken,
    required dynamic supabase,
  }) async {
    try {
      await supabase.from('profiles').upsert({
        'id': userId,
        'sahha_profile_id': externalId,
        'sahha_profile_token': profileToken,
        'sahha_refresh_token': refreshToken,
      }, onConflict: 'id');
      if (kDebugMode) debugPrint('âœ… Saved to Supabase profiles');
    } catch (e) {
      if (kDebugMode) debugPrint('_saveToSupabase error (non-fatal): $e');
    }
  }

  static Future<void> _saveLocally({
    required String userId,
    required String externalId,
    required String profileToken,
    required String refreshToken,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sahha_ext_$userId', externalId);
      await prefs.setString('sahha_pt_$userId', profileToken);
      await prefs.setString('sahha_rt_$userId', refreshToken);
    } catch (e) {
      if (kDebugMode) debugPrint('_saveLocally error: $e');
    }
  }
}
