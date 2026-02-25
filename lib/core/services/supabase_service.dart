import 'dart:math';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_routes.dart';

class SupabaseService {
  static SupabaseService? _instance;
  late final SupabaseClient _client;

  SupabaseService._();

  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  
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

  /// Lightweight reachability check for the Supabase host.
  /// Returns true when DNS resolves and an address is available.
  static Future<bool> isHostReachable({Duration timeout = const Duration(seconds: 5)}) async {
    const host = 'riecxbsnasrfsatbuvfb.supabase.co';
    try {
      final results = await InternetAddress.lookup(host).timeout(timeout);
      if (results.isNotEmpty) return true;
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('Supabase host lookup failed: $e');
      return false;
    }
  }

  
  static SupabaseClient get client => instance._client;

  
  static GoTrueClient get auth => client.auth;

  
  static SupabaseStorageClient get storage => client.storage;

  
  static User? get currentUser => auth.currentUser;

  
  static bool get isAuthenticated => currentUser != null;

  
  static String get authRedirectUrl {
    if (kIsWeb) {
      return '${Uri.base.origin}${AppRoutes.loginCallback}';
    }
    return 'afiawellness://login-callback';
  }

  
  static Future<void> signOut() async {
    await auth.signOut();
  }

  
  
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

  
  
  
  
  
  
  static Future<String?> getPublicUrlForPath(String? path) async {
    if (path == null) return null;
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;

    
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    try {
      final parts = trimmed.split('/');
      String bucket;
      String filePath;

      if (parts.length >= 2) {
        bucket = parts.first;
        filePath = parts.sublist(1).join('/');
      } else {
        bucket = 'avatars';
        filePath = trimmed;
      }

      final url = storage.from(bucket).getPublicUrl(filePath);
      
      return url.toString();
    } catch (e) {
      if (kDebugMode) debugPrint('getPublicUrlForPath error: $e');
      return null;
    }
  }

  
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
    String? age,
    String? weight,
  }) async {
    final row = <String, dynamic>{'id': id};
    if (fullName != null) row['full_name'] = fullName;
    if (email != null) row['email'] = email;
    if (avatarUrl != null) row['avatar_url'] = avatarUrl;
    if (phone != null) row['phone'] = phone;
    if (age != null) row['age'] = age;
    if (weight != null) row['weight'] = weight;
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

  
  
  static Future<Map<String, dynamic>?> ensureAfiaId() async {
    final u = currentUser;
    if (u == null) return null;

    try {
      if (kDebugMode) debugPrint('ensureAfiaId: starting for user ${u.id}');
      final profile = await getProfile();
      final current = profile?['afia_id']?.toString();
      if (current != null && current.trim().isNotEmpty) return profile;

      
      String make() {
        final rnd = Random.secure();
        final n = rnd.nextInt(900000) + 100000; 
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
          final conflict = exists.isNotEmpty;
          if (!conflict) {
            if (kDebugMode) debugPrint('ensureAfiaId: assigning $candidate to ${u.id}');
            try {
              // try upsert first (handles missing profile row)
              try {
                final upsertRes = await client.from('profiles').upsert({'id': u.id, 'afia_id': candidate}, onConflict: 'id').select().maybeSingle();
                if (kDebugMode) debugPrint('ensureAfiaId: upsertRes=$upsertRes');
              } catch (upsertErr) {
                if (kDebugMode) debugPrint('ensureAfiaId: upsert failed: $upsertErr');
              }

              // verify
              Map<String, dynamic>? updated = await getProfile();
              if (updated == null || (updated['afia_id'] == null || updated['afia_id'].toString().trim().isEmpty)) {
                // try insert (if row missing)
                try {
                  final insertRes = await client.from('profiles').insert({'id': u.id, 'afia_id': candidate}).select().maybeSingle();
                  if (kDebugMode) debugPrint('ensureAfiaId: insertRes=$insertRes');
                } catch (insErr) {
                  if (kDebugMode) debugPrint('ensureAfiaId: insert failed: $insErr');
                  try {
                    final updRes = await client.from('profiles').update({'afia_id': candidate}).eq('id', u.id).select().maybeSingle();
                    if (kDebugMode) debugPrint('ensureAfiaId: updateRes=$updRes');
                  } catch (updErr) {
                    if (kDebugMode) debugPrint('ensureAfiaId: update failed: $updErr');
                  }
                }
                // final verify
                try {
                  updated = await getProfile();
                } catch (_) {}
              }

              if (kDebugMode) debugPrint('ensureAfiaId: final profile after attempts: $updated');
              if (updated != null && updated['afia_id'] != null && updated['afia_id'].toString().trim().isNotEmpty) return updated;
            } catch (e) {
              if (kDebugMode) debugPrint('ensureAfiaId: assignment failed: $e');
            }
          }
        } catch (e) {
          if (kDebugMode) debugPrint('Afia ID ensure attempt failed: $e');
          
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