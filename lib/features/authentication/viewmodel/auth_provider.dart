import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_strings.dart';

enum OAuthIntent { signin, signup }

enum AuthProviderType { email, google, apple, unknown }

class AuthProvider extends ChangeNotifier {
  // ─── Storage Keys ─────────────────────────────────────────────────────────────
  static const String _pendingEmailKey      = 'pending_email';
  static const String _pendingPasswordKey   = 'pending_password';
  static const String _lastRouteKey         = 'last_route';
  static const String _savedRefreshTokenKey = 'saved_refresh_token';
  static const String _savedEmailKey        = 'saved_email';
  static const String _savedAccessTokenKey  = 'saved_access_token';
  static const String _savedProviderKey     = 'saved_auth_provider';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // ─── State ────────────────────────────────────────────────────────────────────
  bool             _isLoading             = false;
  String?          _errorMessage;
  User?            _user;
  OAuthIntent?     _oauthIntent;
  String?          _pendingEmail;
  String?          _pendingPassword;
  String?          _lastRoute;
  bool             _obscurePasswordSignIn = true;
  bool             _obscurePasswordSignUp = true;
  bool             _rememberMe            = false;
  bool             _acceptedTerms         = false;
  bool             _isPasswordRecovery    = false;

  // ─── Getters ──────────────────────────────────────────────────────────────────
  bool             get isLoading             => _isLoading;
  String?          get errorMessage          => _errorMessage;
  User?            get user                  => _user;
  bool             get isAuthenticated       => _user != null;
  OAuthIntent?     get oauthIntent           => _oauthIntent;
  bool             get obscurePasswordSignIn => _obscurePasswordSignIn;
  bool             get obscurePasswordSignUp => _obscurePasswordSignUp;
  bool             get rememberMe            => _rememberMe;
  bool             get acceptedTerms         => _acceptedTerms;
  bool             get isPasswordRecovery    => _isPasswordRecovery;
  String?          get lastRoute             => _lastRoute;
  String?          get pendingEmail          => _pendingEmail;
  String?          get pendingPassword       => _pendingPassword;

  // ─── Constructor ──────────────────────────────────────────────────────────────
  AuthProvider() {
    _user = SupabaseService.currentUser;
    _listenToAuthChanges();
    _loadPendingCredentials();
    _loadLastRoute();
    _syncSessionOnStart();
  }

