import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_routes.dart';

/// Supabase service singleton
class SupabaseService {
  static SupabaseService? _instance;
  late final SupabaseClient _client;

  SupabaseService._();

  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  /// Initialize Supabase
  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://riecxbsnasrfsatbuvfb.supabase.co',
      anonKey: 'sb_publishable_tlyOD4UODMIkYXEa36r_jQ_C4421E7i',
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
      debug: kDebugMode,
    );

    instance._client = Supabase.instance.client;

    auth.onAuthStateChange.listen((data) {
      if (kDebugMode) {
        debugPrint('Auth event: ${data.event}, user=${data.session?.user.email}');
      }
    });
  }

  /// Get Supabase client
  static SupabaseClient get client => instance._client;

  /// Get auth client
  static GoTrueClient get auth => client.auth;

  /// Get storage client
  static SupabaseStorageClient get storage => client.storage;

  /// Get current user
  static User? get currentUser => auth.currentUser;

  /// Check if user is authenticated
  static bool get isAuthenticated => currentUser != null;

  /// Redirect URL used for OAuth/email verification/password recovery
  static String get authRedirectUrl {
    if (kIsWeb) {
      return '${Uri.base.origin}${AppRoutes.loginCallback}';
    }
    return 'afiawellness://login-callback';
  }

  /// Sign out
  static Future<void> signOut() async {
    await auth.signOut();
  }

  /// Fetch the profile row for the current user.
  /// FIX: Removed unreachable `return null` after `return res`.
  static Future<Map<String, dynamic>?> getProfile() async {
    final u = currentUser;
    if (u == null) return null;

    try {
      final res = await client
          .from('profiles')
          .select()
          .eq('id', u.id)
          .single();
      return res;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to fetch profile: $e');
      return null;
    }
  }

  /// Upsert profile row in 'profiles' table.
  static Future<void> upsertProfile({
    required String id,
    String? fullName,
    String? email,
    String? avatarUrl,
    bool? biometricEnabled,
    String? biometricDeviceId,
    bool? termsAgreed,
    String? termsAgreedAt,
    String? phone,
  }) async {
    final row = <String, dynamic>{'id': id};

    if (fullName != null) row['full_name'] = fullName;
    if (email != null) row['email'] = email;
    if (avatarUrl != null) row['avatar_url'] = avatarUrl;
    if (phone != null) row['phone'] = phone;
    if (biometricEnabled != null) row['biometric_enabled'] = biometricEnabled;
    if (biometricDeviceId != null) row['biometric_device_id'] = biometricDeviceId;
    if (termsAgreed != null) row['terms_agreed'] = termsAgreed;
    if (termsAgreedAt != null) row['terms_agreed_at'] = termsAgreedAt;

    try {
      await client.from('profiles').upsert(row, onConflict: 'id');
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to upsert profile: $e');
    }
  }

  /// Convenience to save biometric preference for current user
  static Future<void> saveBiometricPreference({
    required bool enabled,
    String? biometricDeviceId,
  }) async {
    final u = currentUser;
    if (u == null) return;

    await upsertProfile(
      id: u.id,
      email: u.email,
      biometricEnabled: enabled,
      biometricDeviceId: biometricDeviceId,
    );
  }

  /// Ensure the current user's profile has a unique Afia ID. If missing,
  /// generate one and persist it, then return the updated profile row.
  static Future<Map<String, dynamic>?> ensureAfiaId() async {
    final u = currentUser;
    if (u == null) return null;

    try {
      if (kDebugMode) debugPrint('ensureAfiaId: starting for user ${u.id}');
      final profile = await getProfile();
      final current = profile?['afia_id']?.toString();
      if (current != null && current.trim().isNotEmpty) return profile;

      // generate candidate AFIA-<6digits>
      String make() {
        final rnd = Random.secure();
        final n = rnd.nextInt(900000) + 100000; // 100000-999999
        return 'AFIA-$n';
      }

      var tries = 0;
      while (tries < 8) {
        final candidate = make();
        if (kDebugMode) debugPrint('ensureAfiaId: trying candidate $candidate');
        try {
          final exists = await client
              .from('profiles')
              .select('id')
              .eq('afia_id', candidate)
              .limit(1);
          final conflict = exists is List && exists.isNotEmpty;
          if (!conflict) {
            if (kDebugMode) debugPrint('ensureAfiaId: assigning $candidate to ${u.id}');
            await client.from('profiles').update({'afia_id': candidate}).eq('id', u.id);
            final updated = await getProfile();
            if (kDebugMode) debugPrint('ensureAfiaId: assigned, updated profile: $updated');
            return updated;
          }
        } catch (e) {
          if (kDebugMode) debugPrint('Afia ID ensure attempt failed: $e');
          // If column doesn't exist (SQL error 42703) create a local fallback
          try {
            if (e is PostgrestException && e.code == '42703') {
              if (kDebugMode) debugPrint('ensureAfiaId: profiles.afia_id column missing — saving local Afia ID');
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('local_afia_${u.id}', candidate);
              return {'local_afia_id': candidate};
            }
          } catch (inner) {
            if (kDebugMode) debugPrint('ensureAfiaId: failed to save local Afia ID: $inner');
          }
        }
        tries++;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('ensureAfiaId error: $e');
    }
    return await getProfile();
  }
}