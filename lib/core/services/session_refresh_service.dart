import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class SessionRefreshService {
  static Timer? _refreshTimer;
  static const _refreshInterval = Duration(minutes: 45); // Refresh before 1hr expiry

  static void start() {
    if (_refreshTimer != null && _refreshTimer!.isActive) {
      if (kDebugMode) debugPrint('Session refresh service already running');
      return;
    }

    if (kDebugMode) debugPrint('Starting session refresh service');
    
    _refreshTimer = Timer.periodic(_refreshInterval, (_) async {
      final session = SupabaseService.auth.currentSession;
      if (session == null) {
        if (kDebugMode) debugPrint('No active session to refresh');
        return;
      }

      try {
        if (kDebugMode) debugPrint('Auto-refreshing session...');
        await SupabaseService.auth.refreshSession();
        if (kDebugMode) debugPrint('✅ Session auto-refreshed');
      } catch (e) {
        if (kDebugMode) debugPrint('Session refresh failed: $e');
      }
    });
  }

  static void stop() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    if (kDebugMode) debugPrint('Session refresh service stopped');
  }
}