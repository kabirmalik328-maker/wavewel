import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/config/app_config.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class AccountSettingsProvider with ChangeNotifier {
  static const String _kCachedName = 'settings_cached_full_name';
  static const String _kCachedEmail = 'settings_cached_email';
  static const String _kCachedPhone = 'settings_cached_phone';
  static const String _kCachedAge = 'settings_cached_age';
  static const String _kCachedWeight = 'settings_cached_weight';
  static const String _kCachedLang = 'settings_cached_language';
  String _userName = '';
  String _userEmail = '';
  String _userPhone = '';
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

  String _languageCodeFromLabel(String value) {
    final lower = value.trim().toLowerCase();
    if (lower == 'ur' || lower == 'urdu') return 'ur';
    if (lower == 'ar' || lower == 'arabic') return 'ar';
    return 'en';
  }

  String _languageLabelFromCode(String? code) {
    final normalized = (code ?? '').trim().toLowerCase();
    if (normalized == 'ur') return 'Urdu';
    if (normalized == 'ar') return 'Arabic';
    return AppStrings.english.tr();
  }

  String? _pickString(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key];
      if (value != null) return value.toString();
    }
    return null;
  }

  Future<void> _cacheProfileLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCachedName, _userName);
    await prefs.setString(_kCachedEmail, _userEmail);
    await prefs.setString(_kCachedPhone, _userPhone);
    await prefs.setString(_kCachedLang, _selectedLanguage);
    if (_age != null && _age!.isNotEmpty) {
      await prefs.setString(_kCachedAge, _age!);
    }
    if (_weight != null && _weight!.isNotEmpty) {
      await prefs.setString(_kCachedWeight, _weight!);
    }
  }

  Future<void> _hydrateFromLocalCache() async {
    final prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString(_kCachedName) ?? _userName;
    _userEmail = prefs.getString(_kCachedEmail) ?? _userEmail;
    _userPhone = prefs.getString(_kCachedPhone) ?? _userPhone;
    _age = prefs.getString(_kCachedAge) ?? _age;
    _weight = prefs.getString(_kCachedWeight) ?? _weight;
    _selectedLanguage = prefs.getString(_kCachedLang) ?? _selectedLanguage;
  }

  Future<Map<String, dynamic>> _upsertWithAdaptiveColumns(Map<String, dynamic> row) async {
    final payload = Map<String, dynamic>.from(row);
    for (var i = 0; i < 5; i++) {
      try {
        return await SupabaseService.client
            .from('profiles')
            .upsert(payload, onConflict: 'id')
            .select()
            .single();
      } catch (e) {
        final msg = e.toString();
        final missingColumnMatch = RegExp(r"Could not find the '([a-zA-Z0-9_]+)' column").firstMatch(msg) ??
            RegExp(r'column "([a-zA-Z0-9_]+)" of relation "profiles"').firstMatch(msg);
        final missingColumn = missingColumnMatch?.group(1);
        if (missingColumn != null && payload.containsKey(missingColumn)) {
          payload.remove(missingColumn);
          continue;
        }
        rethrow;
      }
    }
    throw Exception('Failed to upsert profiles with adaptive schema');
  }

  Future<Map<String, dynamic>?> _saveProfileAndFetch({required Map<String, dynamic> row}) async {
    // Try schema with phone_number first (new schema), then fallback to phone (legacy schema).
    final withPhoneNumber = Map<String, dynamic>.from(row);
    if (withPhoneNumber.containsKey('phone')) {
      withPhoneNumber['phone_number'] = withPhoneNumber.remove('phone');
    }

    try {
      final saved = await _upsertWithAdaptiveColumns(withPhoneNumber);
      return saved;
    } catch (_) {
      final legacy = Map<String, dynamic>.from(row);
      final saved = await _upsertWithAdaptiveColumns(legacy);
      return saved;
    }
  }

  void _applyProfileToState(Map<String, dynamic> profile) {
    _userName = _pickString(profile, const ['full_name']) ?? _userName;
    _userEmail = _pickString(profile, const ['email']) ?? _userEmail;
    _userPhone = _pickString(profile, const ['phone_number', 'phone']) ?? _userPhone;
    _age = _pickString(profile, const ['age']) ?? _age;
    _weight = _pickString(profile, const ['weight']) ?? _weight;
    _twoFactorEnabled = (profile['biometric_enabled'] == true);
    _selectedLanguage = _languageLabelFromCode(_pickString(profile, const ['language_preference']));
  }

  
  Future<void> loadProfile() async {
    if (_loaded) return;
    _loading = true;
    notifyListeners();
    try {
      final profile = await SupabaseService.getProfile();
      if (profile != null) {
        _applyProfileToState(profile);
        _userEmail = _userEmail.isEmpty ? (SupabaseService.currentUser?.email ?? '') : _userEmail;
        await _cacheProfileLocally();
      } else {
        _userEmail = SupabaseService.currentUser?.email ?? '';
        await _hydrateFromLocalCache();
      }
      _loaded = true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load profile: $e');
      await _hydrateFromLocalCache();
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
      final row = <String, dynamic>{
        'id': user.id,
        'full_name': name,
        'email': user.email,
        'phone': phone,
        'language_preference': _languageCodeFromLabel(_selectedLanguage),
      };
      final saved = await _saveProfileAndFetch(row: row);
      if (saved == null) return false;

      // Keep auth metadata aligned with profile values so server-side sync/trigger
      // does not revert name/phone on next session restore.
      try {
        await SupabaseService.auth.updateUser(
          UserAttributes(
            data: {
              'full_name': name,
              'phone': phone,
            },
          ),
        );
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to sync auth metadata for profile: $e');
      }

      // Prefer freshly requested values to avoid stale payload snapshots.
      _userName = name;
      _userPhone = phone;
      _applyProfileToState(saved);
      _loaded = true;
      await _cacheProfileLocally();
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
      _loaded = true;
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
      final row = <String, dynamic>{
        'id': user.id,
        'email': user.email,
        'full_name': _userName,
        'phone': _userPhone,
        'language_preference': _languageCodeFromLabel(_selectedLanguage),
      };
      if (age != null) row['age'] = age;
      if (weight != null) row['weight'] = weight;

      final saved = await _saveProfileAndFetch(row: row);
      if (saved == null) return false;
      _applyProfileToState(saved);
      _loaded = true;
      await _cacheProfileLocally();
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

  
  /// FIXED: Changed password verification approach
  Future<bool> changePassword({required String oldPassword, required String newPassword}) async {
    final oldPass = oldPassword.trim();
    final newPass = newPassword.trim();
    if (oldPass.isEmpty || newPass.isEmpty) return false;

    final currentUser = SupabaseService.currentUser;
    if (currentUser == null) return false;

    String normalizeEmail(String value) => value.trim().toLowerCase();

    final emailCandidates = <String>{
      if ((currentUser.email ?? '').trim().isNotEmpty)
        normalizeEmail(currentUser.email!),
      if (_userEmail.trim().isNotEmpty)
        normalizeEmail(_userEmail),
      if ((SupabaseService.auth.currentSession?.user.email ?? '').trim().isNotEmpty)
        normalizeEmail(SupabaseService.auth.currentSession!.user.email!),
    }.toList();

    if (emailCandidates.isEmpty) return false;

    _loading = true;
    notifyListeners();

    try {
      AuthResponse? authResponse;
      for (final email in emailCandidates) {
        try {
          authResponse = await SupabaseService.auth.signInWithPassword(
            email: email,
            password: oldPass,
          );
          if (authResponse.user != null) break;
        } catch (_) {
          // Try next email candidate.
        }
      }

      if (authResponse == null || authResponse.user == null) {
        if (kDebugMode) debugPrint('Old password verification failed');
        return false;
      }

      // Old password verified, now update with new password using main session
      await SupabaseService.auth.updateUser(UserAttributes(password: newPass));
      
      if (kDebugMode) debugPrint('Password changed successfully');
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to change password: $e');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  
  Future<bool> deleteAccount() async {
    try {
      _loading = true;
      notifyListeners();

      final user = SupabaseService.currentUser;
      if (user == null) {
        return false;
      }

      // Ensure a fresh valid JWT — use the returned session token directly
      // (currentSession may still hold the old token until the stream listener fires).
      String? accessToken;
      try {
        final refreshed = await SupabaseService.auth.refreshSession();
        accessToken = refreshed.session?.accessToken;
      } catch (e) {
        if (kDebugMode) debugPrint('deleteAccount refreshSession failed: $e');
      }
      // If refresh failed, fall back to whatever is cached.
      accessToken ??= SupabaseService.auth.currentSession?.accessToken;

      if (accessToken == null || accessToken.isEmpty) {
        if (kDebugMode) debugPrint('deleteAccount failed: no active session token');
        return false;
      }

      // Try SDK invoke first — pass token explicitly so the SDK doesn't use a stale cached session.
      try {
        final response = await SupabaseService.client.functions.invoke(
          'delete-account',
          body: {'user_id': user.id},
          headers: {
            'Authorization': 'Bearer $accessToken',
            'apikey': AppConfig.supabaseAnonKey,
          },
        );

        if (response.status >= 200 && response.status < 300) {
          try {
            await SupabaseService.signOut();
          } catch (_) {}
          return true;
        }

        if (kDebugMode) {
          debugPrint('deleteAccount invoke failed: ${response.status} ${response.data}');
        }
      } catch (invokeErr) {
        if (kDebugMode) debugPrint('deleteAccount invoke exception: $invokeErr');
      }

      // Fallback: direct function HTTP call with bearer token only.
      final fnUrl = Uri.parse('${AppConfig.supabaseUrl}/functions/v1/delete-account');
      final httpResp = await http.post(
        fnUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
          'apikey': AppConfig.supabaseAnonKey,
        },
        body: '{"user_id":"${user.id}"}',
      );

      if (httpResp.statusCode < 200 || httpResp.statusCode >= 300) {
        if (kDebugMode) {
          debugPrint('deleteAccount HTTP fallback failed: ${httpResp.statusCode} ${httpResp.body}');
        }
        return false;
      }

      // Try local signout cleanup; account is already removed server-side.
      try {
        await SupabaseService.signOut();
      } catch (_) {}

      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to delete account: $e');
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

  Future<void> updateLanguage(String language) async {
    _selectedLanguage = language;
    notifyListeners();

    final user = SupabaseService.currentUser;
    if (user == null) return;

    try {
      await _saveProfileAndFetch(row: {
        'id': user.id,
        'email': user.email,
        'full_name': _userName,
        'phone': _userPhone,
        'language_preference': _languageCodeFromLabel(language),
      });
      await _cacheProfileLocally();
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to persist language_preference: $e');
    }
  }
}