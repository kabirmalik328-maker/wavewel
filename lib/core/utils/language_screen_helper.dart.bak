import 'package:shared_preferences/shared_preferences.dart';

class LanguageScreenHelper {
  static const String _key = 'has_seen_language_screen';

  /// Returns true if the language screen has been shown before.
  static Future<bool> hasSeenLanguageScreen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  /// Call this after the user completes the language screen.
  static Future<void> setLanguageScreenSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
