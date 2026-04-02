import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';

class SahhaUserProfileService {
  static const String _appId = 'ht77zf9YsNa1hWG1fi5Y9fsl4ccPGW2B';
  static const String _appSecret =
      'iQe8gZH7xriAyfW8AdXZTSSuH1Sn4kmFs416xMCscuyFBYWX8OOrEj1zlBHQBHg3';

  static Future<bool> authenticateWithSDK({
    required String externalId,
    String? appId,
    String? appSecret,
  }) async {
    try {
      if (externalId.isEmpty || externalId.length > 100) {
        if (kDebugMode) {
          debugPrint('âŒ Invalid External ID: must be 1-100 characters');
        }
        return false;
      }

      if (_containsPersonalInfo(externalId)) {
        if (kDebugMode) {
          debugPrint(
            'âš ï¸ WARNING: External ID may contain personal information',
          );
          debugPrint(
            '   DO NOT use email, username, or other PII as External ID',
          );
        }
      }

      if (kDebugMode) {
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
        debugPrint('ðŸ” Authenticating Sahha User Profile via SDK');
        debugPrint('   External ID: $externalId');
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
      }

      final result = await SahhaFlutter.authenticate(
        appId: appId ?? _appId,
        appSecret: appSecret ?? _appSecret,
        externalId: externalId,
      );

      if (result == true) {
        if (kDebugMode) {
          debugPrint('âœ… Authentication successful!');
          debugPrint('   User profile is now connected to Sahha API');
          debugPrint('   SDK will automatically issue and refresh tokens');
        }
        return true;
      } else {
        if (kDebugMode) {
          debugPrint('âŒ Authentication failed');
        }
        return false;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ Sahha SDK Authentication Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  static Future<bool> authenticateWithToken({
    required String profileToken,
    required String refreshToken,
  }) async {
    try {
      if (profileToken.isEmpty || refreshToken.isEmpty) {
        if (kDebugMode) {
          debugPrint(
            'âŒ Invalid tokens: both profileToken and refreshToken required',
          );
        }
        return false;
      }

      if (kDebugMode) {
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
        debugPrint('ðŸ” Authenticating Sahha User Profile via API Token');
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
      }

      final result = await SahhaFlutter.authenticateToken(
        profileToken: profileToken,
        refreshToken: refreshToken,
      );

      if (result == true) {
        if (kDebugMode) {
          debugPrint('âœ… Token authentication successful!');
          debugPrint('   SDK will automatically refresh tokens when needed');
        }
        return true;
      } else {
        if (kDebugMode) {
          debugPrint('âŒ Token authentication failed');
        }
        return false;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ Sahha Token Authentication Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  static Future<bool> deauthenticate() async {
    try {
      if (kDebugMode) {
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
        debugPrint('ðŸ”“ Deauthenticating Sahha User Profile');
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
      }

      final result = await SahhaFlutter.deauthenticate();

      if (result == true) {
        if (kDebugMode) {
          debugPrint('âœ… Deauthentication successful!');
          debugPrint('   User profile disconnected from Sahha API');
          debugPrint('   Ready to authenticate a new user');
        }
        return true;
      } else {
        if (kDebugMode) {
          debugPrint('âŒ Deauthentication failed');
        }
        return false;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ Sahha Deauthentication Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  static Future<bool> isAuthenticated() async {
    try {
      final result = await SahhaFlutter.isAuthenticated();

      if (kDebugMode) {
        if (result == true) {
          debugPrint('âœ… User is authenticated');
        } else {
          debugPrint('âŒ User is not authenticated');
        }
      }

      return result == true;
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ Authentication Check Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return false;
    }
  }

  static Future<String?> getProfileToken() async {
    try {
      final token = await SahhaFlutter.getProfileToken();

      if (token != null) {
        if (kDebugMode) {
          debugPrint('âœ… Profile token retrieved successfully');
        }
        return token.toString();
      } else {
        if (kDebugMode) {
          debugPrint('âŒ Profile token is null - user may not be authenticated');
        }
        return null;
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ Get Profile Token Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return null;
    }
  }

  static Future<Map<String, dynamic>> authenticateCurrentUser() async {
    try {
      final user = SupabaseService.currentUser;
      if (user == null) {
        return {'success': false, 'error': 'No user logged in'};
      }

      if (kDebugMode) {
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
        debugPrint('ðŸš€ Starting Complete Sahha Authentication Flow');
        debugPrint('   User ID: ${user.id}');
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
      }

      final externalId = _generateExternalIdFromUserId(user.id);

      if (kDebugMode) debugPrint('ðŸ“± Step 1/3: Configuring Sahha SDK...');
      final configured = await SahhaDataService.configure();
      if (!configured) {
        return {'success': false, 'error': 'Failed to configure Sahha SDK'};
      }
      if (kDebugMode) debugPrint('âœ… SDK configured');

      if (kDebugMode) debugPrint('ðŸ” Step 2/3: Authenticating profile...');
      final authenticated = await authenticateWithSDK(externalId: externalId);
      if (!authenticated) {
        return {
          'success': false,
          'error': 'Failed to authenticate Sahha profile',
        };
      }
      if (kDebugMode) debugPrint('âœ… Profile authenticated');

      if (kDebugMode) debugPrint('âœ”ï¸  Step 3/3: Verifying authentication...');
      final isAuth = await isAuthenticated();
      if (!isAuth) {
        return {
          'success': false,
          'error': 'Authentication verification failed',
        };
      }
      if (kDebugMode) debugPrint('âœ… Authentication verified');

      if (kDebugMode) {
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
        debugPrint('âœ… Sahha Authentication Flow Complete!');
        debugPrint('   External ID: $externalId');
        debugPrint('   Status: Authenticated & Ready');
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
      }

      return {'success': true, 'externalId': externalId, 'userId': user.id};
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ Complete Authentication Flow Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> switchUser({
    required String newExternalId,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
        debugPrint('ðŸ”„ Switching Sahha User Profile');
        debugPrint('   New External ID: $newExternalId');
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
      }

      if (kDebugMode) {
        debugPrint('ðŸ”“ Step 1/2: Deauthenticating current user...');
      }
      final deauthed = await deauthenticate();
      if (!deauthed) {
        if (kDebugMode) {
          debugPrint('âš ï¸ Deauthentication failed, continuing anyway...');
        }
      }

      if (kDebugMode) debugPrint('ðŸ” Step 2/2: Authenticating new user...');
      final authenticated = await authenticateWithSDK(
        externalId: newExternalId,
      );
      if (!authenticated) {
        return {'success': false, 'error': 'Failed to authenticate new user'};
      }

      if (kDebugMode) {
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
        debugPrint('âœ… User Switch Complete!');
        debugPrint('â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”â”');
      }

      return {'success': true, 'externalId': newExternalId};
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('âŒ Switch User Error: $e');
        debugPrintStack(stackTrace: st);
      }
      return {'success': false, 'error': e.toString()};
    }
  }

  static bool _containsPersonalInfo(String externalId) {
    final lower = externalId.toLowerCase();

    if (lower.contains('@')) return true;

    if (lower.contains('user') ||
        lower.contains('admin') ||
        lower.contains('test')) {
      return true;
    }

    return false;
  }

  static String _generateExternalIdFromUserId(String userId) {
    final prefix = userId.replaceAll('-', '').substring(0, 8);

    final hash = userId.hashCode.abs().toString().padLeft(8, '0');

    return '$prefix-$hash';
  }
}
