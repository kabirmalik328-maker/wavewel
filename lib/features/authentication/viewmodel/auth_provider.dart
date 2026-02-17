import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_strings.dart';

enum OAuthIntent { signin, signup }

class AuthProvider extends ChangeNotifier {
  // -------------------------
  // Secure Storage Keys
  // -------------------------
  static const String _pendingEmailKey = 'pending_email';
  static const String _pendingPasswordKey = 'pending_password';
  static const String _lastRouteKey = 'last_route';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // -------------------------
  // State Variables
  // -------------------------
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

  // -------------------------
  // Getters
  // -------------------------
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

  // -------------------------
  // Constructor
  // -------------------------
  AuthProvider() {
    _user = SupabaseService.currentUser;
    _listenToAuthChanges();
    _loadPendingCredentials();
    _loadLastRoute();
    _syncSessionOnStart();
  }

  // -------------------------
  // Auth Listener
  // -------------------------
  void _listenToAuthChanges() {
    SupabaseService.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      final event = data.event;

      if (kDebugMode) {
        debugPrint('Auth event: $event, user=${session?.user.email}');
      }

      // Password recovery
      if (event == AuthChangeEvent.passwordRecovery) {
        _isPasswordRecovery = true;
        _user = session?.user;
        notifyListeners();
        return;
      }

      _user = session?.user;

      // Only upsert if session exists + relevant events
      if (session != null &&
          _user != null &&
          (event == AuthChangeEvent.signedIn ||
              event == AuthChangeEvent.userUpdated ||
              event == AuthChangeEvent.initialSession)) {
        await _safeUpsertProfile(_user!);
      }

      // Reset state on sign-out
      if (event == AuthChangeEvent.signedOut) {
        _user = null;
        _oauthIntent = null;
        _isPasswordRecovery = false;
      }

      notifyListeners();
    });
  }

  // -------------------------
  // Safe Profile Upsert
  // -------------------------
  Future<void> _safeUpsertProfile(User user) async {
    try {
      await SupabaseService.client.from('profiles').upsert({
        'id': user.id,
        'email': user.email,
        'full_name': user.userMetadata?['full_name'] ??
            user.userMetadata?['name'],
        'avatar_url': user.userMetadata?['avatar_url'] ??
            user.userMetadata?['picture'],
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to upsert profile: $e');
    }
  }

  void clearPasswordRecoveryFlag() {
    _isPasswordRecovery = false;
    notifyListeners();
  }

  // -------------------------
  // Session Sync (fix AuthSessionMissing)
  // -------------------------
  Future<void> _syncSessionOnStart() async {
    try {
      final session = SupabaseService.auth.currentSession;

      if (session != null && session.user != null) {
        _user = session.user;
        if (session.refreshToken != null) {
          await SupabaseService.auth.refreshSession();
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Session sync failed: $e');
    }

    notifyListeners();
  }

  // -------------------------
  // Last Route
  // -------------------------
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

  // -------------------------
  // Sign Up
  // -------------------------
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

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

  // -------------------------
  // Sign In
  // -------------------------
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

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
      final isPendingMatch = _pendingEmail != null &&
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

  // -------------------------
  // Sign Out
  // -------------------------
  Future<void> signOut() async {
    try {
      _setLoading(true);

      await SupabaseService.auth.signOut();

      _user = null;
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
      email: _pendingEmail!,
      password: _pendingPassword!,
    );
  }

  // -------------------------
  // OAuth
  // -------------------------
  Future<bool> signInWithGoogle({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent = intent;

      final ok = await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
        queryParams: const {'prompt': 'select_account'},
      );

      return ok;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> signInWithApple({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent = intent;

      final ok = await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );

      return ok;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  // -------------------------
  // Password Reset / Update
  // -------------------------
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

  // -------------------------
  // UI Helpers
  // -------------------------
  void clearError() {
    _errorMessage = null;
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

  // -------------------------
  // Secure Storage Helpers
  // -------------------------
  Future<void> _persistPendingCredentials() async {
    if (_pendingEmail == null || _pendingPassword == null) return;

    await _secureStorage.write(key: _pendingEmailKey, value: _pendingEmail);
    await _secureStorage.write(key: _pendingPasswordKey, value: _pendingPassword);
  }

  Future<void> _loadPendingCredentials() async {
    _pendingEmail = await _secureStorage.read(key: _pendingEmailKey);
    _pendingPassword = await _secureStorage.read(key: _pendingPasswordKey);
  }

  // -------------------------
  // Upsert Current User Profile (UI Button)
  // -------------------------
  Future<void> upsertCurrentUserProfile({required String name}) async {
    final user = SupabaseService.currentUser;
    final session = SupabaseService.auth.currentSession;

    if (user == null || session == null) {
      if (kDebugMode) debugPrint('User not authenticated or session missing.');
      return;
    }

    try {
      await SupabaseService.client.from('profiles').upsert({
        'id': user.id,
        'email': user.email,
        'full_name': name,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id');
    } catch (e) {
      if (kDebugMode) debugPrint("Failed to upsert profile: $e");
      rethrow;
    }
  }
}
