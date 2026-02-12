import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_strings.dart';

enum OAuthIntent { signin, signup }

class AuthProvider extends ChangeNotifier {
  static const String _pendingEmailKey = 'pending_email';
  static const String _pendingPasswordKey = 'pending_password';
  static const String _lastRouteKey = 'last_route';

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

  String? get lastRoute => _lastRoute;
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

  // ✅ NEW: expose pending creds (for biometric enable flow)
  String? get pendingEmail => _pendingEmail;
  String? get pendingPassword => _pendingPassword;

  AuthProvider() {
    _user = SupabaseService.currentUser;
    _listenToAuthChanges();
    _loadPendingCredentials();
    _loadLastRoute();
    _syncSessionOnStart();
  }

  void _listenToAuthChanges() {
    SupabaseService.auth.onAuthStateChange.listen((data) async {
      if (kDebugMode) {
        debugPrint('Auth event: ${data.event}, user=${data.session?.user.email}');
      }
      
      // Handle password recovery event
      if (data.event == AuthChangeEvent.passwordRecovery) {
        _isPasswordRecovery = true;
        _user = data.session?.user;
        notifyListeners();
        return;
      }
      
      _user = data.session?.user;
      if (_user != null) {
        // Upsert profile row in DB so we store basic info (name/email/avatar)
        try {
          await SupabaseService.upsertProfile(
            id: _user!.id,
            fullName: _user!.userMetadata?['full_name'] ?? _user!.userMetadata?['name'],
            email: _user!.email,
            avatarUrl: _user!.userMetadata?['avatar_url'] ?? _user!.userMetadata?['picture'],
          );
        } catch (e) {
          if (kDebugMode) debugPrint('Failed to upsert profile on auth change: $e');
        }
        _oauthIntent = null;
        _isPasswordRecovery = false;
      }
      notifyListeners();
    });
  }
  
  void clearPasswordRecoveryFlag() {
    _isPasswordRecovery = false;
    notifyListeners();
  }

  Future<void> _syncSessionOnStart() async {
    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {}
    _user = SupabaseService.auth.currentUser;
    notifyListeners();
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

  // -------------------------
// SignUp (FIXED)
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
      email: email,
      password: password,
      data: {'full_name': fullName},
      emailRedirectTo: SupabaseService.authRedirectUrl,
    );

    // ✅ store pending creds for verification + biometric later
    _pendingEmail = email;
    _pendingPassword = password;
    await _persistPendingCredentials();

    // ✅ If session exists, user is authenticated.
    // If session is null => email confirmation is required (normal behavior).
    _user = response.session?.user;

    _setLoading(false);

    // user created?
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
  // SignIn
  // -------------------------
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      final response = await SupabaseService.auth.signInWithPassword(
        email: email,
        password: password,
      );

      _user = response.user;
      _oauthIntent = null;

      // ✅ also keep as pending for biometric enabling
      _pendingEmail = email;
      _pendingPassword = password;
      await _persistPendingCredentials();

      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();

      if (_pendingEmail == null || _pendingPassword == null) {
        await _loadPendingCredentials();
      }

      final isPendingMatch =
          _pendingEmail != null &&
          _pendingEmail!.toLowerCase() == email.toLowerCase();

      if (message.contains('invalid login credentials')) {
        _errorMessage = isPendingMatch
            ? AppStrings.pleaseVerifyEmail
            : AppStrings.invalidLoginCredentials;
      } else if (message.contains('email not confirmed') ||
          message.contains('not confirmed')) {
        _errorMessage = AppStrings.pleaseVerifyEmail;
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
  // SignOut
  // -------------------------
  Future<void> signOut() async {
    try {
      _setLoading(true);

      await SupabaseService.auth.signOut();

      _user = null;
      _oauthIntent = null;

      // keep pending creds if you want biometric after logout
      // (DON'T clear pending here)

      await _clearLastRoute();

      _setLoading(false);
    } catch (_) {
      _errorMessage = AppStrings.failedToSignOut;
      _setLoading(false);
    }
  }

  Future<bool> signInPending() async {
    if (_pendingEmail == null || _pendingPassword == null) {
      await _loadPendingCredentials();
    }
    if (_pendingEmail == null || _pendingPassword == null) return false;

    final success = await signInWithEmail(
      email: _pendingEmail!,
      password: _pendingPassword!,
    );

    return success;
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
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = AppStrings.unexpectedError;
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
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = AppStrings.unexpectedError;
      return false;
    }
  }

  // -------------------------
  // Forgot / Update
  // -------------------------
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      await SupabaseService.auth.resetPasswordForEmail(
        email,
        redirectTo: SupabaseService.authRedirectUrl,
      );

      _setLoading(false);
      return true;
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

  Future<bool> updatePassword(String newPassword) async {
    try {
      _setLoading(true);
      _errorMessage = null;

      await SupabaseService.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      _setLoading(false);
      return true;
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

  Future<bool> resendSignupVerification(String email) async {
    try {
      _errorMessage = null;
      await SupabaseService.auth.resend(type: OtpType.signup, email: email);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = AppStrings.unexpectedError;
      return false;
    }
  }

  // -------------------------
  // Helpers / UI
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
    await _secureStorage.write(
      key: _pendingPasswordKey,
      value: _pendingPassword,
    );
  }

  Future<void> _loadPendingCredentials() async {
    if (_pendingEmail != null && _pendingPassword != null) return;
    final storedEmail = await _secureStorage.read(key: _pendingEmailKey);
    final storedPassword = await _secureStorage.read(key: _pendingPasswordKey);
    if (storedEmail != null && storedPassword != null) {
      _pendingEmail = storedEmail;
      _pendingPassword = storedPassword;
    }
  }
}
