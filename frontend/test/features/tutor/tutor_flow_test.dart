import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/app/app.dart';
import 'package:students_own_ai/core/network/api_client.dart';
import 'package:students_own_ai/core/network/api_client_provider.dart';

void main() {
  testWidgets(
    'End-to-end Tutor flow: sign in, stream reply with citations, and handle offline retry',
    (WidgetTester tester) async {
      var failNextChat = true;
      var conversations = <Map<String, dynamic>>[];

      final mockHttp = MockClient.streaming((request, bodyStream) async {
        final path = request.url.path;

        if (path == '/api/v1/auth/dev-token') {
          final payload = jsonEncode({
            'access_token': 'dev.token.abc',
            'token_type': 'bearer',
            'uid': 'dev_user_1',
            'email': 'student@example.com',
            'name': 'Student',
            'auth_provider': 'dev',
          });
          return http.StreamedResponse(Stream.value(utf8.encode(payload)), 200);
        }

        if (path == '/api/v1/tutor/conversations' && request.method == 'GET') {
          return http.StreamedResponse(
            Stream.value(utf8.encode(jsonEncode(conversations))),
            200,
          );
        }

        if (path == '/api/v1/tutor/chat/stream') {
          if (failNextChat) {
            failNextChat = false;
            throw http.ClientException('Network down');
          }

          conversations = [
            {
              'id': 'conv-1',
              'title': 'What is RAM?',
              'subject': null,
              'language': 'en',
              'difficulty': 'beginner',
              'created_at': '2026-12-20T18:00:00Z',
              'updated_at': '2026-12-20T18:00:00Z',
            },
          ];

          final sse = [
            'data: ${jsonEncode({'type': 'meta', 'conversation_id': 'conv-1'})}\n\n',
            'data: ${jsonEncode({'type': 'delta', 'text': 'RAM stands for '})}\n\n',
            'data: ${jsonEncode({'type': 'delta', 'text': 'Random Access Memory.'})}\n\n',
            'data: ${jsonEncode({
              'type': 'done',
              'conversation_id': 'conv-1',
              'assistant_message_id': 'msg-2',
              'citations': [
                {'source_title': 'Computer Fundamentals', 'page_number': 4},
              ],
            })}\n\n',
          ].join();

          return http.StreamedResponse(
            Stream.value(utf8.encode(sse)),
            200,
            headers: {'content-type': 'text/event-stream'},
          );
        }

        return http.StreamedResponse(
          Stream.value(utf8.encode('{"detail":"Not found"}')),
          404,
        );
      });

      final apiClient = ApiClient(client: mockHttp);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [apiClientProvider.overrideWithValue(apiClient)],
          child: const StudentsOwnAiApp(),
        ),
      );

      // Navigate to AI Tutor tab and sign in
      await tester.tap(find.text('AI Tutor'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to AI Study Tutor'), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Ask anything to get started'), findsOneWidget);

      // First attempt hits simulated offline ClientException and shows Retry
      await tester.enterText(
        find.widgetWithText(TextField, 'Type your study question...'),
        'What is RAM?',
      );
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Offline or server unreachable'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);

      // Retry succeeds and streams response + citations
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('RAM stands for Random Access Memory.'), findsOneWidget);
      expect(find.text('References'), findsOneWidget);
      expect(find.text('• Computer Fundamentals (p. 4)'), findsOneWidget);
    },
  );
}
