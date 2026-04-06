import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/services/health_data_service.dart';
import '../../shared/services/supabase_service.dart';

class WearableSetupHelper {
  static String _key(String userId) => 'wearable_setup_complete_$userId';

  static Future<bool> isSetupComplete(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_key(userId)) == true) {
      return true;
    }

    try {
      final hasPermissions = await HealthDataService().hasPermissions();
      if (!hasPermissions) {
        return false;
      }

      final rows = await SupabaseService.client
          .from('asu_watch_devices')
          .select('id')
          .eq('user_id', userId)
          .limit(1);

      final hasDevice = rows.isNotEmpty;
      if (hasDevice) {
        await markSetupComplete(userId);
        return true;
      }
    } catch (_) {}

    return false;
  }

  static Future<void> markSetupComplete(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key(userId), true);
  }
}
