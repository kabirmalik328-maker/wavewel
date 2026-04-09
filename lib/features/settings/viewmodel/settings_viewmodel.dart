import 'package:afiawellness/core/utils/last_app_route_helper.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';
import 'package:afiawellness/features/settings/repository/settings_repository.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class SettingsViewModel with ChangeNotifier {
  final SettingsRepository repository;

  SettingsViewModel({required this.repository});

  static const String _kCachedName = 'settings_cached_full_name';
  static const String _kCachedEmail = 'settings_cached_email';
  static const String _kCachedPhone = 'settings_cached_phone';
  static const String _kCachedAge = 'settings_cached_age';
  static const String _kCachedWeight = 'settings_cached_weight';
  static const String _kCachedLang = 'settings_cached_language';
  static const String _kProfileCompletion = 'settings_profile_completion';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const List<String> _accountStorageKeys = <String>[
    'pending_email',
    'pending_password',
    'last_route',
    'saved_refresh_token',
    'saved_email',
    'saved_access_token',
    'saved_auth_provider',
    'token_saved_at',
    'biometric_enabled',
    'biometric_explicitly_enabled',
    'biometric_persisted_session',
    'biometric_saved_email',
    'biometric_saved_access_token',
    'biometric_saved_refresh_token',
    'biometric_device_id',
    'biometric_enabled_email',
  ];
  static const List<String> _accountPrefsKeys = <String>[
    _kCachedName,
    _kCachedEmail,
    _kCachedPhone,
    _kCachedAge,
    _kCachedWeight,
    _kCachedLang,
    _kProfileCompletion,
    'sahha_permission_dialog_shown',
    'notification_permission_prompted',
    'seen_notification_ids',
    'seen_notification_event_keys',
    'android_health_permission_granted',
  ];
  static const List<String> _accountPrefPrefixes = <String>[
    'pending_relatives_',
    'wearable_setup_complete_',
    'sahha_prompt_shown_',
  ];

  static Future<void> clearCachedDemographics() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCachedAge);
    await prefs.remove(_kCachedWeight);
  }

  static Future<void> clearLocalAccountState() async {
    for (final key in _accountStorageKeys) {
      await _secureStorage.delete(key: key);
    }

    final prefs = await SharedPreferences.getInstance();
    for (final key in _accountPrefsKeys) {
      await prefs.remove(key);
    }

    final keys = prefs.getKeys();
    for (final key in keys) {
      if (_accountPrefPrefixes.any(key.startsWith)) {
        await prefs.remove(key);
      }
    }

    await LastAuthRouteHelper.clearLastAuthRoute();
    await LastAppRouteHelper.clearLastAppRoute();
  }

  String _userName = '';
  String _userEmail = '';
  String _userPhone = '';
  String? _age;
  String? _weight;
  bool _twoFactorEnabled = false;
  bool _notificationsEnabled = true;
  bool _notificationSound = true;
  String _selectedLanguage = 'en';
  bool _profileComplete = false;
  bool _loading = false;
  bool _loaded = false;
  String _dialCode = '+92';
  String _isoCode = 'PK';

  bool _savingPersonalInfo = false;
  bool _savingPreferences = false;

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  String? get age => _age;
  String? get weight => _weight;
  bool get profileComplete => _profileComplete;
  bool get loading => _loading;
  bool get loaded => _loaded;
  bool get savingPersonalInfo => _savingPersonalInfo;
  bool get savingPreferences => _savingPreferences;
  bool get twoFactorEnabled => _twoFactorEnabled;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get notificationSound => _notificationSound;
  String get selectedLanguage => _selectedLanguage;
  String get dialCode => _dialCode;
  String get isoCode => _isoCode;

  void setPhonePrefix(String dialCode, String isoCode) {
    final nextDialCode = dialCode.trim().isEmpty ? _dialCode : dialCode.trim();
    final nextIsoCode = isoCode.trim().isEmpty
        ? _isoCode
        : isoCode.trim().toUpperCase();

    if (_dialCode == nextDialCode && _isoCode == nextIsoCode) {
      return;
    }

    _dialCode = nextDialCode;
    _isoCode = nextIsoCode;
    notifyListeners();
  }

  String get languageLabel => _languageLabelFromCode(_selectedLanguage);

  String _languageLabelFromCode(String? code) {
    final normalized = (code ?? '').trim().toLowerCase();
    if (normalized == 'ar' || normalized == 'arabic') {
      return AppStrings.arabic.tr();
    }
    return AppStrings.english.tr();
  }

  String _languageCodeFromLabel(String value) {
    final lower = value.trim().toLowerCase();
    final arabicLabel = AppStrings.arabic.tr().toLowerCase();
    if (lower == 'ar' || lower == 'arabic' || lower == arabicLabel) return 'ar';
    return 'en';
  }

  Future<void> _cacheProfileLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCachedName, _userName);
    await prefs.setString(_kCachedEmail, _userEmail);
    await prefs.setString(_kCachedPhone, _userPhone);
    await prefs.setString(_kCachedLang, _selectedLanguage);
    await prefs.setBool(_kProfileCompletion, _profileComplete);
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
    _profileComplete = prefs.getBool(_kProfileCompletion) ?? _profileComplete;
  }

  void _applyProfileToState(Map<String, dynamic> profile) {
    _userName = _pickString(profile, const ['full_name']) ?? _userName;
    _userEmail = _pickString(profile, const ['email']) ?? _userEmail;
    _userPhone =
        _pickString(profile, const ['phone_number', 'phone']) ?? _userPhone;

    // Prefer fresh profile values over stale cached values.
    if (profile.containsKey('age')) {
      _age = _pickString(profile, const ['age']);
    } else {
      _age = null;
    }

    if (profile.containsKey('weight')) {
      _weight = _pickString(profile, const ['weight']);
    } else {
      _weight = null;
    }

    _twoFactorEnabled = (profile['biometric_enabled'] == true);
    _selectedLanguage = _languageCodeFromLabel(
      _pickString(profile, const ['language_preference']) ?? 'en',
    );
  }

  String? _pickString(Map<String, dynamic> row, List<String> keys) {
    for (final key in keys) {
      final value = row[key];
      if (value != null) return value.toString();
    }
    return null;
  }

  Future<void> loadProfile({bool force = false}) async {
    if (_loaded && !force) return;
    _loading = true;
    notifyListeners();
    try {
      final profile = await repository.getProfile();
      if (profile != null) {
        await _hydrateFromLocalCache();
        _applyProfileToState(profile);
        _userEmail = _userEmail.isEmpty
            ? (SupabaseService.currentUser?.email ?? '')
            : _userEmail;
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

  Future<void> refreshProfile() async {
    _loaded = false;
    await loadProfile();
  }

  Future<bool> savePersonalInfo({
    required String name,
    required String phone,
  }) async {
    final user = SupabaseService.currentUser;
    if (user == null) return false;
    _savingPersonalInfo = true;
    notifyListeners();
    try {
      final row = <String, dynamic>{
        'id': user.id,
        'full_name': name,
        'email': user.email,
        'phone': phone,
        'phone_number': phone,
        'language_preference': _selectedLanguage,
      };

      final saved = await repository.upsertProfile(row);
      await repository.updateAuthMetadata({'full_name': name, 'phone': phone});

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
      _savingPersonalInfo = false;
      notifyListeners();
    }
  }

  Future<bool> savePreferences({String? age, String? weight}) async {
    final user = SupabaseService.currentUser;
    if (user == null) return false;
    _savingPreferences = true;
    notifyListeners();
    try {
      final row = <String, dynamic>{
        'id': user.id,
        'email': user.email,
        'language_preference': _selectedLanguage,
      };

      if (_userName.trim().isNotEmpty) {
        row['full_name'] = _userName.trim();
      }
      if (_userPhone.trim().isNotEmpty) {
        row['phone'] = _userPhone.trim();
        row['phone_number'] = _userPhone.trim();
      }
      if (age != null && age.trim().isNotEmpty) {
        row['age'] = age.trim();
      }
      if (weight != null && weight.trim().isNotEmpty) {
        row['weight'] = weight.trim();
      }

      if (kDebugMode) {
        debugPrint('savePreferences upsert row: $row');
      }

      final saved = await repository.upsertProfile(row);
      _applyProfileToState(saved);

      // Update in-memory values so UI bindings are immediate.
      if (age != null && age.trim().isNotEmpty) {
        _age = age.trim();
      }
      if (weight != null && weight.trim().isNotEmpty) {
        _weight = weight.trim();
      }

      _loaded = true;
      await _cacheProfileLocally();
      return true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to save preferences: $e');
        debugPrint('$st');
      }
      return false;
    } finally {
      _savingPreferences = false;
      notifyListeners();
    }
  }

  Future<void> setProfileCompleted(bool value) async {
    _profileComplete = value;
    notifyListeners();
    await _cacheProfileLocally();
  }

  Future<bool> updatePassword(String oldPassword, String newPassword) async {
    final currentUser = SupabaseService.currentUser;
    if (currentUser == null) return false;

    final emailCandidates = <String>{
      if ((currentUser.email ?? '').trim().isNotEmpty)
        currentUser.email!.trim().toLowerCase(),
      if (_userEmail.trim().isNotEmpty) _userEmail.trim().toLowerCase(),
    }.toList();

    if (emailCandidates.isEmpty) return false;

    _loading = true;
    notifyListeners();

    try {
      bool verified = false;
      for (final email in emailCandidates) {
        try {
          final resp = await repository.signInWithPassword(email, oldPassword);
          if (resp.user != null) {
            verified = true;
            break;
          }
        } catch (_) {}
      }

      if (!verified) return false;

      await repository.updateAuthPassword(newPassword);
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
    final user = SupabaseService.currentUser;
    if (user == null) return false;

    _loading = true;
    notifyListeners();
    try {
      final ok = await repository.deleteAccount(user.id);
      if (ok) {
        await clearLocalAccountState();
        await repository.signOut();
        _userName = '';
        _userEmail = '';
        _userPhone = '';
        _age = null;
        _weight = null;
        _twoFactorEnabled = false;
        _profileComplete = false;
        _loaded = false;
        return true;
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void toggleBiometric(bool enabled) {
    _twoFactorEnabled = enabled;
    notifyListeners();
    SupabaseService.saveBiometricPreference(enabled: enabled);
  }

  void setNotificationsEnabled(bool v) {
    _notificationsEnabled = v;
    notifyListeners();
  }

  void setNotificationSound(bool v) {
    _notificationSound = v;
    notifyListeners();
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setBool('notification_sound', v),
    );
  }

  Future<void> updateLanguage(String code) async {
    _selectedLanguage = code;
    notifyListeners();

    final user = SupabaseService.currentUser;
    if (user == null) return;

    try {
      await repository.upsertProfile({
        'id': user.id,
        'language_preference': code,
      });
      await _cacheProfileLocally();
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to persist language_preference: $e');
    }
  }
}
