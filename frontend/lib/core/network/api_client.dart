import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:students_own_ai/core/config/app_config.dart';

/// Structured exception thrown when a backend API call fails.
class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() {
    if (statusCode != null) {
      return 'ApiException($statusCode): $message';
    }
    return 'ApiException: $message';
  }
}

/// HTTP client wrapper for communicating with the Student's Own AI FastAPI backend.
class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    this.timeout = AppConfig.requestTimeout,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _baseUrl = _normalizeBaseUrl(baseUrl ?? AppConfig.apiBaseUrl);

  final http.Client _client;
  final bool _ownsClient;
  final String _baseUrl;
  final Duration timeout;

  String get baseUrl => _baseUrl;

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  /// Calls `GET /health` on the backend and returns the decoded health payload.
  Future<Map<String, dynamic>> getHealth() async {
    final uri = Uri.parse('$_baseUrl/health');
    final http.Response response;

    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException catch (exc) {
      throw ApiException(
        message:
            'Backend health request timed out after ${timeout.inSeconds}s.',
        cause: exc,
      );
    } on http.ClientException catch (exc) {
      throw ApiException(
        message: 'Unable to reach the backend service: ${exc.message}',
        cause: exc,
      );
    } catch (exc) {
      throw ApiException(
        message: 'Unexpected error while contacting the backend service.',
        cause: exc,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: _extractErrorMessage(response.body, response.statusCode),
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object from /health.');
      }
      return decoded;
    } on FormatException catch (exc) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Invalid JSON response from /health.',
        cause: exc,
      );
    }
  }

  static String _extractErrorMessage(String body, int statusCode) {
    if (body.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          final detail = decoded['detail'] ?? decoded['message'];
          if (detail is String && detail.trim().isNotEmpty) {
            return detail.trim();
          }
        }
      } on FormatException {
        // Fall back to generic status message when error body is not JSON.
      }
    }
    return 'Backend returned HTTP $statusCode.';
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
