// Service Layer - Business logic and coordination
// Location: lib/features/auth/service/auth_service.dart

import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../shared/services/supabase_service.dart';
import '../model/auth_models.dart';
import '../repository/auth_repository.dart';

class AuthService {
  final AuthRepository _repository;

  AuthService(this._repository);

  // ==================== Provider Detection ====================

  /// Detect authentication provider from user object
  AuthProviderType detectProvider(User user) {
    final identities = user.identities;
    if (identities != null && identities.isNotEmpty) {
      final p = identities.first.provider.toLowerCase();
      if (p == 'google') return AuthProviderType.google;
      if (p == 'apple') return AuthProviderType.apple;
      if (p == 'email') return AuthProviderType.email;
    }
    final providers = user.appMetadata['providers'] as List<dynamic>?;
    if (providers != null) {
      if (providers.contains('google')) return AuthProviderType.google;
      if (providers.contains('apple')) return AuthProviderType.apple;
      if (providers.contains('email')) return AuthProviderType.email;
    }
    return AuthProviderType.unknown;
  }

  /// Check if a token is a JWT
  bool isJwtToken(String token) => token.split('.').length == 3;

  // ==================== Session Token Management ====================

  /// Create TokenData from Session
  TokenData createTokenDataFromSession(Session session, User user) {
    final at = session.accessToken.trim();
    final rt = session.refreshToken?.trim();
    final provider = detectProvider(user);

    return TokenData(
      accessToken: at.isNotEmpty ? at : null,
      refreshToken:
          (rt != null && rt.isNotEmpty && rt.length >= 20 && !isJwtToken(rt))
          ? rt
          : null,
      email: user.email ?? '',
      provider: provider,
      savedAt: DateTime.now(),
    );
  }

  /// Save session tokens to storage
  Future<void> saveSessionTokens(Session session) async {
    final user = session.user;
    final tokenData = createTokenDataFromSession(session, user);

    if (tokenData.accessToken == null || tokenData.accessToken!.isEmpty) {
      if (kDebugMode) debugPrint('âš ï¸ Empty access token, skipping save');
      return;
    }

    await _repository.saveTokens(tokenData);
  }

  // ==================== Session Restoration ====================

  /// Restore session from stored biometric tokens
  Future<bool> restoreSessionFromBiometric() async {
    try {
      if (kDebugMode) debugPrint('=== restoreSessionFromBiometric START ===');

      // First, try to restore from the persisted Supabase session string that
      // is stored by the biometric provider.
      final storage = const FlutterSecureStorage();
      const persistedKey = 'biometric_persisted_session';
      final persisted = await storage.read(key: persistedKey);
      if (persisted != null && persisted.isNotEmpty) {
        if (kDebugMode) {
          debugPrint('âœ… Found persisted session string for biometric restore');
        }
        try {
          await SupabaseService.auth.recoverSession(persisted);
          final session = SupabaseService.auth.currentSession;
          if (session != null) {
            await saveSessionTokens(session);
            return true;
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('âŒ Failed to recover session from persisted string: $e');
          }
        }
      }

      final tokenData = await _repository.getStoredTokens();

      if (tokenData == null) {
        if (kDebugMode) debugPrint('âŒ No stored tokens found');
        return false;
      }

      // Check if tokens are too old
      if (tokenData.isExpired) {
        if (kDebugMode) debugPrint('âŒ Stored tokens too old, clearing');
        await _repository.clearTokens();
        return false;
      }

      // Check if we already have a valid session
      final currentSession = _repository.getCurrentSession();
      if (currentSession != null && _repository.getCurrentUser() != null) {
        if (kDebugMode) debugPrint('âœ… Session still alive in memory');
        return true;
      }

      if (kDebugMode) debugPrint('Stored provider: ${tokenData.provider}');

      // Email users - only restore with real refresh tokens
      if (tokenData.provider == AuthProviderType.email) {
        if (!tokenData.hasValidRefreshToken) {
          if (kDebugMode) debugPrint('âŒ Email user but no valid refresh token');
          return false;
        }

        // Verify it's not a JWT (real refresh tokens aren't JWTs)
        if (isJwtToken(tokenData.refreshToken!)) {
          if (kDebugMode) {
            debugPrint('âŒ Stored "refresh token" is actually a JWT, clearing');
          }
          await _repository.clearTokens();
          return false;
        }

        if (kDebugMode) {
          debugPrint('Email user â†’ attempting restore with refreshToken');
        }
        return await _restoreWithRefreshToken(tokenData.refreshToken!);
      }

      // OAuth users - require re-authentication
      if (tokenData.provider == AuthProviderType.google ||
          tokenData.provider == AuthProviderType.apple) {
        if (kDebugMode) {
          debugPrint('â„¹ï¸ OAuth user detected (${tokenData.provider})');
          debugPrint('   OAuth sessions cannot be restored from stored tokens');
          debugPrint('   User will need to re-authenticate');
        }
        await _repository.clearTokens();
        return false;
      }

      if (kDebugMode) {
        debugPrint('âŒ Unknown provider or no valid restoration path');
      }
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('âŒ restoreSessionFromBiometric error: $e');
      await _repository.clearTokens();
      return false;
    }
  }

