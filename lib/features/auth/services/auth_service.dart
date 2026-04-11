// Service Layer - Business logic and coordination
// Location: lib/features/auth/service/auth_service.dart

import 'dart:math';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../shared/services/supabase_service.dart';
import '../model/auth_models.dart';
import '../repository/auth_repository.dart';

class AuthService {
  static const _biometricSavedEmailKey = 'biometric_saved_email';
  static const _biometricSavedAccessKey = 'biometric_saved_access_token';
  static const _biometricSavedRefreshKey = 'biometric_saved_refresh_token';
  static const _biometricPersistedSessionKey = 'biometric_persisted_session';

  final AuthRepository _repository;

  AuthService(this._repository);

  String? _normalizeEmail(String? value) {
    if (value == null) return null;
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    return normalized;
  }

  String? _extractEmailFromUser(User user) {
    final direct = _normalizeEmail(user.email);
    if (direct != null) return direct;

    final userMetadataEmail = user.userMetadata?['email'];
    if (userMetadataEmail != null) {
      final normalized = _normalizeEmail(userMetadataEmail.toString());
      if (normalized != null) return normalized;
    }

    final appMetadataEmail = user.appMetadata['email'];
    if (appMetadataEmail != null) {
      final normalized = _normalizeEmail(appMetadataEmail.toString());
      if (normalized != null) return normalized;
    }

    return null;
  }

  // ==================== Provider Detection ====================

  /// Detect authentication provider from user object
  AuthProviderType detectProvider(User user) {
    final detectedProviders = <String>{};

    void addProvider(dynamic value) {
      if (value == null) return;
      final normalized = value.toString().trim().toLowerCase();
      if (normalized.isEmpty) return;
      detectedProviders.add(normalized);
    }

    final identities = user.identities;
    if (identities != null && identities.isNotEmpty) {
      for (final identity in identities) {
        addProvider(identity.provider);
      }
    }

    final providers = user.appMetadata['providers'];
    if (providers is List) {
      for (final provider in providers) {
        addProvider(provider);
      }
    }

    addProvider(user.appMetadata['provider']);

    if (detectedProviders.contains('google')) return AuthProviderType.google;
    if (detectedProviders.contains('apple')) return AuthProviderType.apple;
    if (detectedProviders.contains('email')) return AuthProviderType.email;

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
    final resolvedEmail = _extractEmailFromUser(user) ?? '';

    return TokenData(
      accessToken: at.isNotEmpty ? at : null,
      refreshToken:
          (rt != null && rt.isNotEmpty && rt.length >= 20 && !isJwtToken(rt))
          ? rt
          : null,
      email: resolvedEmail,
      provider: provider,
      savedAt: DateTime.now(),
    );
  }

  /// Save session tokens to storage
  Future<void> saveSessionTokens(Session session) async {
    final user = session.user;
    final tokenData = createTokenDataFromSession(session, user);

    if (tokenData.accessToken == null || tokenData.accessToken!.isEmpty) {
      if (kDebugMode) debugPrint('Empty access token, skipping save');
      return;
    }

    await _repository.saveTokens(tokenData);
    // Keep secure biometric vault in sync after Google/OAuth or any token refresh
    // so biometric unlock does not rely on a stale persisted session.
    await _refreshBiometricSnapshot(session);
  }

  Future<TokenData?> _getStoredBiometricTokenData() async {
    try {
      final storage = const FlutterSecureStorage();
      final email = await storage.read(key: _biometricSavedEmailKey);
      final accessToken = await storage.read(key: _biometricSavedAccessKey);
      final refreshToken = await storage.read(key: _biometricSavedRefreshKey);

      if ((email == null || email.trim().isEmpty) &&
          (accessToken == null || accessToken.trim().isEmpty) &&
          (refreshToken == null || refreshToken.trim().isEmpty)) {
        return null;
      }

      return TokenData(
        email: email?.trim(),
        accessToken: accessToken?.trim(),
        refreshToken: refreshToken?.trim(),
        provider: await getSavedProviderType(),
        savedAt: DateTime.now(),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to read stored biometric token data: $e');
      }
      return null;
    }
  }