  // ─── Auth State Listener ──────────────────────────────────────────────────────
  void _listenToAuthChanges() {
    SupabaseService.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      final event   = data.event;

      if (kDebugMode) {
        debugPrint('Auth event: $event, user=${session?.user.email}');
        if (session != null) {
          debugPrint('  accessToken length: ${session.accessToken.length}');
          debugPrint('  refreshToken length: ${session.refreshToken?.length ?? 'null'}');
        }
      }

      if (event == AuthChangeEvent.passwordRecovery) {
        _isPasswordRecovery = true;
        _user = session?.user;
        notifyListeners();
        return;
      }

      _user = session?.user;

      if (session != null && _user != null) {
        await _safeUpsertProfile(_user!);
        if (event == AuthChangeEvent.signedIn ||
            event == AuthChangeEvent.tokenRefreshed) {
          await _saveSessionTokens(session);
        }
      }

      if (event == AuthChangeEvent.signedOut) {
        _user               = null;
        _oauthIntent        = null;
        _isPasswordRecovery = false;
      }

      notifyListeners();
    });
  }

  // ─── Provider Detection ───────────────────────────────────────────────────────
  AuthProviderType _detectProvider(User user) {
    final identities = user.identities;
    if (identities != null && identities.isNotEmpty) {
      final p = identities.first.provider.toLowerCase();
      if (p == 'google') return AuthProviderType.google;
      if (p == 'apple')  return AuthProviderType.apple;
      if (p == 'email')  return AuthProviderType.email;
    }
    final providers = user.appMetadata['providers'] as List<dynamic>?;
    if (providers != null) {
      if (providers.contains('google')) return AuthProviderType.google;
      if (providers.contains('apple'))  return AuthProviderType.apple;
      if (providers.contains('email'))  return AuthProviderType.email;
    }
    return AuthProviderType.unknown;
  }

  bool _isJwtToken(String token) => token.split('.').length == 3;

  // ─── Token Persistence ────────────────────────────────────────────────────────
  Future<void> _saveSessionTokens(Session session) async {
    try {
      final at = session.accessToken.trim();
      final rt = session.refreshToken?.trim();
      if (at.isEmpty) return;

      final provider = _detectProvider(session.user);

      await _secureStorage.write(
        key:   _savedEmailKey,
        value: _user?.email ?? session.user.email ?? '',
      );
      await _secureStorage.write(key: _savedAccessTokenKey, value: at);
      await _secureStorage.write(key: _savedProviderKey,    value: provider.name);

      if (provider == AuthProviderType.email &&
          rt != null && rt.length >= 20 && !_isJwtToken(rt)) {
        // Email: real long-lived refresh token
        await _secureStorage.write(key: _savedRefreshTokenKey, value: rt);
        if (kDebugMode) debugPrint('✅ Saved email refreshToken, length: ${rt.length}');
      } else {
        // OAuth (Google/Apple): save accessToken JWT.
        // setSession(accessToken, accessToken) works while JWT is valid (~1hr).
        await _secureStorage.write(key: _savedRefreshTokenKey, value: at);
        if (kDebugMode) debugPrint('✅ Saved OAuth accessToken (${provider.name}), length: ${at.length}');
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

  // ─── Biometric Token ──────────────────────────────────────────────────────────
  Future<String?> getBiometricToken() async {
    if (kDebugMode) debugPrint('=== getBiometricToken START ===');

    final currentSession = SupabaseService.auth.currentSession;
    if (currentSession != null) {
      final at = currentSession.accessToken.trim();
      final rt = currentSession.refreshToken?.trim();

      if (kDebugMode) debugPrint('Current session: at.len=${at.length}, rt.len=${rt?.length}');

      // Email: prefer real refresh token
      if (rt != null && rt.length >= 20 && !_isJwtToken(rt)) {
        if (kDebugMode) debugPrint('✅ Using real refreshToken from session');
        await _saveSessionTokens(currentSession);
        return rt;
      }

      // OAuth: use accessToken
      if (at.length >= 100) {
        if (kDebugMode) debugPrint('✅ Using accessToken from session (OAuth)');
        await _saveSessionTokens(currentSession);
        return at;
      }
    }

    final stored = await _secureStorage.read(key: _savedRefreshTokenKey);
    if (stored != null && stored.length >= 20) {
      if (kDebugMode) debugPrint('✅ Using stored token, length: ${stored.length}');
      return stored;
    }

    // Last resort: force refresh (only helps email users)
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

  // ─── Biometric Session Restore ────────────────────────────────────────────────
  
  /// Biometric authenticate hone ke baad session restore karta hai.
  ///
  /// Returns:
  ///   true  → session restore hua, home navigate karo
  ///   false → restore nahi hua, caller ko fresh OAuth trigger karni chahiye
  ///           (getSavedProviderType() se pata karo kon sa provider hai)
  Future<bool> restoreSessionFromBiometric() async {
    try {
      if (kDebugMode) debugPrint('=== restoreSessionFromBiometric START ===');

      final storedToken    = await _secureStorage.read(key: _savedRefreshTokenKey);
      final storedAccess   = await _secureStorage.read(key: _savedAccessTokenKey);
      final email          = await _secureStorage.read(key: _savedEmailKey);
      final providerString = await _secureStorage.read(key: _savedProviderKey);

      if (kDebugMode) {
        debugPrint('Stored email:    $email');
        debugPrint('Stored provider: $providerString');
        debugPrint('Stored RT len:   ${storedToken?.length ?? 'null'}');
        debugPrint('Stored AT len:   ${storedAccess?.length ?? 'null'}');
      }

      if (storedToken == null || storedToken.trim().length < 20) {
        if (kDebugMode) debugPrint('❌ No valid stored token');
        return false;
      }

      final token    = storedToken.trim();
      final provider = AuthProviderType.values.firstWhere(
        (e) => e.name == providerString,
        orElse: () => _isJwtToken(token)
            ? AuthProviderType.google
            : AuthProviderType.email,
      );

      // ── Case 1: Session already alive in memory ──────────────────────────────
      // (App sirf background gaya tha, kill nahi hua)
      final currentSession = SupabaseService.auth.currentSession;
      if (currentSession != null && SupabaseService.currentUser != null) {
        if (kDebugMode) debugPrint('✅ Session still alive in memory');
        _user = SupabaseService.currentUser;
        notifyListeners();
        return true;
      }

      // ── Case 2: Email user — real refresh token se restore ───────────────────
      if (provider == AuthProviderType.email && !_isJwtToken(token)) {
        if (kDebugMode) debugPrint('Email user → restoring with refreshToken');
        return await _restoreWithRefreshToken(token);
      }

      // ── Case 3: OAuth user (Google/Apple) — JWT se setSession try karo ───────
      // setSession(accessToken, accessToken) kaam karta hai jab tak JWT valid ho
      // (~1 ghante tak). Agar expire ho gaya to false return hoga aur UI fresh
      // OAuth trigger karega.
      if (_isJwtToken(token)) {
        if (kDebugMode) debugPrint('OAuth user → trying setSession with JWT…');
        return await _restoreWithJwt(token, storedAccess);
      }

      // Fallback
      return await _restoreWithRefreshToken(token);
    } catch (e) {
      if (kDebugMode) debugPrint('restoreSessionFromBiometric error: $e');
      return false;
    }
  }

  /// Email users ke liye: real refresh token se session restore
  Future<bool> _restoreWithRefreshToken(String refreshToken) async {
    if (kDebugMode) debugPrint('Restoring with refreshToken…');
    try {
      await SupabaseService.auth.setSession(refreshToken);
      await Future.delayed(const Duration(milliseconds: 500));

      final user = SupabaseService.currentUser;
      if (user != null) {
        if (kDebugMode) debugPrint('✅ Restored session for ${user.email}');
        _user = user;
        final newSession = SupabaseService.auth.currentSession;
        if (newSession != null) await _saveSessionTokens(newSession);
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('refreshToken restore failed: $e');
    }
    return false;
  }

  /// Google/Apple users ke liye: JWT accessToken se setSession try karo
  /// Supabase setSession(accessToken, refreshToken) accept karta hai —
  /// dono ko accessToken set karne se kaam chalta hai jab JWT valid ho
  Future<bool> _restoreWithJwt(String accessToken, String? storedAt) async {
    if (kDebugMode) debugPrint('OAuth → trying setSession with JWT…');
    
    // Use stored access token if available, otherwise use the refresh token field
    final at = (storedAt != null && storedAt.length > 100) ? storedAt : accessToken;
    
    try {
      // Supabase GoTrue setSession(refreshToken) actually accepts access token too
      // when the access token is still valid
      await SupabaseService.auth.setSession(at);
      await Future.delayed(const Duration(milliseconds: 500));

      final user = SupabaseService.currentUser;
      if (user != null) {
        if (kDebugMode) debugPrint('✅ Restored OAuth session for ${user.email}');
        _user = user;
        final newSession = SupabaseService.auth.currentSession;
        if (newSession != null) await _saveSessionTokens(newSession);
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('JWT setSession failed (likely expired): $e');
    }
    
    if (kDebugMode) debugPrint('⚠️ JWT expired → UI should trigger fresh OAuth');
    return false;
  }

  // ─── waitForValidRefreshToken ─────────────────────────────────────────────────
  /// OAuth redirect ke baad live session ka intezaar karo.
  /// Refresh token length check nahi karta — sirf user presence check karta hai.
  Future<bool> waitForSignedInUser({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final start = DateTime.now();
    while (DateTime.now().difference(start) < timeout) {
      final user    = SupabaseService.currentUser;
      final session = SupabaseService.auth.currentSession;
      if (user != null && session != null) return true;
      await Future.delayed(const Duration(milliseconds: 300));
    }
    return false;
  }

  // ─── Profile Upsert ───────────────────────────────────────────────────────────
  Future<void> _safeUpsertProfile(User user) async {
    try {
      await SupabaseService.client.from('profiles').upsert(
        {
          'id':         user.id,
          'email':      user.email,
          'full_name':  user.userMetadata?['full_name'] ??
                        user.userMetadata?['name'],
          'avatar_url': user.userMetadata?['avatar_url'] ??
                        user.userMetadata?['picture'],
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'id',
      );
      // Ensure the profile has a unique Afia ID. If the profile row exists
      // but doesn't have `afia_id`, generate a 6-digit numeric Afia ID and
      // set it on the profile. Retry a few times to avoid collisions.
      try {
        final existing = await SupabaseService.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .single();

        final currentAfia = existing is Map ? existing['afia_id'] : null;
        if (currentAfia == null || currentAfia.toString().trim().isEmpty) {
          // generate unique 6-digit numeric id with prefix
          String make() {
            final rnd = Random.secure();
            final n = rnd.nextInt(900000) + 100000; // 100000-999999
            return 'AFIA-$n';
          }

          String candidate = make();
          var tries = 0;
          while (tries < 6) {
            final exists = await SupabaseService.client
                .from('profiles')
                .select('id')
                .eq('afia_id', candidate)
                .limit(1);
            if (exists == null || (exists is List && exists.isEmpty)) {
              try {
                await SupabaseService.client
                    .from('profiles')
                    .update({'afia_id': candidate}).eq('id', user.id);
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
      // IMPORTANT: never convert or use email as the primary id.
      // If upsert fails due to duplicate constraints, do not overwrite existing
      // profile `id` by updating rows matched on email — that can break the
      // invariant that `auth.users.id`, `profiles.id` and all `user_id` columns
      // must be the same UUID.
      if (kDebugMode) debugPrint('Failed initial upsert profile (preserving existing ids): $e');
      // Best effort: leave existing rows unchanged and avoid auto-migration.
      // Manual migration should be performed in the Supabase dashboard if needed.
    }
  }

  Future<void> upsertCurrentUserProfile({required String name}) async {
    final user    = SupabaseService.currentUser;
    final session = SupabaseService.auth.currentSession;
    if (user == null || session == null) return;

    try {
      await SupabaseService.client.from('profiles').upsert(
        {
          'id':         user.id,
          'email':      user.email,
          'full_name':  name,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'id',
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to upsert profile: $e');
      rethrow;
    }
  }

  // ─── Session Sync ─────────────────────────────────────────────────────────────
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

  // ─── Auth Actions ─────────────────────────────────────────────────────────────
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;
      final response = await SupabaseService.auth.signUp(
        email:           email.trim(),
        password:        password.trim(),
        data:            {'full_name': fullName},
        emailRedirectTo: SupabaseService.authRedirectUrl,
      );
      _pendingEmail    = email.trim();
      _pendingPassword = password.trim();
      await _persistPendingCredentials();
      _user = response.session?.user;
      // Persist accepted terms if user signed up successfully and accepted locally
      if (response.user != null && _acceptedTerms) {
        try {
          await SupabaseService.upsertProfile(
            id: response.user!.id,
            fullName: fullName,
            email: email.trim(),
            termsAgreed: true,
            termsAgreedAt: DateTime.now().toIso8601String(),
          );
        } catch (_) {
          // best-effort, do not fail signup on DB write error
        }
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
      final response = await SupabaseService.auth.signInWithPassword(
        email:    email.trim(),
        password: password.trim(),
      );
      _user        = response.user;
      _oauthIntent = null;
      _pendingEmail    = email.trim();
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

      if (msg.contains('email not confirmed') || msg.contains('not confirmed')) {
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
      _user        = null;
      _oauthIntent = null;
      await _clearLastRoute();
      _setLoading(false);
    } catch (_) {
      _errorMessage = AppStrings.failedToSignOut;
      _setLoading(false);
    }
  }

  Future<bool> signInPending() async {
    await _loadPendingCredentials();
    if (_pendingEmail == null || _pendingPassword == null) return false;
    return await signInWithEmail(
      email:    _pendingEmail!,
      password: _pendingPassword!,
    );
  }

  Future<bool> signInWithGoogle({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent  = intent;
      return await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo:           SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
        queryParams: const {
          'prompt':      'select_account',
          'access_type': 'offline',
        },
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> signInWithApple({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent  = intent;
      return await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo:           SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
    } catch (e) {
      _errorMessage = e.toString();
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
        type:  OtpType.signup,
        email: email.trim(),
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────────
  Future<void> setLastRoute(String route) async {
    _lastRoute = route;
    notifyListeners();
    await _secureStorage.write(key: _lastRouteKey, value: route);
  }

  Future<void> _loadLastRoute() async {
    final stored = await _secureStorage.read(key: _lastRouteKey);
    if (stored != null) { _lastRoute = stored; notifyListeners(); }
  }

  Future<void> _clearLastRoute() async {
    _lastRoute = null;
    await _secureStorage.delete(key: _lastRouteKey);
  }

  Future<void> _persistPendingCredentials() async {
    if (_pendingEmail == null || _pendingPassword == null) return;
    await _secureStorage.write(key: _pendingEmailKey,    value: _pendingEmail);
    await _secureStorage.write(key: _pendingPasswordKey, value: _pendingPassword);
  }

  Future<void> _loadPendingCredentials() async {
    _pendingEmail    = await _secureStorage.read(key: _pendingEmailKey);
    _pendingPassword = await _secureStorage.read(key: _pendingPasswordKey);
  }

  void clearError()               { _errorMessage = null; notifyListeners(); }
  void clearPasswordRecoveryFlag(){ _isPasswordRecovery = false; notifyListeners(); }
  void clearOAuthIntent()         { _oauthIntent = null; notifyListeners(); }

  void toggleObscurePasswordSignIn() {
    _obscurePasswordSignIn = !_obscurePasswordSignIn;
    notifyListeners();
  }

  void toggleObscurePasswordSignUp() {
    _obscurePasswordSignUp = !_obscurePasswordSignUp;
    notifyListeners();
  }

  void setRememberMe(bool value)    { _rememberMe = value; notifyListeners(); }
  void setAcceptedTerms(bool value) { _acceptedTerms = value; notifyListeners(); }
  void _setLoading(bool value)      { _isLoading = value; notifyListeners(); }

  
}