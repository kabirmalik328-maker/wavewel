import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum OAuthIntent {
  signin,
  signup,
}

class AuthProvider extends ChangeNotifier {
  static const String _pendingEmailKey = 'pending_email';
  static const String _pendingPasswordKey = 'pending_password';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  bool _isLoading = false;
  String? _errorMessage;
  User? _user;
  OAuthIntent? _oauthIntent;

  String? _pendingEmail;
  String? _pendingPassword;

  // UI state for sign-in/sign-up screens
  bool _obscurePasswordSignIn = true;
  bool _obscurePasswordSignUp = true;
  bool _rememberMe = false;
  bool _acceptedTerms = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get user => _user;
  bool get isAuthenticated => _user != null;
  OAuthIntent? get oauthIntent => _oauthIntent;

  // UI state getters
  bool get obscurePasswordSignIn => _obscurePasswordSignIn;
  bool get obscurePasswordSignUp => _obscurePasswordSignUp;
  bool get rememberMe => _rememberMe;
  bool get acceptedTerms => _acceptedTerms;

  AuthProvider() {
    _user = SupabaseService.currentUser;
    _listenToAuthChanges();
    _loadPendingCredentials();
  }

  void _listenToAuthChanges() {
    SupabaseService.auth.onAuthStateChange.listen((data) {
      _user = data.session?.user;
      notifyListeners();
    });
  }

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
      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      final message = e.message.toLowerCase();
      if (_pendingEmail == null || _pendingPassword == null) {
        await _loadPendingCredentials();
      }
      final isPendingMatch = _pendingEmail != null &&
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
    } catch (e) {
      _errorMessage = AppStrings.unexpectedError;
      _setLoading(false);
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

      final response = await SupabaseService.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );

      // If Supabase returns a session, sign out to force verification flow
      if (response.session != null) {
        try {
          await SupabaseService.auth.signOut();
          _user = null;
        } catch (_) {
          // ignore sign-out failures and continue
        }
      }

      // Don't set _user here since email verification is required
      // The user will be signed in automatically after email verification
      _setLoading(false);

      _pendingEmail = email;
      _pendingPassword = password;
      await _persistPendingCredentials();

      return response.user != null;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      _setLoading(false);
      return false;
    } catch (e) {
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
      _pendingEmail = null;
      _pendingPassword = null;
      await _clearPendingCredentials();
      _setLoading(false);
    } catch (e) {
      _errorMessage = AppStrings.failedToSignOut;
      _setLoading(false);
    }
  }

  Future<bool> signInPending() async {
    if (_pendingEmail == null || _pendingPassword == null) {
      await _loadPendingCredentials();
    }
    if (_pendingEmail == null || _pendingPassword == null) return false;
    debugPrint('Attempting signInPending for $_pendingEmail');
    final success = await signInWithEmail(
      email: _pendingEmail!,
      password: _pendingPassword!,
    );
    debugPrint('signInPending result: $success');
    if (success) {
      _pendingEmail = null;
      _pendingPassword = null;
      await _clearPendingCredentials();
    }
    return success;
  }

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

  Future<void> _clearPendingCredentials() async {
    await _secureStorage.delete(key: _pendingEmailKey);
    await _secureStorage.delete(key: _pendingPasswordKey);
  }

  /// Sign in with Google OAuth
  Future<bool> signInWithGoogle({required OAuthIntent intent}) async {
    try {
      _errorMessage = null;
      _oauthIntent = intent;

      final response = await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
        // Force Google to show account chooser instead of auto-redirecting
        queryParams: const {
          'prompt': 'select_account',
        },
      );

      return response;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = AppStrings.unexpectedError;
      return false;
    }
  }

  /// Sign in with Apple OAuth
  Future<bool> signInWithApple() async {
    try {
      _errorMessage = null;

      final response = await SupabaseService.client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: SupabaseService.authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );

      return response;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = AppStrings.unexpectedError;
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setErrorMessage(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  // UI state togglers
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
