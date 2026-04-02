import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OnboardingStorage {
  static const _key = 'onboarding_done';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<bool> isDone() async {
    final v = await _storage.read(key: _key);
    return v == 'true';
  }

  static Future<void> setDone() async {
    await _storage.write(key: _key, value: 'true');
  }

  static Future<void> reset() async {
    await _storage.delete(key: _key);
  }
}
