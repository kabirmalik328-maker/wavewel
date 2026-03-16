import 'dart:math';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricProvider extends ChangeNotifier {
  
  static const _keyEnabled      = 'biometric_enabled';
  static const _keySavedEmail   = 'saved_email';
  static const _keySavedAccess  = 'saved_access_token';
  static const _keySavedRefresh = 'saved_refresh_token';
  static const _keyDeviceId     = 'biometric_device_id';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

bool _enabled             = false;
  bool _isLoading           = false;
  bool _hasStoredCredentials = false;

  bool get enabled              => _enabled;
  bool get isLoading            => _isLoading;
  bool get hasStoredCredentials => _hasStoredCredentials;

  BiometricProvider() {
    _load();
  }

Future<void> _load() async {
    final v = await _storage.read(key: _keyEnabled);
    final storedFlag = v == 'true';
    final savedEmail = await getSavedEmail();
    final storedValid = await validateStoredCredentials();

    // Enable biometrics when the user previously enabled it and valid stored
    // credentials exist for some email. This allows the biometric sign-in
    // button to appear on the sign-in screen even after the user logs out.
    _enabled = storedFlag && storedValid && savedEmail != null;
    _hasStoredCredentials = storedValid;

    if (kDebugMode) {
      debugPrint(
        'BiometricProvider loaded: enabled=$_enabled, hasCredentials=$_hasStoredCredentials (storedFlag=$storedFlag, savedEmail=$savedEmail)'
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

bool isValidToken(String? token) {
    if (token == null || token.trim().isEmpty) return false;
    return token.trim().length >= 20;
  }

  bool _isJwt(String token) => token.split('.').length == 3;

Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();

    await _storage.write(key: _keyEnabled, value: value ? 'true' : 'false');

    final user = SupabaseService.currentUser;
    if (user == null) {
      if (kDebugMode) debugPrint('BIOMETRIC: setEnabled called but user is null');
      return;
    }

    try {
      String? deviceId;
      if (value) deviceId = await _ensureDeviceId();

      await SupabaseService.upsertProfile(
        id:                 user.id,
        email:              user.email,
        biometricEnabled:   value,
        biometricDeviceId:  value ? deviceId : null,
      );

      // If user enabled biometrics, persist current session credentials immediately
      // so biometric login works after sign-out/sign-in.
      if (value) {
        final session = SupabaseService.auth.currentSession;
        await saveCredentials(
          email:       user.email ?? '',
          accessToken: session?.accessToken,
          refreshToken: session?.refreshToken,
        );
      }

      if (kDebugMode) {
        debugPrint('BIOMETRIC: saved to DB enabled=$value deviceId=$deviceId');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('BIOMETRIC: Failed to save preference to DB: $e');
    }
  }

Future<void> saveCredentials({
    required String email,
    String? accessToken,
    String? refreshToken,
  }) async {
    final e = email.trim();
    if (e.isEmpty) return;

    if (kDebugMode) {
      debugPrint('=== Saving biometric credentials ===');
      debugPrint('Email: $e');
      debugPrint('RefreshToken length: ${refreshToken?.length ?? 'null'}');
      debugPrint('AccessToken  length: ${accessToken?.length  ?? 'null'}');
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

    if (tokenToSave == null) {
      if (kDebugMode) debugPrint('⚠️ No valid token to save');
      return;
    }

    await _storage.write(key: _keySavedEmail,   value: e);
    await _storage.write(key: _keySavedRefresh, value: tokenToSave);

    if (at != null && at.isNotEmpty) {
      await _storage.write(key: _keySavedAccess, value: at);
    } else {
      await _storage.delete(key: _keySavedAccess);
    }

    if (kDebugMode) {
      debugPrint('✅ Credentials saved. Token length: ${tokenToSave.length}');
    }

    _hasStoredCredentials = await hasSavedCredentials();
    notifyListeners();

    if (kDebugMode) await debugPrintStored();
  }

  Future<void> saveIfAvailable({
    required String? email,
    String? accessToken,
    String? refreshToken,
  }) async {
    final e = (email ?? '').trim();
    if (e.isEmpty) return;
    await saveCredentials(
      email:        e,
      accessToken:  accessToken,
      refreshToken: refreshToken,
    );
  }

  Future<String?> getSavedEmail() async {
    final e = await _storage.read(key: _keySavedEmail);
    if (e == null || e.trim().isEmpty) return null;
    return e.trim();
  }

  Future<String?> getSavedAccessToken() async {
    final t = await _storage.read(key: _keySavedAccess);
    if (t == null || t.trim().isEmpty) return null;
    return t.trim();
  }

  Future<String?> getSavedRefreshToken() async {
    final t = await _storage.read(key: _keySavedRefresh);
    if (t == null || t.trim().isEmpty) return null;
    return t.trim();
  }

  Future<bool> validateStoredCredentials() async {
    final email = await getSavedEmail();
    final rt    = await getSavedRefreshToken();

    if (kDebugMode) {
      debugPrint('Validating stored credentials:');
      debugPrint('  - Email: ${email ?? 'null'}');
      debugPrint('  - Token len: ${rt?.length ?? 'null'}');
      debugPrint('  - Valid: ${isValidToken(rt)}');
    }

    return email != null && isValidToken(rt);
  }

  Future<bool> hasSavedCredentials() async {
    final rt       = await getSavedRefreshToken();
    final hasValid = isValidToken(rt);
    if (kDebugMode) {
      debugPrint(
        'hasSavedCredentials:hasValid (token length:${rt?.length ?? 'null'})',
      );
    }
    return hasValid;
  }

  Future<void> clearSavedCredentials() async {
    if (kDebugMode) debugPrint('Clearing all saved credentials');
    await _storage.delete(key: _keySavedEmail);
    await _storage.delete(key: _keySavedAccess);
    await _storage.delete(key: _keySavedRefresh);
    _hasStoredCredentials = false;
    notifyListeners();
  }

Future<void> debugPrintStored() async {
    final e  = await _storage.read(key: _keySavedEmail);
    final at = await _storage.read(key: _keySavedAccess);
    final rt = await _storage.read(key: _keySavedRefresh);

    debugPrint('=== Storage Contents ===');
    debugPrint('Email: $e');
    debugPrint('AccessToken length: ${at?.length  ?? 'null'}');
    debugPrint('RefreshToken length: ${rt?.length  ?? 'null'}');
    debugPrint('Is Valid: ${isValidToken(rt)}');
    debugPrint('========================');
  }
}
