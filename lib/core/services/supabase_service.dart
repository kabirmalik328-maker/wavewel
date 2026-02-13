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
        authFlowType: AuthFlowType.pkce, // ✅ recommended for mobile OAuth
      ),
      debug: kDebugMode,
    );

    instance._client = Supabase.instance.client;

    // Optional logging
    auth.onAuthStateChange.listen((data) {
      if (kDebugMode) {
        debugPrint(
          'Auth event: ${data.event}, user=${data.session?.user.email}',
        );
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

  /// ✅ Redirect URL used for:
  /// - Google/Apple OAuth callback
  /// - Email verification link redirect
  /// - Forgot password recovery redirect
  static String get authRedirectUrl {
    if (kIsWeb) {
      return '${Uri.base.origin}${AppRoutes.loginCallback}';
    }
    return 'afiawellness:///login-callback';
  }

  /// Sign out
  static Future<void> signOut() async {
    await auth.signOut();
  }

  /// Upsert profile row in 'profiles' table.
  /// Expects a `profiles` table with primary key `id` (user id).
  static Future<void> upsertProfile({
    required String id,
    String? fullName,
    String? email,
    String? avatarUrl,
    bool? biometricEnabled,
  }) async {
    final row = <String, dynamic>{'id': id};
    if (fullName != null) row['full_name'] = fullName;
    if (email != null) row['email'] = email;
    if (avatarUrl != null) row['avatar_url'] = avatarUrl;
    if (biometricEnabled != null) row['biometric_enabled'] = biometricEnabled;

    try {
      await client.from('profiles').upsert(row);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to upsert profile: $e');
    }
  }

  /// Convenience to save biometric preference for current user
  static Future<void> saveBiometricPreference(bool enabled) async {
    final u = currentUser;
    if (u == null) return;
    await upsertProfile(id: u.id, biometricEnabled: enabled, email: u.email);
  }
}
