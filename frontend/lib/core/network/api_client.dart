import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:students_own_ai/core/config/app_config.dart';

/// Structured exception thrown when a backend API call fails.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.cause,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final Object? cause;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;
  bool get isRateLimited => statusCode == 429;
  bool get isServiceUnavailable => statusCode == 503;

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

  Uri _buildUri(String path) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$_baseUrl$cleanPath');
  }

  Map<String, String> _buildHeaders({
    String? bearerToken,
    bool hasBody = false,
    String accept = 'application/json',
  }) {
    final headers = <String, String>{'Accept': accept};
    if (hasBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (bearerToken != null && bearerToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $bearerToken';
    }
    return headers;
  }

  /// Calls `GET /health` on the backend and returns the decoded health payload.
  Future<Map<String, dynamic>> getHealth() {
    return getJsonObject('/health');
  }

  /// Executes an HTTP GET expecting a JSON object response.
  Future<Map<String, dynamic>> getJsonObject(
    String path, {
    String? bearerToken,
  }) async {
    final decoded = await _sendJson(
      method: 'GET',
      path: path,
      bearerToken: bearerToken,
    );
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Expected a JSON object from backend response.',
      );
    }
    return decoded;
  }

  /// Executes an HTTP GET expecting a JSON array response.
  Future<List<dynamic>> getJsonList(String path, {String? bearerToken}) async {
    final decoded = await _sendJson(
      method: 'GET',
      path: path,
      bearerToken: bearerToken,
    );
    if (decoded is! List<dynamic>) {
      throw const ApiException(
        message: 'Expected a JSON list from backend response.',
      );
    }
    return decoded;
  }

  /// Executes an HTTP POST with a JSON body expecting a JSON object response.
  Future<Map<String, dynamic>> postJsonObject(
    String path, {
    required Map<String, dynamic> body,
    String? bearerToken,
    Duration? requestTimeout,
  }) async {
    final decoded = await _sendJson(
      method: 'POST',
      path: path,
      body: body,
      bearerToken: bearerToken,
      requestTimeout: requestTimeout,
    );
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Expected a JSON object from backend response.',
      );
    }
    return decoded;
  }

  /// Executes an HTTP DELETE expecting a JSON object response.
  Future<Map<String, dynamic>> deleteJsonObject(
    String path, {
    String? bearerToken,
  }) async {
    final decoded = await _sendJson(
      method: 'DELETE',
      path: path,
      bearerToken: bearerToken,
    );
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Expected a JSON object from backend response.',
      );
    }
    return decoded;
  }

  /// Streams Server-Sent Events (`data: {...}`) from a POST endpoint.
  Stream<Map<String, dynamic>> postSseStream(
    String path, {
    required Map<String, dynamic> body,
    String? bearerToken,
    Duration? streamTimeout,
  }) async* {
    final uri = _buildUri(path);
    final req = http.Request('POST', uri)
      ..headers.addAll(
        _buildHeaders(
          bearerToken: bearerToken,
          hasBody: true,
          accept: 'text/event-stream',
        ),
      )
      ..body = jsonEncode(body);

    final effectiveTimeout = streamTimeout ?? const Duration(seconds: 35);
    final http.StreamedResponse streamed;
    try {
      streamed = await _client.send(req).timeout(effectiveTimeout);
    } on TimeoutException catch (exc) {
      throw ApiException(
        message:
            'Backend request timed out after ${effectiveTimeout.inSeconds}s.',
        cause: exc,
        isNetworkError: true,
      );
    } on http.ClientException catch (exc) {
      throw ApiException(
        message: 'Unable to reach the backend service: ${exc.message}',
        cause: exc,
        isNetworkError: true,
      );
    } catch (exc) {
      throw ApiException(
        message: 'Unexpected error while contacting the backend service.',
        cause: exc,
        isNetworkError: true,
      );
    }

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final errorBody = await streamed.stream.bytesToString();
      throw ApiException(
        statusCode: streamed.statusCode,
        message: _extractErrorMessage(errorBody, streamed.statusCode),
      );
    }

    final lines = streamed.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final line in lines.timeout(effectiveTimeout)) {
      if (!line.startsWith('data: ')) {
        continue;
      }
      final rawJson = line.substring(6).trim();
      if (rawJson.isEmpty) {
        continue;
      }
      final decoded = jsonDecode(rawJson);
      if (decoded is Map<String, dynamic>) {
        yield decoded;
      }
    }
  }

  Future<dynamic> _sendJson({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    String? bearerToken,
    Duration? requestTimeout,
  }) async {
    final uri = _buildUri(path);
    final headers = _buildHeaders(
      bearerToken: bearerToken,
      hasBody: body != null,
    );
    final effectiveTimeout = requestTimeout ?? timeout;
    final http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(effectiveTimeout);
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body ?? const {}))
              .timeout(effectiveTimeout);
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(effectiveTimeout);
        default:
          throw UnsupportedError('Unsupported HTTP method: $method');
      }
    } on TimeoutException catch (exc) {
      throw ApiException(
        message:
            'Backend health request timed out after ${effectiveTimeout.inSeconds}s.',
        cause: exc,
        isNetworkError: true,
      );
    } on http.ClientException catch (exc) {
      throw ApiException(
        message: 'Unable to reach the backend service: ${exc.message}',
        cause: exc,
        isNetworkError: true,
      );
    } catch (exc) {
      throw ApiException(
        message: 'Unexpected error while contacting the backend service.',
        cause: exc,
        isNetworkError: true,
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
      if (path == '/health' && decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object from /health.');
      }
      return decoded;
    } on FormatException catch (exc) {
      throw ApiException(
        statusCode: response.statusCode,
        message: path == '/health'
            ? 'Invalid JSON response from /health.'
            : 'Invalid JSON response from $path.',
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
