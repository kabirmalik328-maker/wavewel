// Model Layer - Pure data classes and enums
// Location: lib/features/authentication/model/auth_models.dart

/// OAuth intent for sign in or sign up flow
enum OAuthIntent { signin, signup }

/// Authentication provider types
enum AuthProviderType { email, google, apple, unknown }

/// Token data model
class TokenData {
  final String? accessToken;
  final String? refreshToken;
  final String? email;
  final AuthProviderType provider;
  final DateTime savedAt;

  const TokenData({
    this.accessToken,
    this.refreshToken,
    this.email,
    required this.provider,
    required this.savedAt,
  });

  bool get hasValidRefreshToken =>
      refreshToken != null &&
      refreshToken!.isNotEmpty &&
      refreshToken!.length >= 20;

  bool get hasValidAccessToken =>
      accessToken != null && accessToken!.isNotEmpty && accessToken!.length >= 100;

  bool get isExpired {
    final age = DateTime.now().difference(savedAt);
    return age.inDays > 7; // Tokens older than 7 days are considered stale
  }

  TokenData copyWith({
    String? accessToken,
    String? refreshToken,
    String? email,
    AuthProviderType? provider,
    DateTime? savedAt,
  }) {
    return TokenData(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      email: email ?? this.email,
      provider: provider ?? this.provider,
      savedAt: savedAt ?? this.savedAt,
    );
  }
}

/// Pending credentials for email verification flow
class PendingCredentials {
  final String email;
  final String password;

  const PendingCredentials({
    required this.email,
    required this.password,
  });

  PendingCredentials copyWith({
    String? email,
    String? password,
  }) {
    return PendingCredentials(
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }
}

/// Authentication state model
class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final bool isAuthenticated;
  final bool isPasswordRecovery;
  final bool acceptedTerms;
  final OAuthIntent? oauthIntent;
  final String? lastRoute;

  const AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.isAuthenticated = false,
    this.isPasswordRecovery = false,
    this.acceptedTerms = false,
    this.oauthIntent,
    this.lastRoute,
  });

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isAuthenticated,
    bool? isPasswordRecovery,
    bool? acceptedTerms,
    OAuthIntent? oauthIntent,
    String? lastRoute,
    bool clearError = false,
    bool clearOAuthIntent = false,
    bool clearLastRoute = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isPasswordRecovery: isPasswordRecovery ?? this.isPasswordRecovery,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      oauthIntent: clearOAuthIntent ? null : (oauthIntent ?? this.oauthIntent),
      lastRoute: clearLastRoute ? null : (lastRoute ?? this.lastRoute),
    );
  }
}