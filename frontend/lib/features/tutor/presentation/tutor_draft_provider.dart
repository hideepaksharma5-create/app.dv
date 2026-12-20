import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds ephemeral draft input carried from the dashboard search bar to the AI Tutor.
class TutorDraftNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setDraft(String question) {
    state = question.trim();
  }

  void clear() {
    state = '';
  }
}

final tutorDraftProvider = NotifierProvider<TutorDraftNotifier, String>(
  TutorDraftNotifier.new,
);
