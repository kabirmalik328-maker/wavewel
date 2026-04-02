class AuthActionResult {
  final bool success;
  final String? message;
  final String? navigateTo;

  const AuthActionResult({
    required this.success,
    this.message,
    this.navigateTo,
  });
}
