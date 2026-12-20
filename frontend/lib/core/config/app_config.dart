/// Environment-driven frontend configuration (no secrets stored on client).
class AppConfig {
  AppConfig._();

  /// Base URL of the FastAPI backend, configurable via `--dart-define=API_BASE_URL=...`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  /// Default timeout for backend API requests.
  static const Duration requestTimeout = Duration(seconds: 10);
}
