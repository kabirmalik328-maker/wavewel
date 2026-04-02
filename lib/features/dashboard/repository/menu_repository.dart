import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MenuRepository {
  Future<Map<String, dynamic>?> fetchProfile() async {
    return await SupabaseService.getProfile();
  }

  Future<Map<String, dynamic>?> ensureAfiaId() async {
    return await SupabaseService.ensureAfiaId();
  }

  Future<String?> getLocalAfiaId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('local_afia_$userId');
  }

  Future<Map<String, dynamic>?> getCompleteProfile(String userId) async {
    // Attempt multiple sources as seen in the legacy code
    try {
      final res = await fetchProfile();
      if (res != null && res['afia_id'] != null) return res;
    } catch (_) {}

    try {
      final res = await ensureAfiaId();
      if (res != null && res['afia_id'] != null) return res;
    } catch (_) {}

    try {
      final local = await getLocalAfiaId(userId);
      if (local != null && local.isNotEmpty) return {'local_afia_id': local};
    } catch (_) {}

    return null;
  }
}
