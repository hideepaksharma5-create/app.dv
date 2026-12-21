/// Authenticated student session state (pure Dart domain model).
class AuthSession {
  const AuthSession({
    required this.uid,
    required this.accessToken,
    this.email,
    this.displayName,
    this.authProvider = 'dev',
  });

  final String uid;
  final String accessToken;
  final String? email;
  final String? displayName;
  final String authProvider;
}
