// Repository Layer - Data operations (storage, API calls)
// Location: lib/features/auth/repository/auth_repository.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../shared/services/supabase_service.dart';
import '../model/auth_models.dart';

class AuthRepository {
  // Storage keys
  static const String _pendingEmailKey = 'pending_email';
  static const String _pendingPasswordKey = 'pending_password';
  static const String _lastRouteKey = 'last_route';
  static const String _savedRefreshTokenKey = 'saved_refresh_token';
  static const String _savedEmailKey = 'saved_email';
  static const String _savedAccessTokenKey = 'saved_access_token';
  static const String _savedProviderKey = 'saved_auth_provider';
  static const String _tokenSavedAtKey = 'token_saved_at';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // ==================== Token Operations ====================

  /// Save session tokens to secure storage
  Future<void> saveTokens(TokenData tokenData) async {
    try {
      if (tokenData.email != null) {
        await _secureStorage.write(key: _savedEmailKey, value: tokenData.email);
      }
      await _secureStorage.write(
        key: _savedProviderKey,
        value: tokenData.provider.name,
      );
      await _secureStorage.write(
        key: _tokenSavedAtKey,
        value: tokenData.savedAt.toIso8601String(),
      );

      // Save access token
      if (tokenData.accessToken != null) {
        await _secureStorage.write(
          key: _savedAccessTokenKey,
          value: tokenData.accessToken,
        );
      }

      // Save refresh token only if it's a real refresh token
      if (tokenData.hasValidRefreshToken) {
        await _secureStorage.write(
          key: _savedRefreshTokenKey,
          value: tokenData.refreshToken,
        );
        if (kDebugMode) {
          debugPrint(
            'âœ… Saved REAL refreshToken, length: ${tokenData.refreshToken!.length}',
          );
        }
      } else {
        // Clear refresh token key if not valid
        await _secureStorage.delete(key: _savedRefreshTokenKey);
        if (kDebugMode) {
          debugPrint('â„¹ï¸ No valid refresh token for ${tokenData.provider}');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('âŒ Error saving tokens: $e');
      rethrow;
    }
  }

  /// Retrieve stored tokens
  Future<TokenData?> getStoredTokens() async {
    try {
      final email = await _secureStorage.read(key: _savedEmailKey);
      final accessToken = await _secureStorage.read(key: _savedAccessTokenKey);
      final refreshToken = await _secureStorage.read(
        key: _savedRefreshTokenKey,
      );
      final providerString = await _secureStorage.read(key: _savedProviderKey);
      final savedAtString = await _secureStorage.read(key: _tokenSavedAtKey);

      if (savedAtString == null) return null;

      final provider = AuthProviderType.values.firstWhere(
        (e) => e.name == providerString,
        orElse: () => AuthProviderType.unknown,
      );

      return TokenData(
        email: email,
        accessToken: accessToken,
        refreshToken: refreshToken,
        provider: provider,
        savedAt: DateTime.parse(savedAtString),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Error retrieving tokens: $e');
      return null;
    }
  }

  /// Clear all stored tokens
  Future<void> clearTokens() async {
    try {
      await _secureStorage.delete(key: _savedRefreshTokenKey);
      await _secureStorage.delete(key: _savedAccessTokenKey);
      await _secureStorage.delete(key: _tokenSavedAtKey);
      // Keep provider type so biometric restore can choose the correct
      // re-auth flow (Google/Apple) after a user signs out.
      if (kDebugMode) debugPrint('ðŸ—‘ï¸ Cleared stored tokens');
    } catch (e) {
      if (kDebugMode) debugPrint('Error clearing tokens: $e');
    }
  }

  /// Get saved provider type
  Future<AuthProviderType> getSavedProviderType() async {
    final s = await _secureStorage.read(key: _savedProviderKey);
    if (kDebugMode) {
      debugPrint('Raw saved provider string: "$s"');
    }
    return AuthProviderType.values.firstWhere(
      (e) => e.name == s,
      orElse: () => AuthProviderType.unknown,
    );
  }

  /// Best-effort local check to infer whether this email was previously used
  /// on this device (pending signup, saved session, or biometric account).
  Future<bool> hasKnownEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return false;

    try {
      final pendingEmail = await _secureStorage.read(key: _pendingEmailKey);
      final savedEmail = await _secureStorage.read(key: _savedEmailKey);
      final biometricEmail = await _secureStorage.read(
        key: 'biometric_saved_email',
      );

      final candidates = <String?>[pendingEmail, savedEmail, biometricEmail];
      return candidates.any(
        (value) => value?.trim().toLowerCase() == normalized,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Error checking known email: $e');
      return false;
    }
  }

  // ==================== Pending Credentials ====================

  /// Save pending credentials for email verification flow
  Future<void> savePendingCredentials(PendingCredentials credentials) async {
    try {
      await _secureStorage.write(
        key: _pendingEmailKey,
        value: credentials.email,
      );
      await _secureStorage.write(
        key: _pendingPasswordKey,
        value: credentials.password,
      );
      if (kDebugMode) {
        debugPrint(
          'âœ… Persisted pending credentials for: ${credentials.email}',
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving pending credentials: $e');
    }
  }

  /// Load pending credentials
  Future<PendingCredentials?> getPendingCredentials() async {
    try {
      final email = await _secureStorage.read(key: _pendingEmailKey);
      final password = await _secureStorage.read(key: _pendingPasswordKey);

      if (email == null || password == null) return null;

      if (kDebugMode) debugPrint('âœ… Loaded pending credentials for: $email');
      return PendingCredentials(email: email, password: password);
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading pending credentials: $e');
      return null;
    }
  }

  /// Clear pending credentials
  Future<void> clearPendingCredentials() async {
    try {
      await _secureStorage.delete(key: _pendingEmailKey);
      await _secureStorage.delete(key: _pendingPasswordKey);
      if (kDebugMode) debugPrint('âœ… Cleared pending credentials');
    } catch (e) {
      if (kDebugMode) debugPrint('Error clearing pending credentials: $e');
    }
  }

  // ==================== Last Route ====================

  /// Save last auth route
  Future<void> saveLastRoute(String route) async {
    try {
      await _secureStorage.write(key: _lastRouteKey, value: route);
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving last route: $e');
    }
  }

  /// Get last auth route
  Future<String?> getLastRoute() async {
    try {
      return await _secureStorage.read(key: _lastRouteKey);
    } catch (e) {
      if (kDebugMode) debugPrint('Error getting last route: $e');
      return null;
    }
  }

  /// Clear last route
  Future<void> clearLastRoute() async {
    try {
      await _secureStorage.delete(key: _lastRouteKey);
    } catch (e) {
      if (kDebugMode) debugPrint('Error clearing last route: $e');
    }
  }

  // ==================== Supabase Auth Operations ====================

  /// Sign up with email
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    return await SupabaseService.auth.signUp(
      email: email.trim(),
      password: password.trim(),
      data: {'full_name': fullName},
      emailRedirectTo: SupabaseService.signupEmailRedirectUrl,
    );
  }

  /// Sign in with email
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await SupabaseService.auth.signInWithPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  /// Sign in with OAuth (Google/Apple)
  Future<bool> signInWithOAuth({
    required OAuthProvider provider,
    Map<String, String>? queryParams,
  }) async {
    return await SupabaseService.client.auth.signInWithOAuth(
      provider,
      redirectTo: SupabaseService.authRedirectUrl,
      authScreenLaunchMode: LaunchMode.externalApplication,
      queryParams: queryParams,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await SupabaseService.auth.signOut(scope: SignOutScope.local);
  }

  /// Refresh session with refresh token
  Future<AuthResponse> refreshSessionWithToken(String refreshToken) async {
    return await SupabaseService.auth.refreshSession(refreshToken);
  }

  /// Refresh current session
  Future<void> refreshCurrentSession() async {
    await SupabaseService.auth.refreshSession();
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await SupabaseService.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: SupabaseService.authRedirectUrl,
    );
  }

  /// Update password
  Future<UserResponse> updatePassword(String newPassword) async {
    return await SupabaseService.auth.updateUser(
      UserAttributes(password: newPassword.trim()),
    );
  }

  /// Resend signup verification email
  Future<void> resendSignupVerification(String email) async {
    await SupabaseService.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
      emailRedirectTo: SupabaseService.signupEmailRedirectUrl,
    );
  }

  /// Get current session
  Session? getCurrentSession() {
    return SupabaseService.auth.currentSession;
  }

  /// Get current user
  User? getCurrentUser() {
    return SupabaseService.currentUser;
  }
}
