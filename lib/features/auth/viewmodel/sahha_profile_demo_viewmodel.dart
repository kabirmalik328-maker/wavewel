import 'package:flutter/foundation.dart';
import 'package:afiawellness/shared/services/sahha_user_profile_service.dart';

/// ViewModel for managing Sahha profile authentication demo functionality.
///
/// This ViewModel handles authentication state, profile token management,
/// and provides status updates for UI feedback.
class SahhaProfileDemoViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String _statusMessage = 'Ready';
  bool? _isAuthenticated;
  String? _profileToken;
  String? _currentExternalId;

  // Getters
  bool get isLoading => _isLoading;
  String get statusMessage => _statusMessage;
  bool? get isAuthenticated => _isAuthenticated;
  String? get profileToken => _profileToken;
  String? get currentExternalId => _currentExternalId;

  set currentExternalId(String? value) {
    _currentExternalId = value;
    notifyListeners();
  }

  /// Checks the initial authentication status and retrieves the profile token.
  ///
  /// Updates [_isAuthenticated] and [_profileToken] based on the current state.
  /// Sets appropriate status messages for UI feedback.
  Future<void> checkInitialStatus() async {
    await _executeWithLoadingState(
      loadingMessage: 'Checking authentication status...',
      action: () async {
        final isAuth = await SahhaUserProfileService.isAuthenticated();
        final token = await SahhaUserProfileService.getProfileToken();

        _isAuthenticated = isAuth;
        _profileToken = token;
        _statusMessage = isAuth ? 'âœ… Already authenticated' : 'âŒ Not authenticated';
      },
      errorMessage: 'Failed to check authentication status',
    );
  }

  /// Authenticates a user with the provided [externalId].
  ///
  /// Validates that [externalId] is not empty before attempting authentication.
  /// On success, updates [_currentExternalId] and refreshes the authentication status.
  Future<void> authenticateWithSDK(String externalId) async {
    if (externalId.isEmpty) {
      _statusMessage = 'âŒ Please enter an External ID';
      notifyListeners();
      return;
    }

    await _executeWithLoadingState(
      loadingMessage: 'Authenticating with SDK...',
      action: () async {
        final success = await SahhaUserProfileService.authenticateWithSDK(externalId: externalId);
        if (success) {
          _currentExternalId = externalId;
          _statusMessage = 'âœ… Authenticated successfully!';
          await checkInitialStatus();
        } else {
          _statusMessage = 'âŒ Authentication failed';
        }
      },
      errorMessage: 'Authentication failed',
    );
  }

  /// Authenticates the current Supabase user.
  ///
  /// Retrieves the external ID from the authentication result and updates
  /// the current state accordingly.
  Future<void> authenticateCurrentUser() async {
    await _executeWithLoadingState(
      loadingMessage: 'Authenticating current Supabase user...',
      action: () async {
        final result = await SahhaUserProfileService.authenticateCurrentUser();
        if (result['success']) {
          _currentExternalId = result['externalId'];
          _statusMessage = 'âœ… Current user authenticated!\nExternal ID: ${result['externalId']}';
          await checkInitialStatus();
        } else {
          _statusMessage = 'âŒ Error: ${result['error']}';
        }
      },
      errorMessage: 'Failed to authenticate current user',
    );
  }

  /// Checks if the user is currently authenticated.
  ///
  /// Updates [_isAuthenticated] with the current authentication state.
  Future<void> checkAuthentication() async {
    await _executeWithLoadingState(
      loadingMessage: 'Checking authentication...',
      action: () async {
        final isAuth = await SahhaUserProfileService.isAuthenticated();
        _isAuthenticated = isAuth;
        _statusMessage = isAuth ? 'âœ… User is authenticated' : 'âŒ User is not authenticated';
      },
      errorMessage: 'Failed to check authentication',
    );
  }

  /// Retrieves the current profile token.
  ///
  /// Updates [_profileToken] with the retrieved token or null if unavailable.
  /// Truncates the token display for security and readability.
  Future<void> getProfileToken() async {
    await _executeWithLoadingState(
      loadingMessage: 'Getting profile token...',
      action: () async {
        final token = await SahhaUserProfileService.getProfileToken();
        _profileToken = token;
        _statusMessage = token != null
            ? 'âœ… Profile token retrieved\n${_truncateToken(token)}'
            : 'âŒ No token available (user not authenticated)';
      },
      errorMessage: 'Failed to retrieve profile token',
    );
  }

  /// Deauthenticates the current user.
  ///
  /// Clears all authentication-related state on success.
  Future<void> deauthenticate() async {
    await _executeWithLoadingState(
      loadingMessage: 'Deauthenticating...',
      action: () async {
        final success = await SahhaUserProfileService.deauthenticate();
        if (success) {
          _isAuthenticated = false;
          _profileToken = null;
          _currentExternalId = null;
          _statusMessage = 'âœ… Deauthenticated successfully!';
        } else {
          _statusMessage = 'âŒ Deauthentication failed';
        }
      },
      errorMessage: 'Deauthentication failed',
    );
  }

  /// Switches to a different user with the provided [newExternalId].
  ///
  /// Validates that [newExternalId] is not empty before attempting the switch.
  /// On success, updates [_currentExternalId] and refreshes the authentication status.
  Future<void> switchUser(String newExternalId) async {
    if (newExternalId.isEmpty) {
      _statusMessage = 'âŒ Please enter a new External ID';
      notifyListeners();
      return;
    }

    await _executeWithLoadingState(
      loadingMessage: 'Switching user...',
      action: () async {
        final result = await SahhaUserProfileService.switchUser(newExternalId: newExternalId);
        if (result['success']) {
          _currentExternalId = newExternalId;
          _statusMessage = 'âœ… Switched to new user!';
          await checkInitialStatus();
        } else {
          _statusMessage = 'âŒ Error: ${result['error']}';
        }
      },
      errorMessage: 'Failed to switch user',
    );
  }

  /// Executes an async action with loading state management.
  ///
  /// This helper method centralizes the loading state pattern, reducing code duplication
  /// and ensuring consistent error handling across all async operations.
  ///
  /// Parameters:
  /// - [loadingMessage]: The message to display while the action is executing
  /// - [action]: The async action to execute
  /// - [errorMessage]: A user-friendly error message to display if the action fails
  Future<void> _executeWithLoadingState({
    required String loadingMessage,
    required Future<void> Function() action,
    required String errorMessage,
  }) async {
    _setLoading(true, loadingMessage);

    try {
      await action();
    } catch (e, stackTrace) {
      // Log error for debugging in debug mode
      if (kDebugMode) {
        debugPrint('âŒ $errorMessage: $e');
        debugPrint('Stack trace: $stackTrace');
      }

      // Set user-friendly error message
      _statusMessage = 'âŒ $errorMessage: ${_formatError(e)}';
    } finally {
      _setLoading(false);
    }
  }

  /// Updates the loading state and optionally the status message.
  ///
  /// This method is kept private to ensure consistent state management
  /// and to prevent external code from directly manipulating loading state.
  void _setLoading(bool loading, [String? status]) {
    _isLoading = loading;
    if (status != null) _statusMessage = status;
    notifyListeners();
  }

  /// Truncates a token string for display purposes.
  ///
  /// Shows the first 50 characters followed by ellipsis for security
  /// and readability. Returns the full token if it's shorter than 50 characters.
  String _truncateToken(String token) {
    const maxLength = 50;
    if (token.length <= maxLength) return token;
    return '${token.substring(0, maxLength)}...';
  }

  /// Formats an error object for user-friendly display.
  ///
  /// Extracts meaningful error messages from common exception types
  /// and provides a fallback for unknown error types.
  String _formatError(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceFirst('Exception: ', '');
    }
    return error.toString();
  }
}
