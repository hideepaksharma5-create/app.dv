import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/models/app_settings.dart';

/// Manages interface language, Pahadi dialect preference, theme mode, and draft tutor input.
class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void setLanguage(AppLanguage language) {
    state = state.copyWith(language: language);
  }

  void setPahadiDialect(PahadiDialect dialect) {
    state = state.copyWith(pahadiDialect: dialect);
  }

  void setThemeMode(ThemeMode themeMode) {
    state = state.copyWith(themeMode: themeMode);
  }

  void setDraftTutorQuestion(String question) {
    state = state.copyWith(draftTutorQuestion: question.trim());
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
