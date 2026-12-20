import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Environment-driven frontend configuration (no secrets stored on client).
class AppConfig {
  AppConfig._();

  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the FastAPI backend, configurable via `--dart-define=API_BASE_URL=...`.
  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) {
      return _envApiBaseUrl.endsWith('/')
          ? _envApiBaseUrl.substring(0, _envApiBaseUrl.length - 1)
          : _envApiBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  /// Default timeout for backend API requests.
  static const Duration requestTimeout = Duration(seconds: 10);
}
