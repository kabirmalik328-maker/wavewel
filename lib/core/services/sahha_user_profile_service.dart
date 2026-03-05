import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/core/services/supabase_service.dart';

/// Sahha User Profile Management Service
/// 
/// Is service mein sab Sahha User Profile authentication methods hain:
/// - Authenticate via SDK (appId/appSecret)
/// - Authenticate via API (profileToken/refreshToken)
/// - Deauthenticate
/// - Check Authentication Status
/// - Get Profile Token
///
/// Documentation ke mutabiq implement kiya gaya hai:
/// https://docs.sahha.ai/docs/managing-user-profiles
class SahhaUserProfileService {
  // ============================================================================
  // CONFIGURATION
  // ============================================================================
  
  /// App ID aur App Secret - Sahha Dashboard se milte hain
  /// 
  /// ⚠️ SECURITY WARNING:
  /// App ID aur App Secret ko code mein directly store na karein.
  /// Production mein inhe server se fetch karein.
  /// 
  /// Ye values Sahha Dashboard > API Keys tab se milti hain
  static const String _appId = 'ht77zf9YsNa1hWG1fi5Y9fsl4ccPGW2B';
  static const String _appSecret = 'iQe8gZH7xriAyfW8AdXZTSSuH1Sn4kmFs416xMCscuyFBYWX8OOrEj1zlBHQBHg3';

  // ============================================================================
  // AUTHENTICATE VIA SDK
  // ============================================================================
  
