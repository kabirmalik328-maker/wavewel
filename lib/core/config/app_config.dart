import 'package:flutter/foundation.dart';

class AppConfig {
  // ═══════════════════════════════════════════════════════════════════════════
  // 🔐 SUPABASE CONFIGURATION
  // ═══════════════════════════════════════════════════════════════════════════
  // Replace these with your actual Supabase project credentials
  // Find them at: https://supabase.com/dashboard/project/YOUR_PROJECT/settings/api
  
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://riecxbsnasrfsatbuvfb.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_tlyOD4UODMIkYXEa36r_jQ_C4421E7i',
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // 🔗 REDIRECT CONFIGURATION
  // ═══════════════════════════════════════════════════════════════════════════
  // These must match your Supabase Auth Settings > URL Configuration
  // Site URL: afiawellness://
  // Redirect URLs:
  //   - afiawellness://login-callback
  //   - https://riecxbsnasrfsatbuvfb.supabase.co/auth/v1/callback
  
  static const String authCallbackUrlScheme = 'afiawellness';
  
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty && 
           supabaseAnonKey.isNotEmpty &&
           supabaseAnonKey != 'sb_publishable_tlyOD4UODMIkYXEa36r_jQ_C4421E7i';
  }

  static void validate() {
    if (!isConfigured) {
      if (kDebugMode) {
        print('⚠️ Warning: Supabase credentials not configured');
        print('Please update SUPABASE_ANON_KEY in lib/core/config/app_config.dart');
        print('Current URL: $supabaseUrl');
      }
      throw Exception('Supabase configuration is missing - please add your SUPABASE_ANON_KEY');
    }
  }
}