  /// Restore session using refresh token
  Future<bool> _restoreWithRefreshToken(String refreshToken) async {
    if (kDebugMode) debugPrint('Restoring with refreshTokenâ€¦');
    try {
      final response = await _repository.refreshSessionWithToken(refreshToken);
      await Future.delayed(const Duration(milliseconds: 500));

      final user = response.user;
      if (user != null) {
        if (kDebugMode) debugPrint('âœ… Restored session for ${user.email}');
        if (response.session != null) {
          await saveSessionTokens(response.session!);
        }
        return true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('âŒ refreshToken restore failed: $e');
      await _repository.clearTokens();
    }
    return false;
  }

  // ==================== Session Refresh ====================

  /// Refresh current session
  Future<bool> refreshCurrentSession() async {
    try {
      final currentSession = _repository.getCurrentSession();

      if (currentSession?.refreshToken != null) {
        final rt = currentSession!.refreshToken!;
        if (isJwtToken(rt)) {
          if (kDebugMode) {
            debugPrint('Refresh token is JWT, session needs re-auth');
          }
          return false;
        }

        await _repository.refreshCurrentSession();
        final session = _repository.getCurrentSession();
        if (session != null) await saveSessionTokens(session);
        return _repository.getCurrentUser() != null;
      } else {
        if (kDebugMode) debugPrint('No refresh token available');
        return false;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Session refresh failed: $e');
      return false;
    }
  }

  /// Sync session on app start
  Future<void> syncSessionOnStart() async {
    try {
      final session = _repository.getCurrentSession();
      if (session != null) {
        await saveSessionTokens(session);

        final rt = session.refreshToken;
        if (rt != null && rt.length >= 20 && !isJwtToken(rt)) {
          if (kDebugMode) debugPrint('Refreshing session on start...');
          await _repository.refreshCurrentSession();
        } else if (kDebugMode) {
          debugPrint('No refresh token, skipping auto-refresh');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Session sync failed: $e');
    }
  }

  // ==================== User Profile Management ====================

  /// Upsert user profile
  Future<void> upsertProfile(User user) async {
    try {
      await SupabaseService.client.from('profiles').upsert({
        'id': user.id,
        'email': user.email,
        'full_name':
            user.userMetadata?['full_name'] ?? user.userMetadata?['name'],
        'avatar_url':
            user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'],
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');

      // Generate Afia ID if not exists
      await _generateAfiaIdIfNeeded(user.id);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to upsert profile: $e');
    }
  }

  /// Generate Afia ID if not exists
  Future<void> _generateAfiaIdIfNeeded(String userId) async {
    try {
      final existing = await SupabaseService.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      final currentAfia = existing['afia_id'];
      if (currentAfia == null || currentAfia.toString().trim().isEmpty) {
        String makeAfiaId() {
          final rnd = Random.secure();
          final n = rnd.nextInt(9000000) + 1000000;
          return '$n';
        }

        String candidate = makeAfiaId();
        var tries = 0;
        while (tries < 6) {
          final exists = await SupabaseService.client
              .from('profiles')
              .select('id')
              .eq('afia_id', candidate)
              .limit(1);

          if (exists.isEmpty) {
            try {
              await SupabaseService.client
                  .from('profiles')
                  .update({'afia_id': candidate})
                  .eq('id', userId);
              break;
            } catch (_) {}
          }
          candidate = makeAfiaId();
          tries++;
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Afia ID generation failed: $e');
    }
  }

  /// Upsert user agreements (terms & conditions)
  Future<void> upsertUserAgreement(String userId) async {
    try {
      await SupabaseService.client.from('user_agreements').insert({
        'user_id': userId,
        'agreement_type': 'terms_and_conditions',
        'accepted': true,
        'accepted_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to save user agreement: $e');
    }
  }

  // ==================== Wait for Authentication ====================

  /// Wait for signed in user (for OAuth flow)
  Future<bool> waitForSignedInUser({
    Duration timeout = const Duration(seconds: 15),
    required bool Function() isOAuthInProgress,
  }) async {
    final start = DateTime.now();
    var consecutiveChecks = 0;

    while (DateTime.now().difference(start) < timeout) {
      final user = _repository.getCurrentUser();
      final session = _repository.getCurrentSession();

      if (user != null && session != null) {
        consecutiveChecks++;
        if (consecutiveChecks >= 2) {
          if (kDebugMode) debugPrint('âœ… User authenticated and stable');
          return true;
        }
        await Future.delayed(const Duration(milliseconds: 200));
        continue;
      }

      consecutiveChecks = 0;

      if (!isOAuthInProgress() && user == null) {
        if (kDebugMode) {
          debugPrint('âš ï¸ OAuth not in progress and no user - aborting wait');
        }
        return false;
      }

      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (kDebugMode) debugPrint('â±ï¸ waitForSignedInUser timeout');
    return false;
  }

  // ==================== Biometric Token Retrieval ====================

  /// Get biometric token for biometric authentication
  Future<String?> getBiometricToken() async {
    if (kDebugMode) debugPrint('=== getBiometricToken START ===');

    final currentSession = _repository.getCurrentSession();
    if (currentSession != null) {
      final at = currentSession.accessToken.trim();
      final rt = currentSession.refreshToken?.trim();

      if (kDebugMode) {
        debugPrint(
          'Current session: at.len=${at.length}, rt.len=${rt?.length}',
        );
      }

      // Prefer real refresh tokens
      if (rt != null && rt.length >= 20 && !isJwtToken(rt)) {
        if (kDebugMode) debugPrint('âœ… Using real refreshToken from session');
        await saveSessionTokens(currentSession);
        return rt;
      }

      // For OAuth, return access token
      if (at.length >= 100) {
        if (kDebugMode) debugPrint('âœ… Using accessToken from session (OAuth)');
        await saveSessionTokens(currentSession);
        return at;
      }
    }

    // Try stored refresh token
    final tokenData = await _repository.getStoredTokens();
    if (tokenData != null && tokenData.hasValidRefreshToken) {
      if (kDebugMode) {
        debugPrint(
          'âœ… Using stored refresh token, length: ${tokenData.refreshToken!.length}',
        );
      }
      return tokenData.refreshToken;
    }

    if (kDebugMode) debugPrint('âŒ No valid token available for biometric');
    return null;
  }
}