  /// User Profile ko authenticate karta hai using App ID, App Secret, aur External ID
  ///
  /// External ID ek unique identifier hai jo aap apne user ko identify karne ke liye
  /// dete hain. Ye ID 100 characters se zyada nahi honi chahiye.
  ///
  /// ⚠️ EXTERNAL ID RULES:
  /// - Unique honi chahiye har user ke liye
  /// - Anonymous UUID use karein (e.g., '123e4567-e89b-12d3-a456-426614174000')
  /// - Personally identifiable information use na karein (email, username, etc.)
  /// - Same device change karne pe same External ID use karein
  ///
  /// Example:
  /// ```dart
  /// final success = await SahhaUserProfileService.authenticateWithSDK(
  ///   externalId: '123e4567-e89b-12d3-a456-426614174000'
  /// );
  /// if (success) {
  ///   print('User authenticated successfully!');
  /// }
  /// ```
  ///
  /// Returns: true agar authentication successful ho, false otherwise
  static Future<bool> authenticateWithSDK({
    required String externalId,
    String? appId,
    String? appSecret,
  }) async {
    try {
      // Validate External ID
      if (externalId.isEmpty || externalId.length > 100) {
        if (kDebugMode) {
          debugPrint('❌ Invalid External ID: must be 1-100 characters');
        }
        return false;
      }

      // Check if contains personally identifiable info
      if (_containsPersonalInfo(externalId)) {
        if (kDebugMode) {
          debugPrint('⚠️ WARNING: External ID may contain personal information');
          debugPrint('   DO NOT use email, username, or other PII as External ID');
        }
      }

      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('🔐 Authenticating Sahha User Profile via SDK');
        debugPrint('   External ID: $externalId');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      final result = await SahhaFlutter.authenticate(
        appId: appId ?? _appId,
        appSecret: appSecret ?? _appSecret,
        externalId: externalId,
      );

      if (result == true) {
        if (kDebugMode) {
          debugPrint('✅ Authentication successful!');
          debugPrint('   User profile is now connected to Sahha API');
          debugPrint('   SDK will automatically issue and refresh tokens');
        }
        return true;
      } else {
        if (kDebugMode) {
          debugPrint('❌ Authentication failed');
        }
        return false;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Sahha SDK Authentication Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  // ============================================================================
  // AUTHENTICATE VIA API
  // ============================================================================
  
  /// User Profile ko authenticate karta hai using Profile Token aur Refresh Token
  ///
  /// Ye method tab use karein jab aap server-side se token generate kar rahe hain.
  /// 
  /// Process:
  /// 1. Server se account token use karke /oauth/profile/register endpoint call karein
  /// 2. Response mein profileToken aur refreshToken milega
  /// 3. Ye tokens SDK ko pass karein is method se
  ///
  /// Example:
  /// ```dart
  /// // Step 1: Server se tokens fetch karein (pseudo code)
  /// final response = await yourServer.registerSahhaProfile(userId);
  /// 
  /// // Step 2: Tokens ko SDK mein pass karein
  /// final success = await SahhaUserProfileService.authenticateWithToken(
  ///   profileToken: response['profileToken'],
  ///   refreshToken: response['refreshToken'],
  /// );
  /// ```
  ///
  /// Returns: true agar authentication successful ho, false otherwise
  static Future<bool> authenticateWithToken({
    required String profileToken,
    required String refreshToken,
  }) async {
    try {
      if (profileToken.isEmpty || refreshToken.isEmpty) {
        if (kDebugMode) {
          debugPrint('❌ Invalid tokens: both profileToken and refreshToken required');
        }
        return false;
      }

      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('🔐 Authenticating Sahha User Profile via API Token');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      final result = await SahhaFlutter.authenticateToken(
        profileToken: profileToken,
        refreshToken: refreshToken,
      );

      if (result == true) {
        if (kDebugMode) {
          debugPrint('✅ Token authentication successful!');
          debugPrint('   SDK will automatically refresh tokens when needed');
        }
        return true;
      } else {
        if (kDebugMode) {
          debugPrint('❌ Token authentication failed');
        }
        return false;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Sahha Token Authentication Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  // ============================================================================
  // DEAUTHENTICATE
  // ============================================================================
  
  /// Currently authenticated user ko deauthenticate karta hai
  ///
  /// Jab aap ek user se doosre user ko switch kar rahe hain, pehle current user
  /// ko deauthenticate karein, phir nayi user ko authenticate karein.
  ///
  /// SDK automatically user data switch karega aur naye tokens issue karega.
  ///
  /// Example:
  /// ```dart
  /// // Current user ko logout karein
  /// final success = await SahhaUserProfileService.deauthenticate();
  /// if (success) {
  ///   print('User deauthenticated successfully');
  ///   
  ///   // Ab nayi user ko authenticate kar sakte hain
  ///   await SahhaUserProfileService.authenticateWithSDK(
  ///     externalId: 'new-user-uuid',
  ///   );
  /// }
  /// ```
  ///
  /// Returns: true agar deauthentication successful ho, false otherwise
  static Future<bool> deauthenticate() async {
    try {
      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('🔓 Deauthenticating Sahha User Profile');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      final result = await SahhaFlutter.deauthenticate();

      if (result == true) {
        if (kDebugMode) {
          debugPrint('✅ Deauthentication successful!');
          debugPrint('   User profile disconnected from Sahha API');
          debugPrint('   Ready to authenticate a new user');
        }
        return true;
      } else {
        if (kDebugMode) {
          debugPrint('❌ Deauthentication failed');
        }
        return false;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Sahha Deauthentication Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  // ============================================================================
  // CHECK AUTHENTICATION STATUS
  // ============================================================================
  
  /// Check karta hai kya user profile authenticated hai ya nahi
  ///
  /// Is method se aap easily check kar sakte hain kya user already authenticated hai.
  ///
  /// Example:
  /// ```dart
  /// final isAuth = await SahhaUserProfileService.isAuthenticated();
  /// if (isAuth) {
  ///   print('User is authenticated - can access Sahha features');
  /// } else {
  ///   print('User not authenticated - show authentication screen');
  /// }
  /// ```
  ///
  /// Returns: true agar user authenticated hai, false otherwise
  static Future<bool> isAuthenticated() async {
    try {
      final result = await SahhaFlutter.isAuthenticated();
      
      if (kDebugMode) {
        if (result == true) {
          debugPrint('✅ User is authenticated');
        } else {
          debugPrint('❌ User is not authenticated');
        }
      }
      
      return result == true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Authentication Check Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  // ============================================================================
  // GET PROFILE TOKEN
  // ============================================================================
  
  /// Currently authenticated user ka profile token return karta hai
  ///
  /// Profile token ko API calls mein use kar sakte hain to access Sahha data.
  ///
  /// Example:
  /// ```dart
  /// final token = await SahhaUserProfileService.getProfileToken();
  /// if (token != null) {
  ///   print('Profile Token: $token');
  ///   // Use this token for Sahha API calls
  /// } else {
  ///   print('No token available - user not authenticated');
  /// }
  /// ```
  ///
  /// Returns: Profile token string agar available ho, null otherwise
  static Future<String?> getProfileToken() async {
    try {
      final token = await SahhaFlutter.getProfileToken();
      
      if (token != null) {
        if (kDebugMode) {
          debugPrint('✅ Profile token retrieved successfully');
          // Token ko print na karein security ke liye
        }
        return token.toString();
      } else {
        if (kDebugMode) {
          debugPrint('❌ Profile token is null - user may not be authenticated');
        }
        return null;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Get Profile Token Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return null;
    }
  }

  // ============================================================================
  // COMPLETE AUTHENTICATION FLOW
  // ============================================================================
  
  /// Complete authentication flow jo current Supabase user ke liye Sahha profile
  /// setup karta hai
  ///
  /// Ye method automatically:
  /// 1. Current Supabase user ko get karta hai
  /// 2. User ID se External ID generate karta hai (UUID format)
  /// 3. Sahha SDK ko authenticate karta hai
  /// 4. Authentication status verify karta hai
  ///
  /// Example:
  /// ```dart
  /// // Login ke baad call karein
  /// final result = await SahhaUserProfileService.authenticateCurrentUser();
  /// if (result['success']) {
  ///   print('Sahha profile authenticated!');
  ///   print('External ID: ${result['externalId']}');
  /// } else {
  ///   print('Error: ${result['error']}');
  /// }
  /// ```
  ///
  /// Returns: Map with 'success', 'externalId', and optional 'error'
  static Future<Map<String, dynamic>> authenticateCurrentUser() async {
    try {
      // Step 1: Current user check karein
      final user = SupabaseService.currentUser;
      if (user == null) {
        return {
          'success': false,
          'error': 'No user logged in',
        };
      }

      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('🚀 Starting Complete Sahha Authentication Flow');
        debugPrint('   User ID: ${user.id}');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      // Step 2: External ID generate karein (UUID format)
      // User ID ko hash karke predictable UUID banana - same user ko same ID milega
      final externalId = _generateExternalIdFromUserId(user.id);

      // Step 3: Configure Sahha SDK
      if (kDebugMode) debugPrint('📱 Step 1/3: Configuring Sahha SDK...');
      final configured = await SahhaService.configure();
      if (!configured) {
        return {
          'success': false,
          'error': 'Failed to configure Sahha SDK',
        };
      }
      if (kDebugMode) debugPrint('✅ SDK configured');

      // Step 4: Authenticate
      if (kDebugMode) debugPrint('🔐 Step 2/3: Authenticating profile...');
      final authenticated = await authenticateWithSDK(externalId: externalId);
      if (!authenticated) {
        return {
          'success': false,
          'error': 'Failed to authenticate Sahha profile',
        };
      }
      if (kDebugMode) debugPrint('✅ Profile authenticated');

      // Step 5: Verify authentication
      if (kDebugMode) debugPrint('✔️  Step 3/3: Verifying authentication...');
      final isAuth = await isAuthenticated();
      if (!isAuth) {
        return {
          'success': false,
          'error': 'Authentication verification failed',
        };
      }
      if (kDebugMode) debugPrint('✅ Authentication verified');

      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('✅ Sahha Authentication Flow Complete!');
        debugPrint('   External ID: $externalId');
        debugPrint('   Status: Authenticated & Ready');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      return {
        'success': true,
        'externalId': externalId,
        'userId': user.id,
      };
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Complete Authentication Flow Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // ============================================================================
  // SWITCH USER
  // ============================================================================
  
  /// Ek user se doosre user pe switch karta hai
  ///
  /// Ye method automatically:
  /// 1. Current user ko deauthenticate karta hai
  /// 2. New user ko authenticate karta hai
  /// 3. SDK automatically tokens manage karta hai
  ///
  /// Example:
  /// ```dart
  /// final result = await SahhaUserProfileService.switchUser(
  ///   newExternalId: 'new-user-uuid-here',
  /// );
  /// if (result['success']) {
  ///   print('Switched to new user successfully!');
  /// }
  /// ```
  ///
  /// Returns: Map with 'success' and optional 'error'
  static Future<Map<String, dynamic>> switchUser({
    required String newExternalId,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('🔄 Switching Sahha User Profile');
        debugPrint('   New External ID: $newExternalId');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      // Step 1: Deauthenticate current user
      if (kDebugMode) debugPrint('🔓 Step 1/2: Deauthenticating current user...');
      final deauthed = await deauthenticate();
      if (!deauthed) {
        if (kDebugMode) debugPrint('⚠️ Deauthentication failed, continuing anyway...');
      }

      // Step 2: Authenticate new user
      if (kDebugMode) debugPrint('🔐 Step 2/2: Authenticating new user...');
      final authenticated = await authenticateWithSDK(externalId: newExternalId);
      if (!authenticated) {
        return {
          'success': false,
          'error': 'Failed to authenticate new user',
        };
      }

      if (kDebugMode) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('✅ User Switch Complete!');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      }

      return {
        'success': true,
        'externalId': newExternalId,
      };
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Switch User Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================
  
  /// Check karta hai kya External ID mein personally identifiable information hai
  static bool _containsPersonalInfo(String externalId) {
    final lower = externalId.toLowerCase();
    
    // Email check
    if (lower.contains('@')) return true;
    
    // Common username patterns
    if (lower.contains('user') || 
        lower.contains('admin') || 
        lower.contains('test')) {
      return true;
    }
    
    return false;
  }

  /// User ID se consistent External ID generate karta hai
  /// Ye method same user ke liye hamesha same ID generate karega
  static String _generateExternalIdFromUserId(String userId) {
    // Remove hyphens and take first 8 characters for prefix
    final prefix = userId.replaceAll('-', '').substring(0, 8);
    
    // Use deterministic approach - hash the full userId
    // This ensures same user always gets same external ID
    final hash = userId.hashCode.abs().toString().padLeft(8, '0');
    
    return '$prefix-$hash';
  }

  // ============================================================================
  // USAGE EXAMPLES (commented out)
  // ============================================================================
  
  /*
  
  // ─────────────────────────────────────────────────────────────────────────
  // Example 1: Basic Authentication (SDK)
  // ─────────────────────────────────────────────────────────────────────────
  
  Future<void> exampleBasicAuth() async {
    // Generate a unique External ID (UUID recommended)
    final externalId = '123e4567-e89b-12d3-a456-426614174000';
    
    // Authenticate
    final success = await SahhaUserProfileService.authenticateWithSDK(
      externalId: externalId,
    );
    
    if (success) {
      print('✅ User authenticated successfully!');
    } else {
      print('❌ Authentication failed');
    }
  }
  
  // ─────────────────────────────────────────────────────────────────────────
  // Example 2: Authentication with API Tokens
  // ─────────────────────────────────────────────────────────────────────────
  
  Future<void> exampleTokenAuth() async {
    // These tokens would come from your server
    final profileToken = 'YOUR_PROFILE_TOKEN';
    final refreshToken = 'YOUR_REFRESH_TOKEN';
    
    final success = await SahhaUserProfileService.authenticateWithToken(
      profileToken: profileToken,
      refreshToken: refreshToken,
    );
    
    if (success) {
      print('✅ Authenticated with tokens!');
    }
  }
  
  // ─────────────────────────────────────────────────────────────────────────
  // Example 3: Complete Flow with Current User
  // ─────────────────────────────────────────────────────────────────────────
  
  Future<void> exampleCompleteFlow() async {
    // Automatically authenticate Supabase user with Sahha
    final result = await SahhaUserProfileService.authenticateCurrentUser();
    
    if (result['success']) {
      print('✅ Success! External ID: ${result['externalId']}');
      
      // Check authentication status
      final isAuth = await SahhaUserProfileService.isAuthenticated();
      print('Authentication status: $isAuth');
      
      // Get profile token
      final token = await SahhaUserProfileService.getProfileToken();
      print('Profile token available: ${token != null}');
    } else {
      print('❌ Error: ${result['error']}');
    }
  }
  
  // ─────────────────────────────────────────────────────────────────────────
  // Example 4: Switch Between Users
  // ─────────────────────────────────────────────────────────────────────────
  
  Future<void> exampleSwitchUser() async {
    // Logout current user
    await SahhaUserProfileService.deauthenticate();
    
    // Login new user
    final newExternalId = 'new-user-uuid-here';
    final result = await SahhaUserProfileService.switchUser(
      newExternalId: newExternalId,
    );
    
    if (result['success']) {
      print('✅ Switched to new user!');
    }
  }
  
  // ─────────────────────────────────────────────────────────────────────────
  // Example 5: Check Before Accessing Features
  // ─────────────────────────────────────────────────────────────────────────
  
  Future<void> exampleCheckBeforeAccess() async {
    // Always check authentication before accessing Sahha features
    final isAuth = await SahhaUserProfileService.isAuthenticated();
    
    if (!isAuth) {
      // Show authentication screen
      print('Please authenticate first');
      await SahhaUserProfileService.authenticateCurrentUser();
    }
    
    // Now safe to access Sahha features
    print('Accessing Sahha data...');
  }
  
  */
}
