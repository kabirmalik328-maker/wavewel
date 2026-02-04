import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../database/database_queries.dart';

/// Supabase service singleton
/// Provides centralized access to Supabase client and queries
class SupabaseService {
  static SupabaseService? _instance;
  late final SupabaseClient _client;
  late final ProfileQueries _profileQueries;

  SupabaseService._();

  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  /// Initialize Supabase
  static Future<void> init() async {
    // Validate configuration
    AppConfig.validate();

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );

    // Initialize instance
    instance._client = Supabase.instance.client;
    instance._profileQueries = ProfileQueries(instance._client);
  }

  /// Get Supabase client
  static SupabaseClient get client => instance._client;

  /// Get auth client
  static GoTrueClient get auth => client.auth;

  /// Get storage client
  static SupabaseStorageClient get storage => client.storage;

  /// Get profile queries
  static ProfileQueries get profileQueries => instance._profileQueries;

  // Add more query getters as needed
  // static PostQueries get postQueries => instance._postQueries;
}