  Future<void> _refreshBiometricSnapshot(Session session) async {
    try {
      final storage = const FlutterSecureStorage();
      final isEnabled = await storage.read(key: 'biometric_enabled') == 'true';
      final isExplicit =
          await storage.read(key: 'biometric_explicitly_enabled') == 'true';
      if (!isEnabled || !isExplicit) {
        if (kDebugMode) {
          debugPrint(
            'Biometrics not fully enabled, skipping snapshot refresh',
          );
        }
        return;
      }
      
      final email = _extractEmailFromUser(session.user);
      final accessToken = session.accessToken.trim();
      final refreshToken = session.refreshToken?.trim();
      final persisted = jsonEncode(session.toJson());

      if (email != null && email.isNotEmpty) {
        await storage.write(key: _biometricSavedEmailKey, value: email);
      }

      if (accessToken.isNotEmpty) {
        await storage.write(key: _biometricSavedAccessKey, value: accessToken);
      }

      if (refreshToken != null && refreshToken.isNotEmpty) {
        await storage.write(
          key: _biometricSavedRefreshKey,
          value: refreshToken,
        );
      }

      if (persisted.isNotEmpty) {
        await storage.write(
          key: _biometricPersistedSessionKey,
          value: persisted,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to refresh biometric snapshot: $e');
      }
    }
  }

  AuthProviderType _extractProviderFromPersistedSession(String persisted) {
    try {
      final decoded = jsonDecode(persisted);
      final detectedProviders = <String>{};

      void collect(dynamic node) {
        if (node is Map) {
          final providerValue = node['provider'];
          if (providerValue != null) {
            final normalized = providerValue.toString().trim().toLowerCase();
            if (normalized.isNotEmpty) {
              detectedProviders.add(normalized);
            }
          }

          final providersValue = node['providers'];
          if (providersValue is List) {
            for (final p in providersValue) {
              final normalized = p.toString().trim().toLowerCase();
              if (normalized.isNotEmpty) {
                detectedProviders.add(normalized);
              }
            }
          }

          for (final value in node.values) {
            collect(value);
          }
        } else if (node is List) {
          for (final value in node) {
            collect(value);
          }
        }
      }

      collect(decoded);

      if (detectedProviders.contains('google')) return AuthProviderType.google;
      if (detectedProviders.contains('apple')) return AuthProviderType.apple;
      if (detectedProviders.contains('email')) return AuthProviderType.email;
    } catch (_) {}

    return AuthProviderType.unknown;
  }

  Future<AuthProviderType> getSavedProviderType() async {
    final repositoryProvider = await _repository.getSavedProviderType();
    if (repositoryProvider != AuthProviderType.unknown) {
      return repositoryProvider;
    }

    try {
      final storage = const FlutterSecureStorage();
      final persisted = await storage.read(key: _biometricPersistedSessionKey);
      if (persisted != null && persisted.isNotEmpty) {
        final inferred = _extractProviderFromPersistedSession(persisted);
        if (inferred != AuthProviderType.unknown) {
          return inferred;
        }
      }
    } catch (_) {}

    return AuthProviderType.unknown;
  }

  String? _extractRefreshTokenFromPersistedSession(String persisted) {
    try {
      final decoded = jsonDecode(persisted);
      String? findRefreshToken(dynamic node) {
        if (node is Map) {
          final direct =
              (node['refresh_token'] ?? node['refreshToken'])?.toString();
          if (direct != null && direct.trim().isNotEmpty) {
            return direct.trim();
          }

          for (final value in node.values) {
            final nested = findRefreshToken(value);
            if (nested != null) {
              return nested;
            }
          }
        } else if (node is List) {
          for (final value in node) {
            final nested = findRefreshToken(value);
            if (nested != null) {
              return nested;
            }
          }
        }

        return null;
      }

      return findRefreshToken(decoded);
    } catch (_) {}

    return null;
  }

  bool _isInvalidRefreshTokenError(Object error) {
    if (error is AuthApiException) {
      final code = error.code?.toLowerCase() ?? '';
      final message = error.message.toLowerCase();
      return code == 'refresh_token_not_found' ||
          message.contains('invalid refresh token') ||
          message.contains('refresh token not found');
    }

    final text = error.toString().toLowerCase();
    return text.contains('refresh_token_not_found') ||
        text.contains('invalid refresh token') ||
        text.contains('refresh token not found');
  }

  Future<void> _clearInvalidStoredSessionArtifacts({
    bool clearRepositoryTokens = false,
  }) async {
    try {
      final storage = const FlutterSecureStorage();
      await storage.delete(key: _biometricPersistedSessionKey);
      await storage.delete(key: _biometricSavedRefreshKey);
      await storage.delete(key: _biometricSavedAccessKey);
      if (clearRepositoryTokens) {
        await _repository.clearTokens();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to clear invalid stored session artifacts: $e');
      }
    }
  }

  // ==================== Session Restoration ====================

  /// Restore session from stored biometric tokens
  Future<bool> restoreSessionFromBiometric() async {
    try {
      if (kDebugMode) debugPrint('=== restoreSessionFromBiometric START ===');

      // First, try the persisted Supabase session snapshot saved by the
      // biometric provider. This is the most reliable path, especially for
      // OAuth users.
      final storage = const FlutterSecureStorage();
      final persisted = await storage.read(key: _biometricPersistedSessionKey);
      final attemptedRefreshTokens = <String>{};

      Future<bool> tryRestoreRefreshToken(
        String refreshToken, {
        required bool clearRepositoryTokensOnInvalid,
      }) async {
        final token = refreshToken.trim();
        if (token.isEmpty || token.length < 20 || isJwtToken(token)) {
          return false;
        }
        if (attemptedRefreshTokens.contains(token)) {
          return false;
        }
        attemptedRefreshTokens.add(token);
        return _restoreWithRefreshToken(
          token,
          clearRepositoryTokensOnInvalid: clearRepositoryTokensOnInvalid,
        );
      }

      if (persisted != null && persisted.isNotEmpty) {
        if (kDebugMode) {
          debugPrint('Found persisted session string for biometric restore');
        }
        try {
          await SupabaseService.auth.recoverSession(persisted);
          final restoredSession = SupabaseService.auth.currentSession;
          final restoredUser = SupabaseService.currentUser;
          if (restoredUser != null && restoredSession != null) {
            if (kDebugMode) {
              debugPrint('Recovered session from persisted biometric snapshot for ${restoredUser.email}');
            }
            await saveSessionTokens(restoredSession);
            await _refreshBiometricSnapshot(restoredSession);
            return true;
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Persisted biometric session recover failed: $e');
          }
        }

        final persistedRefreshToken =
            _extractRefreshTokenFromPersistedSession(persisted);
        if (persistedRefreshToken != null) {
          final restored = await tryRestoreRefreshToken(
            persistedRefreshToken,
            clearRepositoryTokensOnInvalid: false,
          );
          if (restored) {
            return true;
          }
        } else {
          if (kDebugMode) {
            debugPrint(
              'Persisted session missing usable refresh token; clearing snapshot',
            );
          }
          await storage.delete(key: _biometricPersistedSessionKey);
        }
      }

      final currentSession = _repository.getCurrentSession();
      if (currentSession != null && _repository.getCurrentUser() != null) {
        if (kDebugMode) debugPrint('Session still alive in memory');
        return true;
      }

      final biometricTokenData = await _getStoredBiometricTokenData();
      final repositoryTokenData = await _repository.getStoredTokens();

      final hasAnyTokenSource =
          biometricTokenData != null || repositoryTokenData != null;
      if (!hasAnyTokenSource) {
        if (kDebugMode) debugPrint('No stored tokens found');
      }

      if (biometricTokenData?.refreshToken != null) {
        if (kDebugMode) {
          debugPrint('Attempting restore with biometric saved refresh token');
        }
        final restored = await tryRestoreRefreshToken(
          biometricTokenData!.refreshToken!,
          clearRepositoryTokensOnInvalid: false,
        );
        if (restored) {
          return true;
        }
      }

      if (repositoryTokenData?.refreshToken != null) {
        if (kDebugMode) {
          debugPrint('Attempting restore with repository saved refresh token');
        }
        final restored = await tryRestoreRefreshToken(
          repositoryTokenData!.refreshToken!,
          clearRepositoryTokensOnInvalid: true,
        );
        if (restored) {
          return true;
        }
      }

      final restoredWithCredentials =
          await _restoreWithSavedPendingCredentials();
      if (restoredWithCredentials) {
        if (kDebugMode) {
          debugPrint('Restored successfully with saved credentials fallback');
        }
        return true;
      }

      if (kDebugMode) {
        debugPrint('No valid restoration path succeeded');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('restoreSessionFromBiometric error: $e');
      }
      return false;
    }
  }

  /// Restore session using refresh token
  Future<bool> _restoreWithRefreshToken(
    String refreshToken, {
    bool clearRepositoryTokensOnInvalid = false,
  }) async {
    if (kDebugMode) debugPrint('Restoring with refresh token...');
    try {
      final response = await _repository.refreshSessionWithToken(refreshToken);
      await Future.delayed(const Duration(milliseconds: 500));

      final user = response.user;
      if (user != null) {
        if (kDebugMode) debugPrint('Restored session for ${user.email}');
        if (response.session != null) {
          await saveSessionTokens(response.session!);
          await _refreshBiometricSnapshot(response.session!);
        }
        return true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Refresh token restore failed: $e');
      if (_isInvalidRefreshTokenError(e)) {
        if (kDebugMode) {
          debugPrint(
            'Invalid refresh token detected; clearing stored session artifacts',
          );
        }
        await _clearInvalidStoredSessionArtifacts(
          clearRepositoryTokens: clearRepositoryTokensOnInvalid,
        );
      }
    }
    return false;
  }

  Future<bool> _restoreWithSavedPendingCredentials() async {
    try {
      final pending = await _repository.getPendingCredentials();
      if (pending == null) {
        return false;
      }

      final email = pending.email.trim();
      final password = pending.password;
      if (email.isEmpty || password.isEmpty) {
        return false;
      }

      if (kDebugMode) {
        debugPrint('Attempting biometric restore via saved credentials');
      }

      final response = await _repository.signInWithEmail(
        email: email,
        password: password,
      );

      if (response.user != null && response.session != null) {
        await saveSessionTokens(response.session!);
        await _refreshBiometricSnapshot(response.session!);
        return true;
      }
    } on AuthException catch (e) {
      if (kDebugMode) {
        debugPrint('Saved-credentials restore failed: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Saved-credentials restore error: $e');
      }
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
        return;
      }

      // SDK has no live session in memory; try restoring from securely saved
      // refresh token so returning users stay signed in after app reopen.
      final stored = await _repository.getStoredTokens();
      final storedRefresh = stored?.refreshToken;

      if (storedRefresh != null &&
          storedRefresh.length >= 20 &&
          !isJwtToken(storedRefresh)) {
        if (kDebugMode) {
          debugPrint('Restoring session on start from stored refresh token...');
        }
        await _restoreWithRefreshToken(
          storedRefresh,
          clearRepositoryTokensOnInvalid: true,
        );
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
          if (kDebugMode) debugPrint('User authenticated and stable');
          return true;
        }
        await Future.delayed(const Duration(milliseconds: 200));
        continue;
      }

      consecutiveChecks = 0;

      // Keep waiting until timeout instead of aborting early when OAuth flag
      // is false. Email-confirm deep-link restores can still settle shortly.
      isOAuthInProgress();

      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (kDebugMode) debugPrint('waitForSignedInUser timeout');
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
        if (kDebugMode) debugPrint('Using real refresh token from session');
        await saveSessionTokens(currentSession);
        return rt;
      }

      // For OAuth, return access token
      if (at.length >= 100) {
        if (kDebugMode) debugPrint('Using access token from session (OAuth)');
        await saveSessionTokens(currentSession);
        return at;
      }
    }

    final biometricTokenData = await _getStoredBiometricTokenData();
    if (biometricTokenData != null &&
        biometricTokenData.hasValidRefreshToken &&
        biometricTokenData.refreshToken != null) {
      if (kDebugMode) {
        debugPrint(
          'Using stored biometric refresh token, length: ${biometricTokenData.refreshToken!.length}',
        );
      }
      return biometricTokenData.refreshToken;
    }

    // Try stored refresh token
    final tokenData = await _repository.getStoredTokens();
    if (tokenData != null && tokenData.hasValidRefreshToken) {
      if (kDebugMode) {
        debugPrint(
          'Using stored refresh token, length: ${tokenData.refreshToken!.length}',
        );
      }
      return tokenData.refreshToken;
    }

    if (kDebugMode) debugPrint('No valid token available for biometric');
    return null;
  }
}
