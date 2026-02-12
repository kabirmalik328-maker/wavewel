import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricProvider extends ChangeNotifier {
  static const _keyEnabled = 'biometric_enabled';
  static const _keyEmail = 'biometric_email';
  static const _keyPassword = 'biometric_password';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _enabled = false;
  bool _isLoading = false;

  bool get enabled => _enabled;
  bool get isLoading => _isLoading;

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
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();
    await _storage.write(key: _keyEnabled, value: value ? 'true' : 'false');

    // Also save biometric preference to backend for the authenticated user
    try {
      await SupabaseService.saveBiometricPreference(value);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to save biometric preference to DB: $e');
    }
  }

  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final e = email.trim();
    if (e.isEmpty || password.isEmpty) return;

    await _storage.write(key: _keyEmail, value: e);
    await _storage.write(key: _keyPassword, value: password);
  }

  /// ✅ NEW: save only if both are available
  Future<void> saveIfAvailable({
    required String? email,
    required String? password,
  }) async {
    final e = (email ?? '').trim();
    final p = password ?? '';
    if (e.isEmpty || p.isEmpty) return;
    await saveCredentials(email: e, password: p);
  }

  Future<String?> getSavedEmail() async {
    final e = await _storage.read(key: _keyEmail);
    if (e == null) return null;
    final t = e.trim();
    if (t.isEmpty) return null;
    return t;
  }

  Future<String?> getSavedPassword() async {
    final p = await _storage.read(key: _keyPassword);
    if (p == null || p.isEmpty) return null;
    return p;
  }

  Future<void> debugPrintStored() async {
    final e = await _storage.read(key: _keyEmail);
    final p = await _storage.read(key: _keyPassword);
    debugPrint("STORAGE email=$e pass=${p != null ? '***' : null}");
  }
}
