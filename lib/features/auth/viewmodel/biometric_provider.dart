import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BiometricProvider extends ChangeNotifier {
  StreamSubscription<AuthState>? _authSubscription;
  static const _keyEnabled = 'biometric_enabled';
  static const _keyExplicitlyEnabled = 'biometric_explicitly_enabled';
  static const _keyPersistedSession = 'biometric_persisted_session';
  static const _keySavedEmail = 'biometric_saved_email';
  static const _keySavedAccess = 'biometric_saved_access_token';
  static const _keySavedRefresh = 'biometric_saved_refresh_token';
  static const _keyDeviceId = 'biometric_device_id';
  static const _keyEnabledEmail = 'biometric_enabled_email';

  // Legacy keys (used by earlier versions and by auth repository clearTokens)
  static const _legacyKeySavedEmail = 'saved_email';
  static const _legacyKeySavedAccess = 'saved_access_token';
  static const _legacyKeySavedRefresh = 'saved_refresh_token';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _enabled = false;
  bool _isLoading = false;
  bool _hasStoredCredentials = false;

  bool get enabled => _enabled;
  bool get isLoading => _isLoading;
  bool get hasStoredCredentials => _hasStoredCredentials;

  BiometricProvider() {
    _load();
    _authSubscription = SupabaseService.auth.onAuthStateChange.listen((data) async {
      if ((data.event == AuthChangeEvent.tokenRefreshed || data.event == AuthChangeEvent.signedIn) && data.session != null) {
        if (_enabled) {
          final user = data.session!.user;
          final email = _resolveEmail() ?? user.email ?? user.userMetadata?['email'] ?? '';
          if (email.isNotEmpty) {
            await saveCredentials(
              email: email,
              accessToken: data.session!.accessToken,
              refreshToken: data.session!.refreshToken,
            );
          }
        }
      }
      await _load();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final v = await _storage.read(key: _keyEnabled);
    final storedFlag = v == 'true';
    final explicitValue = await _storage.read(key: _keyExplicitlyEnabled);
    final explicitFlag = explicitValue == 'true';
    final savedEmail = await getSavedEmail();
    final hasCredentials = await hasSavedCredentials();
    final currentEmail = _resolveEmail();

    // Biometrics must stay off until the user explicitly enables them from the
    // in-app menu. Stored credentials alone should never turn the feature on.
    _enabled = storedFlag && explicitFlag;
    if (_enabled && currentEmail != null && savedEmail != null &&
        savedEmail != currentEmail) {
      if (kDebugMode) {
        debugPrint(
          'BIOMETRIC: enabled user mismatch, disabling biometric for current user ($currentEmail != $savedEmail)',
        );
      }
      _enabled = false;
    }
    _hasStoredCredentials = hasCredentials;

    if (kDebugMode) {
      debugPrint(
        'BiometricProvider loaded: enabled=$_enabled, hasCredentials=$_hasStoredCredentials (storedFlag=$storedFlag, explicitFlag=$explicitFlag, savedEmail=$savedEmail)',
      );
    }
    notifyListeners();
  }

  /// Refreshes provider state by re-reading stored flags and credentials.
  Future<void> reload() async {
    await _load();
  }

  void setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  String _randomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final r = Random.secure();
    return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
  }

  Future<String> _ensureDeviceId() async {
    final existing = await _storage.read(key: _keyDeviceId);
    if (existing != null && existing.trim().isNotEmpty) return existing.trim();
    final id = '${DateTime.now().millisecondsSinceEpoch}-${_randomString(16)}';
    await _storage.write(key: _keyDeviceId, value: id);
    return id;
  }

  Future<String?> getDeviceId() async {
    final v = await _storage.read(key: _keyDeviceId);
    if (v == null || v.trim().isEmpty) return null;
    return v.trim();
  }

  Future<String?> getEnabledEmail() async {
    final v = await _storage.read(key: _keyEnabledEmail);
    if (v == null || v.trim().isEmpty) return null;
    return v.trim().toLowerCase();
  }

  String? _normalizeEmail(String? value) {
    if (value == null) return null;
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    return normalized;
  }

  String? _emailFromMetadata(Map<String, dynamic>? metadata) {
    final candidate = metadata?['email'];
    if (candidate == null) return null;
    return _normalizeEmail(candidate.toString());
  }

  String? _resolveEmail([String? preferred]) {
    final explicit = _normalizeEmail(preferred);
    if (explicit != null) return explicit;

    final currentUser = SupabaseService.currentUser;
    final userEmail = _normalizeEmail(currentUser?.email);
    if (userEmail != null) return userEmail;

    final metadataEmail = _emailFromMetadata(currentUser?.userMetadata);
    if (metadataEmail != null) return metadataEmail;

    final sessionUser = SupabaseService.auth.currentSession?.user;
    final sessionEmail = _normalizeEmail(sessionUser?.email);
    if (sessionEmail != null) return sessionEmail;

    final sessionMetadataEmail = _emailFromMetadata(sessionUser?.userMetadata);
    if (sessionMetadataEmail != null) return sessionMetadataEmail;

    return null;
  }

  bool isValidToken(String? token) {
    if (token == null || token.trim().isEmpty) return false;
    return token.trim().length >= 20;
  }

  bool _isJwt(String token) => token.split('.').length == 3;

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();

    await _storage.write(key: _keyEnabled, value: value ? 'true' : 'false');
    await _storage.write(
      key: _keyExplicitlyEnabled,
      value: value ? 'true' : 'false',
    );

    if (!value) {
      await _storage.delete(key: _keyEnabledEmail);
      await clearSavedCredentials();
    }

    final user = SupabaseService.currentUser;
    if (user == null) {
      if (kDebugMode) {
        debugPrint('BIOMETRIC: setEnabled called but user is null');
      }
      return;
    }

    try {
      String? deviceId;
      if (value) {
        deviceId = await _ensureDeviceId();
        final normalizedEmail = _resolveEmail(user.email);
        if (normalizedEmail != null) {
          await _storage.write(key: _keyEnabledEmail, value: normalizedEmail);
        }
      }

      await SupabaseService.upsertProfile(
        id: user.id,
        email: user.email,
        biometricEnabled: value,
        biometricDeviceId: value ? deviceId : null,
      );

      // If user enabled biometrics, persist current session credentials immediately
      // so biometric login works after sign-out/sign-in.
      if (value) {
        final session = SupabaseService.auth.currentSession;
        await saveCredentials(
          email: _resolveEmail(user.email) ?? '',
          accessToken: session?.accessToken,
          refreshToken: session?.refreshToken,
        );
      }

      if (kDebugMode) {
        debugPrint('BIOMETRIC: saved to DB enabled=$value deviceId=$deviceId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('BIOMETRIC: Failed to save preference to DB: $e');
      }
    }
  }

  Future<void> saveCredentials({
    required String email,
    String? accessToken,
    String? refreshToken,
  }) async {
    final resolvedEmail = _resolveEmail(email);

    if (kDebugMode) {
      debugPrint('=== Saving biometric credentials ===');
      debugPrint('Email: ${resolvedEmail ?? 'null'}');
      debugPrint('RefreshToken length: ${refreshToken?.length ?? 'null'}');
      debugPrint('AccessToken  length: ${accessToken?.length ?? 'null'}');
    }

    final rt = refreshToken?.trim();
    final at = accessToken?.trim();

    String? tokenToSave;
    if (rt != null && rt.length >= 20 && !_isJwt(rt)) {
      tokenToSave = rt;
      if (kDebugMode) debugPrint('Using real refreshToken');
    } else if (at != null && at.length >= 100) {
      tokenToSave = at;
      if (kDebugMode) debugPrint('Using accessToken (Google OAuth)');
    } else if (rt != null && rt.length >= 20) {
      tokenToSave = rt;
      if (kDebugMode) debugPrint('Using refreshToken as fallback');
    }

    // Persist the full Supabase session string so restoration can be reliable
    // across app restarts and sign-outs.
    final session = SupabaseService.auth.currentSession;
    final persisted = session != null ? jsonEncode(session.toJson()) : null;

    if (tokenToSave == null && (persisted == null || persisted.isEmpty)) {
      if (kDebugMode) {
        debugPrint('âš ï¸ No valid token or persisted session to save');
      }
      return;
    }

    if (persisted != null && persisted.isNotEmpty) {
      await _storage.write(key: _keyPersistedSession, value: persisted);
    }

    if (resolvedEmail != null) {
      await _storage.write(key: _keySavedEmail, value: resolvedEmail);
    }

    if (tokenToSave != null) {
      await _storage.write(key: _keySavedRefresh, value: tokenToSave);

      if (at != null && at.isNotEmpty) {
        await _storage.write(key: _keySavedAccess, value: at);
      } else {
        await _storage.delete(key: _keySavedAccess);
      }
    }

    _hasStoredCredentials = await hasSavedCredentials();
    notifyListeners();

    if (kDebugMode) {
      if (tokenToSave != null) {
        debugPrint('âœ… Credentials saved. Token length: ${tokenToSave.length}');
      }
      if (persisted != null) debugPrint('âœ… Persisted session saved');
    }
  }

  /// Save credentials if biometrics is enabled.
  /// This is a convenience method that wraps saveCredentials.
  Future<void> saveIfAvailable({
    required String email,
    String? accessToken,
    String? refreshToken,
  }) async {
    if (!_enabled) return;
    final normalizedEmail = email.trim().toLowerCase();
    final enabledEmail = await getEnabledEmail();

    if (enabledEmail != null &&
        enabledEmail.isNotEmpty &&
        enabledEmail != normalizedEmail) {
      if (kDebugMode) {
        debugPrint(
          'Skipping biometric credential save because $normalizedEmail is not the manually enabled account ($enabledEmail).',
        );
      }
      return;
    }

    await saveCredentials(
      email: email,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  Future<String?> getSavedEmail() async {
    var e = await _storage.read(key: _keySavedEmail);
    if (e == null || e.trim().isEmpty) {
      // Migrate from legacy key if present.
      e = await _storage.read(key: _legacyKeySavedEmail);
    }
    if (e == null || e.trim().isEmpty) return null;
    return e.trim();
  }

  Future<String?> getSavedAccessToken() async {
    var t = await _storage.read(key: _keySavedAccess);
    if (t == null || t.trim().isEmpty) {
      // Migrate from legacy key if present.
      t = await _storage.read(key: _legacyKeySavedAccess);
    }
    if (t == null || t.trim().isEmpty) return null;
    return t.trim();
  }

  Future<String?> getSavedRefreshToken() async {
    var t = await _storage.read(key: _keySavedRefresh);
    if (t == null || t.trim().isEmpty) {
      // Migrate from legacy key if present.
      t = await _storage.read(key: _legacyKeySavedRefresh);
    }
    if (t == null || t.trim().isEmpty) return null;
    return t.trim();
  }

  Future<bool> validateStoredCredentials() async {
    final email = await getSavedEmail();
    final hasCredentials = await hasSavedCredentials();

    if (kDebugMode) {
      debugPrint('Validating stored credentials:');
      debugPrint('  - Email: ${email ?? 'null'}');
      debugPrint('  - Has credentials: $hasCredentials');
    }

    return hasCredentials;
  }

  Future<String?> getPersistedSessionString() async {
    final s = await _storage.read(key: _keyPersistedSession);
    if (s == null || s.trim().isEmpty) return null;
    return s.trim();
  }

  Future<bool> hasSavedCredentials() async {
    final persisted = await getPersistedSessionString();
    final accessToken = await getSavedAccessToken();
    final refreshToken = await getSavedRefreshToken();

    final hasValid =
        (persisted != null && persisted.isNotEmpty) ||
        (accessToken != null && accessToken.length >= 100) ||
        (refreshToken != null && refreshToken.length >= 20);

    if (kDebugMode) {
      debugPrint('hasSavedCredentials: $hasValid');
    }
    return hasValid;
  }

  Future<void> clearSavedCredentials() async {
    if (kDebugMode) debugPrint('Clearing all saved credentials');
    await _storage.delete(key: _keyPersistedSession);
    await _storage.delete(key: _keySavedEmail);
    await _storage.delete(key: _keySavedAccess);
    await _storage.delete(key: _keySavedRefresh);

    // Also clear legacy keys that may have been used in older versions.
    await _storage.delete(key: _legacyKeySavedEmail);
    await _storage.delete(key: _legacyKeySavedAccess);
    await _storage.delete(key: _legacyKeySavedRefresh);

    _hasStoredCredentials = false;
    notifyListeners();
  }

  Future<void> debugPrintStored() async {
    final e = await _storage.read(key: _keySavedEmail);
    final at = await _storage.read(key: _keySavedAccess);
    final rt = await _storage.read(key: _keySavedRefresh);

    debugPrint('=== Storage Contents ===');
    debugPrint('Email: $e');
    debugPrint('AccessToken length: ${at?.length ?? 'null'}');
    debugPrint('RefreshToken length: ${rt?.length ?? 'null'}');
    debugPrint('Is Valid: ${isValidToken(rt)}');
    debugPrint('========================');
  }
}
