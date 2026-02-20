import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AccountSettingsProvider with ChangeNotifier {
  String _userName = 'Mohammad';
  String _userEmail = 'mohammad@example.com';
  String _userPhone = '+92 123 456 7890';
  bool _twoFactorEnabled = false;
  String _selectedLanguage = 'English';
  bool _loading = false;
  bool _loaded = false;

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  bool get loading => _loading;
  bool get loaded => _loaded;
  bool get twoFactorEnabled => _twoFactorEnabled;
  String get selectedLanguage => _selectedLanguage;

  /// Load profile from Supabase for current user
  Future<void> loadProfile() async {
    if (_loaded) return;
    _loading = true;
    notifyListeners();
    try {
      final profile = await SupabaseService.getProfile();
      if (profile != null) {
        _userName = profile['full_name']?.toString() ?? '';
        _userEmail = profile['email']?.toString() ?? SupabaseService.currentUser?.email ?? '';
        _userPhone = profile['phone']?.toString() ?? '';
        _twoFactorEnabled = (profile['biometric_enabled'] == true);
      } else {
        _userEmail = SupabaseService.currentUser?.email ?? '';
      }
      _loaded = true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load profile: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Save personal info (name, phone) to Supabase
  Future<bool> savePersonalInfo({required String name, required String phone}) async {
    final user = SupabaseService.currentUser;
    if (user == null) return false;
    _loading = true;
    notifyListeners();
    try {
      await SupabaseService.upsertProfile(id: user.id, fullName: name, phone: phone, email: user.email);
      _userName = name;
      _userPhone = phone;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to save personal info: $e');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
  void updateName(String name) {
    _userName = name;
    notifyListeners();
  }

  void updateEmail(String email) {
    _userEmail = email;
    notifyListeners();
  }

  void updatePhone(String phone) {
    _userPhone = phone;
    notifyListeners();
  }

  void toggleTwoFactor() {
    _twoFactorEnabled = !_twoFactorEnabled;
    notifyListeners();
  }

  void updateLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }
}
