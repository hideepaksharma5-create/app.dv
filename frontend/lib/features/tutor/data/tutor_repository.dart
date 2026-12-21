import 'package:students_own_ai/core/network/api_client.dart';
import 'package:students_own_ai/features/tutor/domain/tutor_models.dart';

/// Repository connecting the Flutter AI Study Tutor to FastAPI endpoints.
class TutorRepository {
  const TutorRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<TutorConversation>> listConversations(String accessToken) async {
    final items = await _apiClient.getJsonList(
      '/api/v1/tutor/conversations',
      bearerToken: accessToken,
    );
    return items
        .whereType<Map<String, dynamic>>()
        .map(TutorConversation.fromJson)
        .toList();
  }

  Future<List<TutorMessage>> getConversationMessages({
    required String accessToken,
    required String conversationId,
  }) async {
    final data = await _apiClient.getJsonObject(
      '/api/v1/tutor/conversations/$conversationId/messages',
      bearerToken: accessToken,
    );
    final rawMessages = data['messages'] as List<dynamic>? ?? const [];
    return rawMessages
        .whereType<Map<String, dynamic>>()
        .map(TutorMessage.fromJson)
        .toList();
  }

  Future<void> deleteConversation({
    required String accessToken,
    required String conversationId,
  }) async {
    await _apiClient.deleteJsonObject(
      '/api/v1/tutor/conversations/$conversationId',
      bearerToken: accessToken,
    );
  }

  Stream<TutorStreamEvent> streamChat({
    required String accessToken,
    required String message,
    required String languageCode,
    required String difficultyCode,
    String? conversationId,
    String? subject,
  }) {
    return _apiClient
        .postSseStream(
          '/api/v1/tutor/chat/stream',
          bearerToken: accessToken,
          body: {
            'message': message,
            'language': languageCode,
            'difficulty': difficultyCode,
            'conversation_id': ?conversationId,
            if (subject != null && subject.trim().isNotEmpty)
              'subject': subject.trim(),
          },
        )
        .map(TutorStreamEvent.fromJson);
  }
}
