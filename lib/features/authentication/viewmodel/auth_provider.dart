import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_strings.dart';

enum OAuthIntent { signin, signup }

enum AuthProviderType { email, google, apple, unknown }

class AuthProvider extends ChangeNotifier {
  static bool oauthInProgress = false;

  static const String _pendingEmailKey = 'pending_email';
  static const String _pendingPasswordKey = 'pending_password';
  static const String _lastRouteKey = 'last_route';
  static const String _savedRefreshTokenKey = 'saved_refresh_token';
  static const String _savedEmailKey = 'saved_email';
  static const String _savedAccessTokenKey = 'saved_access_token';
  static const String _savedProviderKey = 'saved_auth_provider';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  bool _isLoading = false;
  String? _errorMessage;
  User? _user;
  OAuthIntent? _oauthIntent;
  String? _pendingEmail;
  String? _pendingPassword;
  String? _lastRoute;
  bool _obscurePasswordSignIn = true;
  bool _obscurePasswordSignUp = true;
  bool _rememberMe = false;
  bool _acceptedTerms = false;
  bool _isPasswordRecovery = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get user => _user;
  bool get isAuthenticated => _user != null;
  OAuthIntent? get oauthIntent => _oauthIntent;
  bool get obscurePasswordSignIn => _obscurePasswordSignIn;
  bool get obscurePasswordSignUp => _obscurePasswordSignUp;
  bool get rememberMe => _rememberMe;
  bool get acceptedTerms => _acceptedTerms;
  bool get isPasswordRecovery => _isPasswordRecovery;
  String? get lastRoute => _lastRoute;
  String? get pendingEmail => _pendingEmail;
  String? get pendingPassword => _pendingPassword;

  AuthProvider() {
    _user = SupabaseService.currentUser;
    _listenToAuthChanges();
    _loadPendingCredentials();
    _loadLastRoute();
    _syncSessionOnStart();

    Future.microtask(() async {
      try {
        await refreshCurrentSession();
      } catch (e) {
        if (kDebugMode) debugPrint('Initial session refresh failed: $e');
      }
    });
  }

