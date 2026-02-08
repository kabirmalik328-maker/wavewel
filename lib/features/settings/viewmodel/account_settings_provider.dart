import 'package:flutter/material.dart';

class AccountSettingsProvider with ChangeNotifier {
  String _userName = 'Mohammad';
  String _userEmail = 'mohammad@example.com';
  String _userPhone = '+92 123 456 7890';
  bool _twoFactorEnabled = false;
  String _selectedLanguage = 'English';

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;
  bool get twoFactorEnabled => _twoFactorEnabled;
  String get selectedLanguage => _selectedLanguage;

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
