// ViewModel Layer - State management and UI coordination
// Location: lib/features/auth/viewmodel/auth_provider.dart

import 'package:afiawellness/features/auth/services/auth_service.dart';
import 'package:afiawellness/core/utils/last_app_route_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../settings/viewmodel/settings_viewmodel.dart';
import '../model/auth_models.dart';
import '../repository/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  // Static OAuth flag (shared across app)
  static bool oauthInProgress = false;

  // Dependencies
  late final AuthRepository _repository;
  late final AuthService _service;

  // State
  bool _isLoading = false;
  String? _errorMessage;
  User? _user;
  OAuthIntent? _oauthIntent;
  PendingCredentials? _pendingCredentials;
  String? _lastRoute;
  bool _obscurePasswordSignIn = true;
  bool _obscurePasswordSignUp = true;
  bool _rememberMe = false;
  bool _acceptedTerms = false;
  bool _isPasswordRecovery = false;

  // Getters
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
  String? get pendingEmail => _pendingCredentials?.email;
  String? get pendingPassword => _pendingCredentials?.password;

  AuthProvider() {
    _repository = AuthRepository();
    _service = AuthService(_repository);
    _user = SupabaseService.currentUser ?? SupabaseService.auth.currentSession?.user;
    _listenToAuthChanges();
    _loadPendingCredentials();
    _loadLastRoute();
    _initializeSession();
  }

  // ==================== Initialization ====================

  Future<void> _initializeSession() async {
    try {
      await _service.syncSessionOnStart();

      final currentSession = SupabaseService.auth.currentSession;
      if (currentSession != null) {
        await refreshCurrentSession();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Session initialization failed: $e');
    }
  }

  // ==================== Auth State Listener ====================

  void _listenToAuthChanges() {
    SupabaseService.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      final event = data.event;

      if (kDebugMode) {
        debugPrint('Ã°Å¸â€Â Auth event: $event, user=${session?.user.email}');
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

        if (!isEmailUnconfirmed) {
          await _service.upsertProfile(_user!);
        }

        if (event == AuthChangeEvent.signedIn ||
            event == AuthChangeEvent.tokenRefreshed) {
          await _service.saveSessionTokens(session);

          if (event == AuthChangeEvent.signedIn) {
            oauthInProgress = false;
            if (kDebugMode) {
              debugPrint(
                'Ã°Å¸â€Â signedIn event Ã¢â€ â€™ oauthInProgress = false',
              );
            }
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

  // ==================== Email Authentication ====================

  bool _isLikelyDuplicateEmailSignupResponse(
    AuthResponse response,
    String email,
  ) {
    final normalizedEmail = email.trim().toLowerCase();
    final user = response.user;
    final userEmail = (user?.email ?? '').trim().toLowerCase();
    final identities = user?.identities;
    final isConfirmedEmail = user?.emailConfirmedAt != null;
    final hasNoIdentities = identities == null || identities.isEmpty;

    bool isOlderExistingAccount() {
      if (user == null) return false;

      try {
        final rawCreatedAt = user.toJson()['created_at']?.toString();
        if (rawCreatedAt == null || rawCreatedAt.trim().isEmpty) {
          return false;
        }

        final createdAt = DateTime.tryParse(rawCreatedAt);
        if (createdAt == null) return false;

        final age = DateTime.now().toUtc().difference(createdAt.toUtc());
        return age >= const Duration(minutes: 2);
      } catch (_) {
        return false;
      }
    }

    // Supabase can return a user object with empty identities when the
    // address is already registered and email confirmations are enabled.
    return user != null &&
        response.session == null &&
        userEmail == normalizedEmail &&
        (isConfirmedEmail || (hasNoIdentities && isOlderExistingAccount()));
  }

  String _duplicateEmailSignupMessage() {
    return 'This email is already registered. Please sign up with another email.';
  }

  Future<bool> _isExistingEmailBySignInProbe({
    required String email,
    required String password,
  }) async {
    try {
      final probeResponse = await _repository.signInWithEmail(
        email: email,
        password: password,
      );

      final probeUser = probeResponse.user ?? probeResponse.session?.user;
      final exists = probeUser != null;

      if (exists) {
        try {
          await SupabaseService.auth.signOut(scope: SignOutScope.local);
        } catch (_) {}
        return true;
      }

      return false;
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();

      if (message.contains('invalid login credentials') ||
          message.contains('already registered') ||
          message.contains('user already')) {
        return true;
      }

      if (message.contains('email not confirmed') ||
          message.contains('not confirmed')) {
        return false;
      }

      return false;
    } catch (_) {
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
      _oauthIntent = null;

      final response = await _repository.signUpWithEmail(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (_isLikelyDuplicateEmailSignupResponse(response, email)) {
        _errorMessage = _duplicateEmailSignupMessage();
        _setLoading(false);
        return false;
      }

      final requiresDuplicateProbe =
          response.user != null && response.session == null;
      if (requiresDuplicateProbe) {
        final alreadyExists = await _isExistingEmailBySignInProbe(
          email: email,
          password: password,
        );

        if (alreadyExists) {
          _errorMessage = _duplicateEmailSignupMessage();
          _setLoading(false);
          return false;
        }
      }

      _pendingCredentials = PendingCredentials(
        email: email.trim(),
        password: password.trim(),
      );
      await _repository.savePendingCredentials(_pendingCredentials!);
      _user = response.session?.user;

      if (response.user != null) {
        await resetBiometricStateForSignup();
      }

      if (response.user != null && _acceptedTerms) {
        try {
          await SupabaseService.upsertProfile(
            id: response.user!.id,
            fullName: fullName,
            email: email.trim(),
          );
        } catch (_) {}

        await _service.upsertUserAgreement(response.user!.id);
      }

      _setLoading(false);
      return response.user != null;
    } on AuthException catch (e) {
      final normalized = e.message.toLowerCase();
      if (normalized.contains('already registered') ||
          normalized.contains('already exists') ||
          normalized.contains('user already')) {
        _errorMessage = _duplicateEmailSignupMessage();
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

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;
      oauthInProgress = false;

      final response = await _repository.signInWithEmail(
        email: email,
        password: password,
      );

      _user = response.user;
      _oauthIntent = null;
      _pendingCredentials = PendingCredentials(
        email: email.trim(),
        password: password.trim(),
      );
      await _repository.savePendingCredentials(_pendingCredentials!);
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();
      final normalizedEmail = email.trim().toLowerCase();
      await _loadPendingCredentials();

      final isPendingMatch =
          _pendingCredentials != null &&
          _pendingCredentials!.email.toLowerCase() == normalizedEmail;

      if (msg.contains('email not confirmed') ||
          msg.contains('not confirmed')) {
        _errorMessage = AppStrings.pleaseVerifyEmail;
      } else if (msg.contains('invalid login credentials')) {
        _errorMessage = isPendingMatch
            ? AppStrings.pleaseVerifyEmail
            : AppStrings.signInPasswordIncorrect;
      } else if (msg.contains('invalid email')) {
        _errorMessage = AppStrings.pleaseEnterValidEmail;
      } else if (msg.contains('password')) {
        _errorMessage = AppStrings.signInPasswordIncorrect;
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

  Future<bool> signInPending() async {
    await _loadPendingCredentials();
    if (_pendingCredentials == null) {
      if (kDebugMode) debugPrint('Ã¢Å¡Â Ã¯Â¸Â No pending credentials found');
      return false;
    }

    if (kDebugMode) {
      debugPrint(
        'Ã°Å¸â€Â Attempting signin with pending credentials: ${_pendingCredentials!.email}',
      );
    }

    return await signInWithEmail(
      email: _pendingCredentials!.email,
      password: _pendingCredentials!.password,
    );
  }

  // ==================== OAuth Authentication ====================

  Future<bool> signInWithGoogle({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent = intent;
      oauthInProgress = true;

      if (kDebugMode) {
        debugPrint(
          'Ã°Å¸â€Â Google OAuth start: redirect=${SupabaseService.authRedirectUrl}',
        );
      }

      final ok = await _repository.signInWithOAuth(
        provider: OAuthProvider.google,
        queryParams: const {
          'prompt': 'select_account',
          'access_type': 'offline',
        },
      );

      if (!ok) {
        oauthInProgress = false;
        if (kDebugMode) {
          debugPrint('Ã¢Å¡Â Ã¯Â¸Â Google OAuth failed to launch');
        }
      }
      return ok;
    } catch (e) {
      oauthInProgress = false;
      _errorMessage = e.toString();
      if (kDebugMode) debugPrint('Ã¢ÂÅ’ Google OAuth error: $e');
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
          'Ã°Å¸â€Â Apple OAuth start: redirect=${SupabaseService.authRedirectUrl}',
        );
      }

      final ok = await _repository.signInWithOAuth(
        provider: OAuthProvider.apple,
      );

      if (!ok) {
        oauthInProgress = false;
        if (kDebugMode) debugPrint('Ã¢Å¡Â Ã¯Â¸Â Apple OAuth failed to launch');
      }
      return ok;
    } catch (e) {
      oauthInProgress = false;
      _errorMessage = e.toString();
      if (kDebugMode) debugPrint('Ã¢ÂÅ’ Apple OAuth error: $e');
      return false;
    }
  }

  // ==================== Sign Out ====================

  Future<void> signOut() async {
    try {
      _setLoading(true);
      await _repository.signOut();
      _user = null;
      _oauthIntent = null;
      oauthInProgress = false;
      await _repository.clearLastRoute();
      await LastAppRouteHelper.clearLastAppRoute();
      await _repository.clearTokens();
      await SettingsViewModel.clearCachedDemographics();
      _setLoading(false);
    } catch (_) {
      _errorMessage = AppStrings.failedToSignOut;
      _setLoading(false);
    }
  }

  // ==================== Password Management ====================

  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _errorMessage = null;
      await _repository.sendPasswordResetEmail(email);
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
      await _repository.updatePassword(newPassword);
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
      await _repository.resendSignupVerification(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // ==================== Session Management ====================

  Future<bool> refreshCurrentSession() async {
    try {
      final success = await _service.refreshCurrentSession();
      _user = SupabaseService.currentUser ?? SupabaseService.auth.currentSession?.user;
      notifyListeners();
      return success;
    } catch (e) {
      if (kDebugMode) debugPrint('Session refresh failed: $e');
      return false;
    }
  }

  Future<bool> restoreSessionFromBiometric() async {
    try {
      final success = await _service.restoreSessionFromBiometric();
      if (success) {
        _user = SupabaseService.currentUser ?? SupabaseService.auth.currentSession?.user;
        notifyListeners();
      }
      return success;
    } catch (e) {
      if (kDebugMode) debugPrint('Biometric restore error: $e');
      return false;
    }
  }

  Future<void> resetBiometricStateForSignup() async {
    try {
      const storage = FlutterSecureStorage();
      const biometricKeys = <String>[
        'biometric_enabled',
        'biometric_explicitly_enabled',
        'biometric_persisted_session',
        'biometric_saved_email',
        'biometric_saved_access_token',
        'biometric_saved_refresh_token',
        'biometric_enabled_email',
      ];

      for (final key in biometricKeys) {
        await storage.delete(key: key);
      }

      if (kDebugMode) {
        debugPrint('Biometric state reset for signup flow');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to reset biometric state for signup flow: $e');
      }
    }
  }

  Future<String?> getBiometricToken() async {
    return await _service.getBiometricToken();
  }

  Future<AuthProviderType> getSavedProviderType() async {
    return await _service.getSavedProviderType();
  }

  Future<bool> waitForSignedInUser({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    return await _service.waitForSignedInUser(
      timeout: timeout,
      isOAuthInProgress: () => oauthInProgress,
    );
  }

  // ==================== Pending Credentials ====================

  Future<void> _loadPendingCredentials() async {
    _pendingCredentials = await _repository.getPendingCredentials();
    if (kDebugMode) {
      debugPrint('Loaded pending credentials: email=${_pendingCredentials?.email}, password=${_pendingCredentials?.password != null ? "present" : "null"}');
    }
  }

  Future<void> clearPendingCredentials() async {
    _pendingCredentials = null;
    await _repository.clearPendingCredentials();
  }

  Future<void> ensurePendingCredentialsLoaded() async {
    if (_pendingCredentials == null) {
      await _loadPendingCredentials();
    }
  }

  // ==================== Session Management ====================

  Future<void> saveCurrentSessionTokens() async {
    final session = SupabaseService.auth.currentSession;
    if (session != null) {
      await _service.saveSessionTokens(session);
    }
  }

  // ==================== Last Route ====================

  Future<void> setLastRoute(String route) async {
    _lastRoute = route;
    notifyListeners();
    await _repository.saveLastRoute(route);
  }

  Future<void> _loadLastRoute() async {
    _lastRoute = await _repository.getLastRoute();
    notifyListeners();
  }

  // ==================== UI State Management ====================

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

  // ==================== Profile Management ====================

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
}