  void _listenToAuthChanges() {
    SupabaseService.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      final event = data.event;

      if (kDebugMode) {
        debugPrint('Auth event: $event, user=${session?.user.email}');
        if (session != null) {
          debugPrint('  accessToken length: ${session.accessToken.length}');
          debugPrint(
            '  refreshToken length: ${session.refreshToken?.length ?? 'null'}',
          );
        }
      }

      if (event == AuthChangeEvent.passwordRecovery) {
        _isPasswordRecovery = true;
        _user = session?.user;
        oauthInProgress = false;
        notifyListeners();
        return;
      }

      _user = session?.user;

      if (session != null && _user != null) {
        final isEmailUnconfirmed =
            _user!.emailConfirmedAt == null &&
            (_user!.appMetadata['provider'] ?? '') == 'email';
        if (!isEmailUnconfirmed) await _safeUpsertProfile(_user!);

        if (event == AuthChangeEvent.signedIn ||
            event == AuthChangeEvent.tokenRefreshed) {
          await _saveSessionTokens(session);

          if (event == AuthChangeEvent.signedIn) {
            oauthInProgress = false;
            if (kDebugMode)
              debugPrint('🔐 signedIn event → oauthInProgress = false');
          }
        }
      }

      if (event == AuthChangeEvent.signedOut) {
        _user = null;
        _oauthIntent = null;
        _isPasswordRecovery = false;
        oauthInProgress = false;
      }

      notifyListeners();
    });
  }

  AuthProviderType _detectProvider(User user) {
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

  bool _isJwtToken(String token) => token.split('.').length == 3;

  Future<void> _saveSessionTokens(Session session) async {
    try {
      final at = session.accessToken.trim();
      final rt = session.refreshToken?.trim();
      if (at.isEmpty) return;

      final provider = _detectProvider(session.user);

      await _secureStorage.write(
        key: _savedEmailKey,
        value: _user?.email ?? session.user.email ?? '',
      );
      await _secureStorage.write(key: _savedAccessTokenKey, value: at);
      await _secureStorage.write(key: _savedProviderKey, value: provider.name);

      // Store refresh token if available and valid (not a JWT)
      if (rt != null && rt.length >= 20 && !_isJwtToken(rt)) {
        await _secureStorage.write(key: _savedRefreshTokenKey, value: rt);
        if (kDebugMode) {
          debugPrint('✅ Saved refreshToken, length: ${rt.length}');
        }
      } else {
        // Fallback to storing access token if no refresh token exists
        await _secureStorage.write(key: _savedRefreshTokenKey, value: at);
        if (kDebugMode) {
          debugPrint(
            '⚠️ No valid refreshToken, saved accessToken as fallback (${provider.name}), length: ${at.length}',
          );
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving session tokens: $e');
    }
  }

  Future<AuthProviderType> getSavedProviderType() async {
    final s = await _secureStorage.read(key: _savedProviderKey);
    return AuthProviderType.values.firstWhere(
      (e) => e.name == s,
      orElse: () => AuthProviderType.unknown,
    );
  }

  Future<String?> getBiometricToken() async {
    if (kDebugMode) debugPrint('=== getBiometricToken START ===');

    final currentSession = SupabaseService.auth.currentSession;
    if (currentSession != null) {
      final at = currentSession.accessToken.trim();
      final rt = currentSession.refreshToken?.trim();

      if (kDebugMode) {
        debugPrint(
          'Current session: at.len=${at.length}, rt.len=${rt?.length}',
        );
      }

      if (rt != null && rt.length >= 20 && !_isJwtToken(rt)) {
        if (kDebugMode) debugPrint('✅ Using real refreshToken from session');
        await _saveSessionTokens(currentSession);
        return rt;
      }

      if (at.length >= 100) {
        if (kDebugMode) debugPrint('✅ Using accessToken from session (OAuth)');
        await _saveSessionTokens(currentSession);
        return at;
      }
    }

    final stored = await _secureStorage.read(key: _savedRefreshTokenKey);
    if (stored != null && stored.length >= 20) {
      if (kDebugMode) {
        debugPrint('✅ Using stored token, length: ${stored.length}');
      }
      return stored;
    }

    try {
      await SupabaseService.auth.refreshSession();
      final refreshed = SupabaseService.auth.currentSession;
      if (refreshed != null) {
        final at = refreshed.accessToken.trim();
        final rt = refreshed.refreshToken?.trim();
        if (rt != null && rt.length >= 20 && !_isJwtToken(rt)) {
          await _saveSessionTokens(refreshed);
          return rt;
        }
        if (at.length >= 100) {
          await _saveSessionTokens(refreshed);
          return at;
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Force refresh failed: $e');
    }

    if (kDebugMode) debugPrint('❌ getBiometricToken failed');
    return null;
  }

  Future<bool> restoreSessionFromBiometric() async {
    try {
      if (kDebugMode) debugPrint('=== restoreSessionFromBiometric START ===');

      final storedToken = await _secureStorage.read(key: _savedRefreshTokenKey);
      final storedAccess = await _secureStorage.read(key: _savedAccessTokenKey);
      final storedEmail = await _secureStorage.read(key: _savedEmailKey);
      final providerString = await _secureStorage.read(key: _savedProviderKey);

      if (kDebugMode) {
        debugPrint('Stored email: $storedEmail');
        debugPrint('Stored provider: $providerString');
        debugPrint('Stored RT len: ${storedToken?.length ?? 'null'}');
        debugPrint('Stored AT len: ${storedAccess?.length ?? 'null'}');
      }

      if (storedToken == null || storedToken.trim().length < 20) {
        if (kDebugMode) debugPrint('❌ No valid stored token');
        return false;
      }

      final token = storedToken.trim();
      final provider = AuthProviderType.values.firstWhere(
        (e) => e.name == providerString,
        orElse: () => _isJwtToken(token)
            ? AuthProviderType.google
            : AuthProviderType.email,
      );

      final currentSession = SupabaseService.auth.currentSession;
      if (currentSession != null && SupabaseService.currentUser != null) {
        if (kDebugMode) debugPrint('✅ Session still alive in memory');
        _user = SupabaseService.currentUser;
        notifyListeners();
        return true;
      }

      // Prefer restoring email users with their refresh token even if the
      // stored token looks like a JWT. Some providers may return JWT-like
      // values for refresh/access tokens and treating them as JWTs causes
      // recoverSession to try parsing them as JSON which fails.
      if (provider == AuthProviderType.email) {
        if (kDebugMode)
          debugPrint('Email user → attempting restore with refreshToken');
        final ok = await _restoreWithRefreshToken(token);
        if (ok) return true;
        // If refresh restore failed, fall back to JWT recover (if token looks like JWT)
        if (_isJwtToken(token)) {
          if (kDebugMode)
            debugPrint(
              'Email refresh failed — trying recover with JWT as fallback',
            );
          final ok2 = await _restoreWithJwt(token, storedAccess);
          if (ok2) return true;
        }
        return false;
      }

      if (_isJwtToken(token)) {
        if (kDebugMode) debugPrint('OAuth user → trying setSession with JWT…');
        return await _restoreWithJwt(token, storedAccess);
      }

      // Last resort: try restoring with refresh token semantics
      return await _restoreWithRefreshToken(token);
    } catch (e) {
      if (kDebugMode) debugPrint('restoreSessionFromBiometric error: $e');
      return false;
    }
  }

  Future<bool> _restoreWithRefreshToken(String refreshToken) async {
    if (kDebugMode) debugPrint('Restoring with refreshToken…');
    try {
      final response = await SupabaseService.auth.refreshSession(refreshToken);
      await Future.delayed(const Duration(milliseconds: 500));

      final user = response.user;
      if (user != null) {
        if (kDebugMode) debugPrint('✅ Restored session for ${user.email}');
        _user = user;
        if (response.session != null)
          await _saveSessionTokens(response.session!);
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('refreshToken restore failed: $e');
    }
    return false;
  }

  Future<bool> _restoreWithJwt(String accessToken, String? storedAt) async {
    if (kDebugMode) debugPrint('OAuth → trying session restoration…');

    final at = (storedAt != null && storedAt.length > 100)
        ? storedAt
        : accessToken;

    try {
      if (_isJwtToken(at)) {
        if (kDebugMode) {
          debugPrint('OAuth → detected JWT, using setSession...');
        }
        await SupabaseService.auth.setSession(at);
        final user = SupabaseService.currentUser;
        if (user != null) {
          _user = user;
          notifyListeners();
          return true;
        }
      }

      // If it's not a JWT or setSession didn't yield a user, use recoverSession (expects refreshToken)
      if (kDebugMode) {
        debugPrint('OAuth → using recoverSession (token len: ${at.length})');
      }
      final response = await SupabaseService.auth.recoverSession(at);
      final user = response.user;

      if (user != null) {
        if (kDebugMode) {
          debugPrint('✅ Restored OAuth session for ${user.email}');
        }
        _user = user;
        if (response.session != null) {
          await _saveSessionTokens(response.session!);
        }
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OAuth restoration failed: $e');
        if (e is FormatException) {
          debugPrint(
            'Tip: FormatException often means recoverSession was passed a JWT instead of a refreshToken/session JSON.',
          );
        }
      }
    }

    if (kDebugMode) {
      debugPrint('⚠️ OAuth restoration failed or token expired');
    }
    return false;
  }

  Future<bool> waitForSignedInUser({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final start = DateTime.now();
    var consecutiveChecks = 0;

    while (DateTime.now().difference(start) < timeout) {
      final user = SupabaseService.currentUser;
      final session = SupabaseService.auth.currentSession;

      if (user != null && session != null) {
        consecutiveChecks++;
        if (consecutiveChecks >= 2) {
          if (kDebugMode) debugPrint('✅ User authenticated and stable');
          return true;
        }
        await Future.delayed(const Duration(milliseconds: 200));
        continue;
      }

      consecutiveChecks = 0;

      if (!oauthInProgress && user == null) {
        if (kDebugMode)
          debugPrint('⚠️ OAuth not in progress and no user - aborting wait');
        return false;
      }

      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (kDebugMode) debugPrint('⏱️ waitForSignedInUser timeout');
    return false;
  }

  Future<void> _safeUpsertProfile(User user) async {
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

      try {
        final existing = await SupabaseService.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        final currentAfia = existing['afia_id'];
        if (currentAfia == null || currentAfia.toString().trim().isEmpty) {
          String make() {
            final rnd = Random.secure();
            final n = rnd.nextInt(9000000) + 1000000;
            return '$n';
          }

          String candidate = make();
          var tries = 0;
          while (tries < 6) {
            final exists = await SupabaseService.client
                .from('profiles')
                .select('id')
                .eq('afia_id', candidate)
                .limit(1);
            if ((exists.isEmpty)) {
              try {
                await SupabaseService.client
                    .from('profiles')
                    .update({'afia_id': candidate})
                    .eq('id', user.id);
                break;
              } catch (_) {}
            }
            candidate = make();
            tries++;
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Afia ID generation/assignment failed: $e');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'Failed initial upsert profile (preserving existing ids): $e',
        );
      }
    }
  }

  Future<void> upsertCurrentUserProfile({required String name}) async {
    final user = SupabaseService.currentUser;
    final session = SupabaseService.auth.currentSession;
    if (user == null || session == null) return;

    try {
      await SupabaseService.client.from('profiles').upsert({
        'id': user.id,
        'email': user.email,
        'full_name': name,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to upsert profile: $e');
      rethrow;
    }
  }

  Future<void> _syncSessionOnStart() async {
    try {
      final session = SupabaseService.auth.currentSession;
      if (session != null) {
        _user = session.user;
        await _saveSessionTokens(session);
        final rt = session.refreshToken;
        if (rt != null && rt.length >= 20 && !_isJwtToken(rt)) {
          await SupabaseService.auth.refreshSession();
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Session sync failed: $e');
    }
    notifyListeners();
  }

  Future<bool> refreshCurrentSession() async {
    try {
      await SupabaseService.auth.refreshSession();
      _user = SupabaseService.currentUser;
      final session = SupabaseService.auth.currentSession;
      if (session != null) await _saveSessionTokens(session);
      notifyListeners();
      return _user != null;
    } catch (e) {
      if (kDebugMode) debugPrint('Session refresh failed: $e');
      return false;
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;
      oauthInProgress = false;
      if (kDebugMode) debugPrint('🔐 Email signup → oauthInProgress = false');
      final response = await SupabaseService.auth.signUp(
        email: email.trim(),
        password: password.trim(),
        data: {'full_name': fullName},
        emailRedirectTo: SupabaseService.authRedirectUrl,
      );
      _pendingEmail = email.trim();
      _pendingPassword = password.trim();
      await _persistPendingCredentials();
      _user = response.session?.user;

      if (response.user != null && _acceptedTerms) {
        try {
          await SupabaseService.upsertProfile(
            id: response.user!.id,
            fullName: fullName,
            email: email.trim(),
          );
        } catch (_) {}

        try {
          await SupabaseService.client.from('user_agreements').insert({
            'user_id': response.user!.id,
            'agreement_type': 'terms_and_conditions',
            'accepted': true,
            'accepted_at': DateTime.now().toIso8601String(),
          });
        } catch (_) {}
      }
      _setLoading(false);
      return response.user != null;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = AppStrings.unexpectedError;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;
      oauthInProgress = false;
      if (kDebugMode) debugPrint('🔐 Email signin → oauthInProgress = false');
      final response = await SupabaseService.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );
      _user = response.user;
      _oauthIntent = null;
      _pendingEmail = email.trim();
      _pendingPassword = password.trim();
      await _persistPendingCredentials();
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      await _loadPendingCredentials();
      final isPendingMatch =
          _pendingEmail != null &&
          _pendingEmail!.toLowerCase() == email.toLowerCase();

      if (msg.contains('email not confirmed') ||
          msg.contains('not confirmed')) {
        _errorMessage = AppStrings.pleaseVerifyEmail;
      } else if (msg.contains('invalid login credentials')) {
        _errorMessage = isPendingMatch
            ? AppStrings.pleaseVerifyEmail
            : AppStrings.invalidLoginCredentials;
      } else {
        _errorMessage = e.message;
      }
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = AppStrings.unexpectedError;
      _setLoading(false);
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      _setLoading(true);
      await SupabaseService.auth.signOut();
      _user = null;
      _oauthIntent = null;
      oauthInProgress = false;
      await _clearLastRoute();
      _setLoading(false);
    } catch (_) {
      _errorMessage = AppStrings.failedToSignOut;
      _setLoading(false);
    }
  }

  Future<bool> signInPending() async {
    await _loadPendingCredentials();
    if (_pendingEmail == null || _pendingPassword == null) {
      if (kDebugMode) debugPrint('⚠️ No pending credentials found');
      return false;
    }

    if (kDebugMode) {
      debugPrint(
        '🔐 Attempting signin with pending credentials: $_pendingEmail',
      );
    }

    return await signInWithEmail(
      email: _pendingEmail!,
      password: _pendingPassword!,
    );
  }

  Future<bool> signInWithGoogle({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent = intent;
      oauthInProgress = true;
      if (kDebugMode) {
        debugPrint(
          '🔐 Google OAuth start: launchMode=externalApplication redirect=${SupabaseService.authRedirectUrl}',
        );
      }
      final ok = await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
        queryParams: const {
          'prompt': 'select_account',
          'access_type': 'offline',
        },
      );
      if (!ok) {
        oauthInProgress = false;
        if (kDebugMode) debugPrint('⚠️ Google OAuth failed to launch');
      }
      return ok;
    } catch (e) {
      oauthInProgress = false;
      _errorMessage = e.toString();
      if (kDebugMode) debugPrint('❌ Google OAuth error: $e');
      return false;
    }
  }

  Future<bool> signInWithApple({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent = intent;
      oauthInProgress = true;
      if (kDebugMode) {
        debugPrint(
          '🔐 Apple OAuth start: launchMode=externalApplication redirect=${SupabaseService.authRedirectUrl}',
        );
      }
      final ok = await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      if (!ok) {
        oauthInProgress = false;
        if (kDebugMode) debugPrint('⚠️ Apple OAuth failed to launch');
      }
      return ok;
    } catch (e) {
      oauthInProgress = false;
      _errorMessage = e.toString();
      if (kDebugMode) debugPrint('❌ Apple OAuth error: $e');
      return false;
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _errorMessage = null;
      await SupabaseService.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: SupabaseService.authRedirectUrl,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updatePassword(String newPassword) async {
    try {
      _setLoading(true);
      _errorMessage = null;
      await SupabaseService.auth.updateUser(
        UserAttributes(password: newPassword.trim()),
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> resendSignupVerification(String email) async {
    try {
      _errorMessage = null;
      await SupabaseService.auth.resend(
        type: OtpType.signup,
        email: email.trim(),
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<void> setLastRoute(String route) async {
    _lastRoute = route;
    notifyListeners();
    await _secureStorage.write(key: _lastRouteKey, value: route);
  }

  Future<void> _loadLastRoute() async {
    final stored = await _secureStorage.read(key: _lastRouteKey);
    if (stored != null) {
      _lastRoute = stored;
      notifyListeners();
    }
  }

  Future<void> _clearLastRoute() async {
    _lastRoute = null;
    await _secureStorage.delete(key: _lastRouteKey);
  }

  Future<void> _persistPendingCredentials() async {
    if (_pendingEmail == null || _pendingPassword == null) return;
    await _secureStorage.write(key: _pendingEmailKey, value: _pendingEmail);
    await _secureStorage.write(
      key: _pendingPasswordKey,
      value: _pendingPassword,
    );
    if (kDebugMode) {
      debugPrint('✅ Persisted pending credentials for: $_pendingEmail');
    }
  }

  Future<void> _loadPendingCredentials() async {
    _pendingEmail = await _secureStorage.read(key: _pendingEmailKey);
    _pendingPassword = await _secureStorage.read(key: _pendingPasswordKey);
    if (kDebugMode && _pendingEmail != null) {
      debugPrint('✅ Loaded pending credentials for: $_pendingEmail');
    }
  }

  Future<void> clearPendingCredentials() async {
    _pendingEmail = null;
    _pendingPassword = null;
    await _secureStorage.delete(key: _pendingEmailKey);
    await _secureStorage.delete(key: _pendingPasswordKey);
    if (kDebugMode) debugPrint('✅ Cleared pending credentials');
  }

  Future<void> ensurePendingCredentialsLoaded() async {
    if (_pendingEmail == null || _pendingPassword == null) {
      await _loadPendingCredentials();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearPasswordRecoveryFlag() {
    _isPasswordRecovery = false;
    notifyListeners();
  }

  void clearOAuthIntent() {
    _oauthIntent = null;
    notifyListeners();
  }

  void toggleObscurePasswordSignIn() {
    _obscurePasswordSignIn = !_obscurePasswordSignIn;
    notifyListeners();
  }

  void toggleObscurePasswordSignUp() {
    _obscurePasswordSignUp = !_obscurePasswordSignUp;
    notifyListeners();
  }

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  void setAcceptedTerms(bool value) {
    _acceptedTerms = value;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
