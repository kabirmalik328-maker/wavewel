import 'package:flutter/foundation.dart';

/// Provider for Language Selection Screen
class LanguageSelectionProvider with ChangeNotifier {
  String _selectedLanguage = 'en';

  String get selectedLanguage => _selectedLanguage;

  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }
}
