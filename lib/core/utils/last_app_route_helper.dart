import 'package:shared_preferences/shared_preferences.dart';

class LastAppRouteHelper {
  static const _key = 'last_app_route';
  static String? _cachedRoute;

  static Future<void> setLastAppRoute(String route) async {
    final normalized = route.trim();
    if (normalized.isEmpty) return;
    if (_cachedRoute == normalized) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, normalized);
    _cachedRoute = normalized;
  }

  static Future<String?> getLastAppRoute() async {
    if (_cachedRoute != null && _cachedRoute!.isNotEmpty) {
      return _cachedRoute;
    }

    final prefs = await SharedPreferences.getInstance();
    final route = prefs.getString(_key);
    _cachedRoute = route;
    return route;
  }

  static Future<void> clearLastAppRoute() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    _cachedRoute = null;
  }
}