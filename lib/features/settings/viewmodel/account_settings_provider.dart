import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class AccountSettingsProvider with ChangeNotifier {
  String _userName = 'Mohammad';
  String _userEmail = 'mohammad@example.com';
  String _userPhone = '+92 123 456 7890';
  String? _age;
  String? _weight;
  bool _twoFactorEnabled = false;
  bool _notificationsEnabled = true;
  bool _notificationSound = true;
  String _selectedLanguage = AppStrings.english.tr();
  bool _loading = false;
  bool _loaded = false;

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  String? get age => _age;
  String? get weight => _weight;
  bool get loading => _loading;
  bool get loaded => _loaded;
  bool get twoFactorEnabled => _twoFactorEnabled;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get notificationSound => _notificationSound;
  String get selectedLanguage => _selectedLanguage;

  
  Future<void> loadProfile() async {
    if (_loaded) return;
    _loading = true;
    notifyListeners();
    try {
      final profile = await SupabaseService.getProfile();
      if (profile != null) {
        _userName = profile[AppStrings.fullName.tr()]?.toString() ?? '';
        _userEmail = profile[AppStrings.email.tr()]?.toString() ?? SupabaseService.currentUser?.email ?? '';
        _userPhone = profile[AppStrings.phone.tr()]?.toString() ?? '';
        _age = profile[AppStrings.age.tr()]?.toString();
        _weight = profile[AppStrings.weight.tr()]?.toString();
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
  
  
  Future<bool> saveEmail(String email) async {
    final user = SupabaseService.currentUser;
    if (user == null) return false;
    _loading = true;
    notifyListeners();
    try {
      await SupabaseService.auth.updateUser(UserAttributes(email: email.trim()));
      await SupabaseService.upsertProfile(id: user.id, email: email.trim());
      _userEmail = email.trim();
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to save email: $e');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  
  Future<bool> savePreferences({String? age, String? weight}) async {
    final user = SupabaseService.currentUser;
    if (user == null) return false;
    _loading = true;
    notifyListeners();
    try {
      
      await SupabaseService.upsertProfile(
        id: user.id,
        email: user.email,
        fullName: _userName,
        phone: _userPhone,
        avatarUrl: null,
        age: age,
        weight: weight,
      );
      if (age != null) _age = age;
      if (weight != null) _weight = weight;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to save preferences: $e');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  
  Future<bool> updatePassword(String newPassword) async {
    try {
      _loading = true;
      notifyListeners();
      await SupabaseService.auth.updateUser(UserAttributes(password: newPassword.trim()));
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to update password: $e');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  
  
  Future<bool> changePassword({required String oldPassword, required String newPassword}) async {
    final email = _userEmail;
    if (email.isEmpty) return false;
    _loading = true;
    notifyListeners();
    try {
      
      await SupabaseService.auth.signInWithPassword(email: email.trim(), password: oldPassword);
      
      await SupabaseService.auth.updateUser(UserAttributes(password: newPassword.trim()));
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to change password: $e');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  
  Future<bool> deleteAccount() async {
    try {
      _loading = true;
      notifyListeners();
      await SupabaseService.signOut();
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to delete account: $e');
      _loading = false;
      notifyListeners();
      return false;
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
    
    SupabaseService.saveBiometricPreference(enabled: _twoFactorEnabled);
  }

  void setNotificationsEnabled(bool v) {
    _notificationsEnabled = v;
    notifyListeners();
  }

  void setNotificationSound(bool v) {
    _notificationSound = v;
    notifyListeners();
    
    SharedPreferences.getInstance().then((prefs) => prefs.setBool('notification_sound', v));
  }

  void updateLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }
}
