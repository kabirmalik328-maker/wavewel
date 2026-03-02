import 'dart:math';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:afiawellness/core/config/backend_config.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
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

  static Future<Map<String, dynamic>?> ensureSahhaProfile() async {
    final u = currentUser;
    if (u == null) return null;

    String? extId;
    try {
      final profile = await getProfile();
      final current = profile?['sahha_profile_id']?.toString();
      if (current != null && current.trim().isNotEmpty) return profile;

      // assign to outer extId variable (do not redeclare)
      try {
        final profileWithAfia = await ensureAfiaId();
        final afia = profileWithAfia?['afia_id']?.toString() ?? profileWithAfia?['local_afia_id']?.toString();
        if (afia != null && afia.trim().isNotEmpty) {
          extId = afia;
        } else {
          // Use SampleProfile-<uuid4> format to match requested pattern
          extId = 'SampleProfile-${_uuidV4()}';
        }
      } catch (_) {
        extId = 'SampleProfile-${_uuidV4()}';
      }

      try {
        // Try server-side registration first
        // Persist the chosen external id immediately (best-effort). This
        // ensures every user has a unique `sahha_profile_id` even if the
        // server or Sahha account registration fails. If RLS prevents client
        // upserts, see server/supabase_policies.sql to add policies.
        try {
          await upsertProfile(id: u.id, sahhaProfileId: extId);
          SahhaService.sahhaProfileId = extId;
          if (kDebugMode) debugPrint('ensureSahhaProfile: immediate upsert of sahha_profile_id=$extId');
        } catch (e) {
          if (kDebugMode) debugPrint('ensureSahhaProfile: immediate upsert failed: $e');
        }

        final uri = Uri.parse('$sahhaBackendBase/sahha/register');
        final resp = await http
            .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'externalId': extId, 'userId': u.id}),
        )
            .timeout(const Duration(seconds: 15));

          if (resp.statusCode == 200 || resp.statusCode == 201) {
          final decoded = json.decode(resp.body) as Map<String, dynamic>;
          final profileToken = decoded['profileToken'] as String?;
          final refreshToken = decoded['refreshToken'] as String?;

          await upsertProfile(
            id: u.id,
            sahhaProfileId: extId,
            sahhaProfileToken: profileToken,
            sahhaRefreshToken: refreshToken,
          );

          // verify persistence and retry once if necessary
          try {
            var stored = await getProfile();
            if (stored == null || (stored['sahha_profile_id'] == null || stored['sahha_profile_id'].toString().trim().isEmpty)) {
              if (kDebugMode) debugPrint('ensureSahhaProfile: verifying upsert failed, retrying once');
              await upsertProfile(
                id: u.id,
                sahhaProfileId: extId,
                sahhaProfileToken: profileToken,
                sahhaRefreshToken: refreshToken,
              );
              stored = await getProfile();
            }

            // fallback: save tokens locally for debugging if DB didn't persist
            if (stored == null || (stored['sahha_profile_id'] == null || stored['sahha_profile_id'].toString().trim().isEmpty)) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('sahha_profile_token_${u.id}', profileToken ?? '');
              await prefs.setString('sahha_refresh_token_${u.id}', refreshToken ?? '');
              if (kDebugMode) debugPrint('ensureSahhaProfile: saved sahha tokens locally for user ${u.id}');
            }
          } catch (e) {
            if (kDebugMode) debugPrint('ensureSahhaProfile: verification error: $e');
          }

          if (profileToken != null && refreshToken != null) {
            await SahhaService.authenticateToken(profileToken: profileToken, refreshToken: refreshToken);
            // After successful authentication, fetch recent Sahha data (last 7 days)
            try {
              final end = DateTime.now();
              final start = end.subtract(const Duration(days: 6));
              String fmt(DateTime dt) =>
                  '${dt.year.toString().padLeft(4, '0')}-'
                  '${dt.month.toString().padLeft(2, '0')}-'
                  '${dt.day.toString().padLeft(2, '0')}';
              await SahhaService.fetchAndSaveAll(
                profileId: extId,
                startDate: fmt(start),
                endDate: fmt(end),
              );
            } catch (e) {
              if (kDebugMode) debugPrint('Post-register fetch failed: $e');
            }
          }

          SahhaService.sahhaProfileId = extId;
        } else {
          // backend returned non-success; fall back to direct Sahha API (sandbox only)
          if (kDebugMode) debugPrint('Backend returned ${resp.statusCode}, falling back to direct Sahha API');
          final direct = await SahhaService.registerProfile(externalId: extId);
          final profileToken = direct['profileToken']?.toString();
          final refreshToken = direct['refreshToken']?.toString();
          await upsertProfile(
            id: u.id,
            sahhaProfileId: extId,
            sahhaProfileToken: profileToken,
            sahhaRefreshToken: refreshToken,
          );

          // verify and fallback to local storage as above
          try {
            var stored = await getProfile();
            if (stored == null || (stored['sahha_profile_id'] == null || stored['sahha_profile_id'].toString().trim().isEmpty)) {
              if (kDebugMode) debugPrint('ensureSahhaProfile: direct register upsert not persisted, saving tokens locally');
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('sahha_profile_token_${u.id}', profileToken ?? '');
              await prefs.setString('sahha_refresh_token_${u.id}', refreshToken ?? '');
            }
          } catch (e) {
            if (kDebugMode) debugPrint('ensureSahhaProfile verification error after direct register: $e');
          }

          if (profileToken != null && refreshToken != null) {
            await SahhaService.authenticateToken(profileToken: profileToken, refreshToken: refreshToken);
            try {
              final end = DateTime.now();
              final start = end.subtract(const Duration(days: 6));
              String fmt(DateTime dt) =>
                  '${dt.year.toString().padLeft(4, '0')}-'
                  '${dt.month.toString().padLeft(2, '0')}-'
                  '${dt.day.toString().padLeft(2, '0')}';
              await SahhaService.fetchAndSaveAll(
                profileId: extId,
                startDate: fmt(start),
                endDate: fmt(end),
              );
            } catch (e) {
              if (kDebugMode) debugPrint('Post-register fetch failed: $e');
            }
          }
          SahhaService.sahhaProfileId = extId;
        }
      } catch (e) {
        // Try direct Sahha API (sandbox) as a fallback if server is unreachable
        try {
          if (kDebugMode) debugPrint('Backend call failed, trying direct Sahha API: $e');
          final direct = await SahhaService.registerProfile(externalId: extId);
          final profileToken = direct['profileToken']?.toString();
          final refreshToken = direct['refreshToken']?.toString();
          await upsertProfile(
            id: u.id,
            sahhaProfileId: extId,
            sahhaProfileToken: profileToken,
            sahhaRefreshToken: refreshToken,
          );
          if (profileToken != null && refreshToken != null) {
            await SahhaService.authenticateToken(profileToken: profileToken, refreshToken: refreshToken);
          }
          SahhaService.sahhaProfileId = extId;
        } catch (e2) {
          if (kDebugMode) debugPrint('ensureSahhaProfile failed (direct API): $e2');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('ensureSahhaProfile error: $e');
    }

    // Final fallback: ensure we at least persist a unique sahha_profile_id
    try {
      final stored = await getProfile();
      final storedId = stored?['sahha_profile_id']?.toString();
      if ((storedId == null || storedId.trim().isEmpty) && extId != null) {
        if (kDebugMode) debugPrint('ensureSahhaProfile: final fallback upsert of sahha_profile_id=$extId for user ${u.id}');
        try {
          await upsertProfile(id: u.id, sahhaProfileId: extId);
        } catch (up) {
          if (kDebugMode) debugPrint('ensureSahhaProfile: final upsert failed: $up');
        }
        SahhaService.sahhaProfileId = extId;
      }
    } catch (finalErr) {
      if (kDebugMode) debugPrint('ensureSahhaProfile final fallback error: $finalErr');
    }

    return await getProfile();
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
        debugPrint(
          'Auth event: ${data.event}, user=${data.session?.user.email}',
        );
      }
    });
  }

  /// Lightweight reachability check for the Supabase host.
  /// Returns true when DNS resolves and an address is available.
  static Future<bool> isHostReachable({
    Duration timeout = const Duration(seconds: 5),
  }) async {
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
    String? sahhaProfileId,
    String? sahhaProfileToken,
    String? sahhaRefreshToken,
  }) async {
    final row = <String, dynamic>{'id': id};
    if (fullName != null) row['full_name'] = fullName;
    if (email != null) row['email'] = email;
    if (avatarUrl != null) row['avatar_url'] = avatarUrl;
    if (phone != null) row['phone'] = phone;
    if (age != null) row['age'] = age;
    if (weight != null) row['weight'] = weight;
    if (biometricEnabled != null) row['biometric_enabled'] = biometricEnabled;
    if (biometricDeviceId != null) {
      row['biometric_device_id'] = biometricDeviceId;
    }
    if (termsAgreed != null) row['terms_agreed'] = termsAgreed;
    if (termsAgreedAt != null) row['terms_agreed_at'] = termsAgreedAt;
    if (sahhaProfileId != null) row['sahha_profile_id'] = sahhaProfileId;
    if (sahhaProfileToken != null) row['sahha_profile_token'] = sahhaProfileToken;
    if (sahhaRefreshToken != null) row['sahha_refresh_token'] = sahhaRefreshToken;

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
            if (kDebugMode) {
              debugPrint('ensureAfiaId: assigning $candidate to ${u.id}');
            }
            try {
              // try upsert first (handles missing profile row)
              try {
                final upsertRes = await client
                    .from('profiles')
                    .upsert({
                      'id': u.id,
                      'afia_id': candidate,
                    }, onConflict: 'id')
                    .select()
                    .maybeSingle();
                if (kDebugMode) {
                  debugPrint('ensureAfiaId: upsertRes=$upsertRes');
                }
              } catch (upsertErr) {
                if (kDebugMode) {
                  debugPrint('ensureAfiaId: upsert failed: $upsertErr');
                }
              }

              // verify
              Map<String, dynamic>? updated = await getProfile();
              if (updated == null ||
                  (updated['afia_id'] == null ||
                      updated['afia_id'].toString().trim().isEmpty)) {
                // try insert (if row missing)
                try {
                  final insertRes = await client
                      .from('profiles')
                      .insert({'id': u.id, 'afia_id': candidate})
                      .select()
                      .maybeSingle();
                  if (kDebugMode) {
                    debugPrint('ensureAfiaId: insertRes=$insertRes');
                  }
                } catch (insErr) {
                  if (kDebugMode) {
                    debugPrint('ensureAfiaId: insert failed: $insErr');
                  }
                  try {
                    final updRes = await client
                        .from('profiles')
                        .update({'afia_id': candidate})
                        .eq('id', u.id)
                        .select()
                        .maybeSingle();
                    if (kDebugMode) {
                      debugPrint('ensureAfiaId: updateRes=$updRes');
                    }
                  } catch (updErr) {
                    if (kDebugMode) {
                      debugPrint('ensureAfiaId: update failed: $updErr');
                    }
                  }
                }
                // final verify
                try {
                  updated = await getProfile();
                } catch (_) {}
              }

              if (kDebugMode) {
                debugPrint(
                  'ensureAfiaId: final profile after attempts: $updated',
                );
              }
              if (updated != null &&
                  updated['afia_id'] != null &&
                  updated['afia_id'].toString().trim().isNotEmpty) {
                return updated;
              }
            } catch (e) {
              if (kDebugMode) debugPrint('ensureAfiaId: assignment failed: $e');
            }
          }
        } catch (e) {
          if (kDebugMode) debugPrint('Afia ID ensure attempt failed: $e');

          try {
            if (e is PostgrestException && e.code == '42703') {
              if (kDebugMode) {
                debugPrint(
                  'ensureAfiaId: profiles.afia_id column missing — saving local Afia ID',
                );
              }
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('local_afia_${u.id}', candidate);
              return {'local_afia_id': candidate};
            }
          } catch (inner) {
            if (kDebugMode) {
              debugPrint('ensureAfiaId: failed to save local Afia ID: $inner');
            }
          }
        }
        tries++;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('ensureAfiaId error: $e');
    }
    return await getProfile();
  }

  // Simple UUID v4 generator (no external package) using Random.secure().
  static String _uuidV4() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(16, (_) => rnd.nextInt(256));
    // set version and variant
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant
    String toHex(int b) => b.toRadixString(16).padLeft(2, '0');
    final parts = [
      bytes.sublist(0, 4).map(toHex).join(),
      bytes.sublist(4, 6).map(toHex).join(),
      bytes.sublist(6, 8).map(toHex).join(),
      bytes.sublist(8, 10).map(toHex).join(),
      bytes.sublist(10, 16).map(toHex).join(),
    ];
    return parts.join('-');
  }
}
