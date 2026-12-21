import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/core/network/api_client.dart';
import 'package:students_own_ai/core/network/api_client_provider.dart';
import 'package:students_own_ai/features/auth/presentation/auth_provider.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';
import 'package:students_own_ai/features/tutor/data/tutor_repository.dart';
import 'package:students_own_ai/features/tutor/domain/tutor_models.dart';

/// Immutable UI state for the authenticated AI Study Tutor workspace.
class TutorState {
  const TutorState({
    this.conversations = const [],
    this.activeConversationId,
    this.messages = const [],
    this.streamingReply = '',
    this.isStreaming = false,
    this.isLoading = false,
    this.isOffline = false,
    this.errorMessage,
    this.lastFailedPrompt,
    this.difficulty = ExplanationDifficulty.beginner,
    this.subject = '',
  });

  final List<TutorConversation> conversations;
  final String? activeConversationId;
  final List<TutorMessage> messages;
  final String streamingReply;
  final bool isStreaming;
  final bool isLoading;
  final bool isOffline;
  final String? errorMessage;
  final String? lastFailedPrompt;
  final ExplanationDifficulty difficulty;
  final String subject;

  TutorState copyWith({
    List<TutorConversation>? conversations,
    String? activeConversationId,
    bool clearActiveConversation = false,
    List<TutorMessage>? messages,
    String? streamingReply,
    bool? isStreaming,
    bool? isLoading,
    bool? isOffline,
    String? errorMessage,
    bool clearError = false,
    String? lastFailedPrompt,
    bool clearFailedPrompt = false,
    ExplanationDifficulty? difficulty,
    String? subject,
  }) {
    return TutorState(
      conversations: conversations ?? this.conversations,
      activeConversationId: clearActiveConversation
          ? null
          : (activeConversationId ?? this.activeConversationId),
      messages: messages ?? this.messages,
      streamingReply: streamingReply ?? this.streamingReply,
      isStreaming: isStreaming ?? this.isStreaming,
      isLoading: isLoading ?? this.isLoading,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastFailedPrompt: clearFailedPrompt
          ? null
          : (lastFailedPrompt ?? this.lastFailedPrompt),
      difficulty: difficulty ?? this.difficulty,
      subject: subject ?? this.subject,
    );
  }
}

class TutorNotifier extends Notifier<TutorState> {
  StreamSubscription<TutorStreamEvent>? _streamSubscription;

  @override
  TutorState build() {
    ref.onDispose(() {
      _streamSubscription?.cancel();
    });
    return const TutorState();
  }

  TutorRepository get _repository =>
      TutorRepository(ref.read(apiClientProvider));

  String? get _accessToken => ref.read(authProvider).session?.accessToken;

  void setDifficulty(ExplanationDifficulty difficulty) {
    state = state.copyWith(difficulty: difficulty);
  }

  void setSubject(String subject) {
    state = state.copyWith(subject: subject);
  }

  void startNewConversation() {
    _streamSubscription?.cancel();
    state = state.copyWith(
      clearActiveConversation: true,
      messages: const [],
      streamingReply: '',
      isStreaming: false,
      clearError: true,
      clearFailedPrompt: true,
      isOffline: false,
    );
  }

  Future<void> loadConversations() async {
    final token = _accessToken;
    if (token == null || token.isEmpty) return;

    state = state.copyWith(isLoading: true, clearError: true, isOffline: false);
    try {
      final list = await _repository.listConversations(token);
      state = state.copyWith(conversations: list, isLoading: false);
    } on ApiException catch (exc) {
      state = state.copyWith(
        isLoading: false,
        isOffline: exc.isNetworkError,
        errorMessage: exc.message,
      );
    }
  }

