import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/app/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsRepository {
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      return await SupabaseService.getProfile().timeout(
        const Duration(seconds: 15),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching profile: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> upsertProfile(
    Map<String, dynamic> payload,
  ) async {
    // Adaptive column logic from provider
    final data = Map<String, dynamic>.from(payload);
    for (var i = 0; i < 5; i++) {
      try {
        return await SupabaseService.client
            .from('profiles')
            .upsert(data, onConflict: 'id')
            .select()
            .single()
            .timeout(const Duration(seconds: 20));
      } catch (e) {
        final msg = e.toString();
        final missingColumnMatch =
            RegExp(
              r"Could not find the '([a-zA-Z0-9_]+)' column",
            ).firstMatch(msg) ??
            RegExp(
              r'column "([a-zA-Z0-9_]+)" of relation "profiles"',
            ).firstMatch(msg);
        final missingColumn = missingColumnMatch?.group(1);
        if (missingColumn != null && data.containsKey(missingColumn)) {
          data.remove(missingColumn);
          continue;
        }
        rethrow;
      }
    }
    throw Exception('Failed to upsert profiles with adaptive schema');
  }

  Future<void> updateAuthMetadata(Map<String, dynamic> metadata) async {
    try {
      await SupabaseService.auth
          .updateUser(UserAttributes(data: metadata))
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to sync auth metadata: $e');
    }
  }

  Future<void> updateAuthEmail(String email) async {
    await SupabaseService.auth.updateUser(UserAttributes(email: email.trim()));
  }

  Future<void> updateAuthPassword(String password) async {
    await SupabaseService.auth.updateUser(
      UserAttributes(password: password.trim()),
    );
  }

  Future<AuthResponse> signInWithPassword(String email, String password) async {
    return await SupabaseService.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<bool> deleteAccount(String userId) async {
    try {
      String? accessToken;
      try {
        final refreshed = await SupabaseService.auth.refreshSession();
        accessToken = refreshed.session?.accessToken;
      } catch (_) {}

      accessToken ??= SupabaseService.auth.currentSession?.accessToken;

      if (accessToken == null || accessToken.isEmpty) return false;

      // Try invoke first
      try {
        final response = await SupabaseService.client.functions.invoke(
          'delete-account',
          body: {'user_id': userId},
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': AppConfig.supabaseAnonKey,
          },
        );

        if (response.status >= 200 && response.status < 300) {
          return true;
        }
      } catch (_) {}

      // Fallback to HTTP
      final fnUrl = Uri.parse(
        '${AppConfig.supabaseUrl}/functions/v1/delete-account',
      );
      final httpResp = await http.post(
        fnUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'apikey': AppConfig.supabaseAnonKey,
        },
        body: '{"user_id":"$userId"}',
      );

      return (httpResp.statusCode >= 200 && httpResp.statusCode < 300);
    } catch (e) {
      if (kDebugMode) debugPrint('Error deleting account: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    await SupabaseService.signOut();
  }
}
