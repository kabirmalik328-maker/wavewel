import 'package:flutter/foundation.dart';



class AppConfig {
  
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  }

  static void validate() {
    if (!isConfigured) {
      if (kDebugMode) {
        print('⚠️ Warning: Supabase credentials not configured');
        print('Please set SUPABASE_URL and SUPABASE_ANON_KEY');
      }
      throw Exception('Supabase configuration is missing');
    }
  }
}