  Future<void> selectConversation(String conversationId) async {
    final token = _accessToken;
    if (token == null || token.isEmpty) return;

    await _streamSubscription?.cancel();
    state = state.copyWith(
      activeConversationId: conversationId,
      isLoading: true,
      isStreaming: false,
      streamingReply: '',
      clearError: true,
      isOffline: false,
    );

    try {
      final messages = await _repository.getConversationMessages(
        accessToken: token,
        conversationId: conversationId,
      );
      state = state.copyWith(messages: messages, isLoading: false);
    } on ApiException catch (exc) {
      state = state.copyWith(
        isLoading: false,
        isOffline: exc.isNetworkError,
        errorMessage: exc.message,
      );
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    final token = _accessToken;
    if (token == null || token.isEmpty) return;

    try {
      await _repository.deleteConversation(
        accessToken: token,
        conversationId: conversationId,
      );
      final updated = state.conversations
          .where((c) => c.id != conversationId)
          .toList();
      final deletedActive = state.activeConversationId == conversationId;
      state = state.copyWith(
        conversations: updated,
        clearActiveConversation: deletedActive,
        messages: deletedActive ? const [] : state.messages,
      );
    } on ApiException catch (exc) {
      state = state.copyWith(
        isOffline: exc.isNetworkError,
        errorMessage: exc.message,
      );
    }
  }

  Future<void> sendQuestion(String rawPrompt) async {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty || state.isStreaming) return;

    final token = _accessToken;
    if (token == null || token.isEmpty) return;

    await _streamSubscription?.cancel();

    final optimisticUserMsg = TutorMessage(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      role: 'user',
      content: prompt,
      createdAt: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, optimisticUserMsg],
      streamingReply: '',
      isStreaming: true,
      clearError: true,
      lastFailedPrompt: prompt,
      isOffline: false,
    );

    final settings = ref.read(appSettingsProvider);
    final stream = _repository.streamChat(
      accessToken: token,
      message: prompt,
      languageCode: settings.language.code,
      difficultyCode: state.difficulty.code,
      conversationId: state.activeConversationId,
      subject: state.subject,
    );

    final buffer = StringBuffer();
    String? resolvedConversationId = state.activeConversationId;
    var finishedCleanly = false;

    _streamSubscription = stream.listen(
      (event) {
        if (event.type == 'meta' && event.conversationId != null) {
          resolvedConversationId = event.conversationId;
          state = state.copyWith(activeConversationId: resolvedConversationId);
        } else if (event.type == 'delta' && event.text.isNotEmpty) {
          buffer.write(event.text);
          state = state.copyWith(streamingReply: buffer.toString());
        } else if (event.type == 'error') {
          state = state.copyWith(
            isStreaming: false,
            streamingReply: '',
            errorMessage: event.errorDetail ?? 'AI service error.',
          );
        } else if (event.type == 'done') {
          finishedCleanly = true;
          final replyText = buffer.toString().trim();
          final assistantMsg = TutorMessage(
            id:
                event.assistantMessageId ??
                'assistant-${DateTime.now().microsecondsSinceEpoch}',
            role: 'assistant',
            content: replyText,
            citations: event.citations,
            createdAt: DateTime.now(),
          );
          state = state.copyWith(
            activeConversationId:
                event.conversationId ?? resolvedConversationId,
            messages: [...state.messages, assistantMsg],
            streamingReply: '',
            isStreaming: false,
            clearFailedPrompt: true,
          );
          loadConversations();
        }
      },
      onError: (Object err) {
        final isOffline = err is ApiException && err.isNetworkError;
        final msg = err is ApiException
            ? err.message
            : 'Failed to receive AI Tutor response.';
        state = state.copyWith(
          isStreaming: false,
          streamingReply: '',
          isOffline: isOffline,
          errorMessage: msg,
        );
      },
      onDone: () {
        if (state.isStreaming && !finishedCleanly) {
          state = state.copyWith(isStreaming: false, streamingReply: '');
        }
      },
      cancelOnError: true,
    );
  }

  Future<void> cancelStream() async {
    await _streamSubscription?.cancel();
    _streamSubscription = null;
    state = state.copyWith(isStreaming: false, streamingReply: '');
  }

  Future<void> retryLastAction() async {
    final prompt = state.lastFailedPrompt;
    if (prompt != null && prompt.isNotEmpty) {
      await sendQuestion(prompt);
    } else if (state.activeConversationId != null) {
      await selectConversation(state.activeConversationId!);
    } else {
      await loadConversations();
    }
  }
}

final tutorProvider = NotifierProvider<TutorNotifier, TutorState>(
  TutorNotifier.new,
);
