import 'package:shared_preferences/shared_preferences.dart';

class FamilySharedPrefsCacheHelper {
  static const String _pendingRelativesPrefix = 'pending_relatives_';

  static Future<void> clearPendingRelativesCache({String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedUserId = userId?.trim() ?? '';
    final specificKey = normalizedUserId.isNotEmpty
        ? 'pending_relatives_$normalizedUserId'
        : null;

    final keys = prefs.getKeys().toList(growable: false);
    for (final key in keys) {
      if (!key.startsWith(_pendingRelativesPrefix)) {
        continue;
      }

      if (specificKey != null && key != specificKey) {
        continue;
      }

      await prefs.remove(key);
    }
  }

  static Future<void> clearAllPendingRelativesCache() async {
    await clearPendingRelativesCache();
  }
}
