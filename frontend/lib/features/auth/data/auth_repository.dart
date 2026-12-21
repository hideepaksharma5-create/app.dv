import 'package:students_own_ai/core/network/api_client.dart';
import 'package:students_own_ai/features/auth/domain/auth_session.dart';

/// Communicates with backend authentication endpoints.
class AuthRepository {
  const AuthRepository(this._apiClient);

  final ApiClient _apiClient;

  /// Signs in using the gated development-only token endpoint.
  Future<AuthSession> signInWithDevToken({
    required String email,
    String? displayName,
  }) async {
    final data = await _apiClient.postJsonObject(
      '/api/v1/auth/dev-token',
      body: {
        'email': email.trim(),
        if (displayName != null && displayName.trim().isNotEmpty)
          'display_name': displayName.trim(),
      },
    );
    return AuthSession(
      uid: (data['uid'] as String?) ?? '',
      accessToken: (data['access_token'] as String?) ?? '',
      email: data['email'] as String?,
      displayName: data['name'] as String?,
      authProvider: (data['auth_provider'] as String?) ?? 'dev',
    );
  }

  /// Verifies an existing bearer token (e.g. Firebase ID token or dev token).
  Future<AuthSession> verifyBearerToken(String accessToken) async {
    final data = await _apiClient.getJsonObject(
      '/api/v1/auth/me',
      bearerToken: accessToken,
    );
    return AuthSession(
      uid: (data['uid'] as String?) ?? '',
      accessToken: accessToken,
      email: data['email'] as String?,
      displayName: data['name'] as String?,
      authProvider: (data['auth_provider'] as String?) ?? 'firebase',
    );
  }
}
