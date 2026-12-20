import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:students_own_ai/core/config/app_config.dart';
import 'package:students_own_ai/core/network/api_client.dart';

void main() {
  group('ApiClient.getHealth', () {
    test(
      'returns decoded JSON map on 200 OK using AppConfig.apiBaseUrl',
      () async {
        late Uri requestedUri;
        late Map<String, String> requestedHeaders;

        final mockClient = MockClient((request) async {
          requestedUri = request.url;
          requestedHeaders = request.headers;
          return http.Response(
            jsonEncode({
              'status': 'ok',
              'service': "Student's Own AI API",
              'environment': 'development',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final result = await apiClient.getHealth();

        expect(requestedUri.toString(), '${AppConfig.apiBaseUrl}/health');
        expect(requestedHeaders['Accept'], 'application/json');
        expect(result['status'], 'ok');
        expect(result['service'], "Student's Own AI API");
        expect(result['environment'], 'development');
      },
    );

    test('normalizes trailing slash in custom baseUrl', () async {
      late Uri requestedUri;
      final mockClient = MockClient((request) async {
        requestedUri = request.url;
        return http.Response('{"status":"ok"}', 200);
      });

      final apiClient = ApiClient(
        client: mockClient,
        baseUrl: 'https://api.example.com/',
      );
      final result = await apiClient.getHealth();

      expect(requestedUri.toString(), 'https://api.example.com/health');
      expect(result['status'], 'ok');
    });

    test(
      'throws ApiException with statusCode and detail on non-2xx response',
      () async {
        final mockClient = MockClient((_) async {
          return http.Response(
            jsonEncode({'detail': 'Service temporarily unavailable'}),
            503,
          );
        });

        final apiClient = ApiClient(client: mockClient);

        expect(
          () => apiClient.getHealth(),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 503)
                .having(
                  (e) => e.message,
                  'message',
                  'Service temporarily unavailable',
                ),
          ),
        );
      },
    );

    test('throws ApiException on timeout', () async {
      final mockClient = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        return http.Response('{"status":"ok"}', 200);
      });

      final apiClient = ApiClient(
        client: mockClient,
        timeout: const Duration(milliseconds: 10),
      );

      expect(
        () => apiClient.getHealth(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.cause, 'cause', isA<TimeoutException>())
              .having((e) => e.message, 'message', contains('timed out')),
        ),
      );
    });

    test('throws ApiException on network ClientException', () async {
      final mockClient = MockClient((_) async {
        throw http.ClientException('Connection refused');
      });

      final apiClient = ApiClient(client: mockClient);

      expect(
        () => apiClient.getHealth(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.cause, 'cause', isA<http.ClientException>())
              .having(
                (e) => e.message,
                'message',
                contains('Connection refused'),
              ),
        ),
      );
    });

    test('throws ApiException on invalid or non-object JSON payload', () async {
      final mockClient = MockClient((_) async {
        return http.Response('["unexpected-list"]', 200);
      });

      final apiClient = ApiClient(client: mockClient);

      expect(
        () => apiClient.getHealth(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 200)
              .having((e) => e.cause, 'cause', isA<FormatException>()),
        ),
      );
    });
  });
}
