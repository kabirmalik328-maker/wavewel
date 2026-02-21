import 'package:shared_preferences/shared_preferences.dart';

class LastAuthRouteHelper {
  static const _key = 'last_auth_route';

  static Future<void> setLastAuthRoute(String route) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, route);
  }

  static Future<String?> getLastAuthRoute() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  static Future<void> clearLastAuthRoute() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
