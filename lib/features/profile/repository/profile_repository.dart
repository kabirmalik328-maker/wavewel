import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:flutter/foundation.dart';

class ProfileRepository {
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      return await SupabaseService.getProfile();
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching profile in repository: $e');
      }
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await SupabaseService.signOut();
    } catch (e) {
      if (kDebugMode) {
        print('Error signing out in repository: $e');
      }
      rethrow;
    }
  }
}
