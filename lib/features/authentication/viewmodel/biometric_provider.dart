import 'dart:math';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricProvider extends ChangeNotifier {
  static const _keyEnabled = 'biometric_enabled';
  static const _keyEmail = 'biometric_email';
  static const _keyPassword = 'biometric_password';
  static const _keyDeviceId = 'biometric_device_id';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _enabled = false;
  bool _isLoading = false;
  bool _hasStoredCredentials = false;

  bool get enabled => _enabled;
  bool get isLoading => _isLoading;
  bool get hasStoredCredentials => _hasStoredCredentials;

  BiometricProvider() {
    _load();
  }

  void setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  Future<void> _load() async {
    final v = await _storage.read(key: _keyEnabled);
    _enabled = v == 'true';
    _hasStoredCredentials = await hasSavedCredentials();
    notifyListeners();
  }

  // -----------------------------
  // DeviceId helpers
  // -----------------------------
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

  // -----------------------------
  // Enable/Disable biometrics
  // -----------------------------
  Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();

    await _storage.write(key: _keyEnabled, value: value ? 'true' : 'false');

    // ✅ Save preference to backend (only if logged-in)
    final user = SupabaseService.currentUser;
    if (user == null) {
      if (kDebugMode) debugPrint('BIOMETRIC: setEnabled called but user is null');
      return;
    }

    try {
      String? deviceId;
      if (value) {
        deviceId = await _ensureDeviceId();
      }

      await SupabaseService.upsertProfile(
        id: user.id,
        email: user.email,
        biometricEnabled: value,
        biometricDeviceId: value ? deviceId : null,
      );

      if (kDebugMode) debugPrint('BIOMETRIC: saved to DB enabled=$value deviceId=$deviceId');
    } catch (e) {
      if (kDebugMode) debugPrint('BIOMETRIC: Failed to save preference to DB: $e');
    }
  }

  // -----------------------------
  // Credentials storage
  // -----------------------------
  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final e = email.trim();
    final p = password.trim();
    if (e.isEmpty || p.isEmpty) return;

    await _storage.write(key: _keyEmail, value: e);
    await _storage.write(key: _keyPassword, value: p);

    _hasStoredCredentials = true;
    notifyListeners();
  }

  Future<void> saveIfAvailable({
    required String? email,
    required String? password,
  }) async {
    final e = (email ?? '').trim();
    final p = (password ?? '').trim();
    if (e.isEmpty || p.isEmpty) return;
    await saveCredentials(email: e, password: p);
  }

  Future<String?> getSavedEmail() async {
    final e = await _storage.read(key: _keyEmail);
    if (e == null || e.trim().isEmpty) return null;
    return e.trim();
  }

  Future<String?> getSavedPassword() async {
    final p = await _storage.read(key: _keyPassword);
    if (p == null || p.trim().isEmpty) return null;
    return p.trim();
  }

  Future<bool> hasSavedCredentials() async {
    final e = await getSavedEmail();
    final p = await getSavedPassword();
    return e != null && p != null;
  }

  Future<void> clearSavedCredentials() async {
    await _storage.delete(key: _keyEmail);
    await _storage.delete(key: _keyPassword);
    _hasStoredCredentials = false;
    notifyListeners();
  }

  Future<void> debugPrintStored() async {
    final e = await _storage.read(key: _keyEmail);
    final p = await _storage.read(key: _keyPassword);
    debugPrint("STORAGE email=$e pass=${p != null ? '***' : null}");
  }
}