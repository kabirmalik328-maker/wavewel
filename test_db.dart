import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/core/config/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
  try {
    final client = Supabase.instance.client;
    final res = await client.from('asu_watch_devices').select('id').limit(1);
    print('SUCCESS: Table exists, response: $res');
  } catch (e) {
    print('ERROR: $e');
  }
}
