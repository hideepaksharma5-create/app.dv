/// Academic explanation difficulty levels matching backend contract codes.
enum ExplanationDifficulty {
  beginner('beginner'),
  intermediate('intermediate'),
  advanced('advanced');

  const ExplanationDifficulty(this.code);
  final String code;
}

/// Structured citation metadata returned with an AI Tutor answer.
class TutorCitation {
  const TutorCitation({
    required this.sourceTitle,
    this.pageNumber,
    this.excerpt,
  });

  final String sourceTitle;
  final int? pageNumber;
  final String? excerpt;

  factory TutorCitation.fromJson(Map<String, dynamic> json) {
    return TutorCitation(
      sourceTitle: (json['source_title'] as String?) ?? 'Reference',
      pageNumber: json['page_number'] as int?,
      excerpt: json['excerpt'] as String?,
    );
  }
}

/// Single persisted or streamed message in an AI Tutor conversation.
class TutorMessage {
  const TutorMessage({
    required this.id,
    required this.role,
    required this.content,
    this.citations = const [],
    this.createdAt,
  });

  final String id;
  final String role;
  final String content;
  final List<TutorCitation> citations;
  final DateTime? createdAt;

  bool get isUser => role == 'user';

  factory TutorMessage.fromJson(Map<String, dynamic> json) {
    final rawCitations = json['citations'] as List<dynamic>? ?? const [];
    return TutorMessage(
      id: (json['id'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'assistant',
      content: (json['content'] as String?) ?? '',
      citations: rawCitations
          .whereType<Map<String, dynamic>>()
          .map(TutorCitation.fromJson)
          .toList(),
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

/// Summary metadata for a saved AI Tutor conversation.
class TutorConversation {
  const TutorConversation({
    required this.id,
    required this.title,
    this.subject,
    required this.language,
    required this.difficulty,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String? subject;
  final String language;
  final String difficulty;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory TutorConversation.fromJson(Map<String, dynamic> json) {
    return TutorConversation(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      subject: json['subject'] as String?,
      language: (json['language'] as String?) ?? 'en',
      difficulty: (json['difficulty'] as String?) ?? 'beginner',
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] is String
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }
}

/// Incremental SSE event emitted by `/api/v1/tutor/chat/stream`.
class TutorStreamEvent {
  const TutorStreamEvent({
    required this.type,
    this.text = '',
    this.conversationId,
    this.assistantMessageId,
    this.citations = const [],
    this.errorDetail,
    this.errorStatus,
  });

  final String type;
  final String text;
  final String? conversationId;
  final String? assistantMessageId;
  final List<TutorCitation> citations;
  final String? errorDetail;
  final int? errorStatus;

  factory TutorStreamEvent.fromJson(Map<String, dynamic> json) {
    final rawCitations = json['citations'] as List<dynamic>? ?? const [];
    return TutorStreamEvent(
      type: (json['type'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
      conversationId: json['conversation_id'] as String?,
      assistantMessageId: json['assistant_message_id'] as String?,
      citations: rawCitations
          .whereType<Map<String, dynamic>>()
          .map(TutorCitation.fromJson)
          .toList(),
      errorDetail: json['detail'] as String?,
      errorStatus: json['status'] as int?,
    );
  }
}
