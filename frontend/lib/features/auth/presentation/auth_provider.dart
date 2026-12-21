import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/core/network/api_client.dart';
import 'package:students_own_ai/core/network/api_client_provider.dart';
import 'package:students_own_ai/features/auth/data/auth_repository.dart';
import 'package:students_own_ai/features/auth/domain/auth_session.dart';

/// Immutable authentication UI state.
class AuthState {
  const AuthState({
    this.session,
    this.isLoading = false,
    this.isOffline = false,
    this.errorMessage,
  });

  final AuthSession? session;
  final bool isLoading;
  final bool isOffline;
  final String? errorMessage;

  bool get isAuthenticated =>
      session != null && session!.accessToken.isNotEmpty;

  AuthState copyWith({
    AuthSession? session,
    bool clearSession = false,
    bool? isLoading,
    bool? isOffline,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      session: clearSession ? null : (session ?? this.session),
      isLoading: isLoading ?? this.isLoading,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthRepository get _repository => AuthRepository(ref.read(apiClientProvider));

  Future<bool> signInDev({required String email, String? displayName}) async {
    state = state.copyWith(isLoading: true, clearError: true, isOffline: false);
    try {
      final session = await _repository.signInWithDevToken(
        email: email,
        displayName: displayName,
      );
      state = AuthState(session: session);
      return true;
    } on ApiException catch (exc) {
      state = state.copyWith(
        isLoading: false,
        isOffline: exc.isNetworkError,
        errorMessage: exc.message,
      );
      return false;
    }
  }

  Future<bool> signInWithBearerToken(String token) async {
    state = state.copyWith(isLoading: true, clearError: true, isOffline: false);
    try {
      final session = await _repository.verifyBearerToken(token);
      state = AuthState(session: session);
      return true;
    } on ApiException catch (exc) {
      state = state.copyWith(
        isLoading: false,
        isOffline: exc.isNetworkError,
        errorMessage: exc.message,
      );
      return false;
    }
  }

  void signOut() {
    state = const AuthState();
  }

  void clearError() {
    state = state.copyWith(clearError: true, isOffline: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
