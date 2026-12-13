import 'package:material_ui/material_ui.dart';

/// Supported primary interface languages.
enum AppLanguage {
  english('English', 'EN'),
  hindi('हिन्दी (Hindi)', 'HI');

  const AppLanguage(this.label, this.shortCode);
  final String label;
  final String shortCode;
}

/// Individual Himachali/Pahadi dialects kept distinct by design.
enum PahadiDialect {
  none('Not selected', 'Optional dialect preference for upcoming Phase 7'),
  shimlaPahari('Shimla-region Pahari', 'Separate dialect profile (Phase 7)'),
  mandeali('Mandeali', 'Separate dialect profile (Phase 7)'),
  kangri('Kangri', 'Separate dialect profile (Phase 7)'),
  kullui('Kullui', 'Separate dialect profile (Phase 7)'),
  sirmauri('Sirmauri', 'Separate dialect profile (Phase 7)');

  const PahadiDialect(this.label, this.note);
  final String label;
  final String note;
}

/// Immutable user interface preferences for language, dialect, and theme.
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.english,
    this.pahadiDialect = PahadiDialect.none,
    this.themeMode = ThemeMode.system,
    this.draftTutorQuestion = '',
  });

  final AppLanguage language;
  final PahadiDialect pahadiDialect;
  final ThemeMode themeMode;
  final String draftTutorQuestion;

  AppSettings copyWith({
    AppLanguage? language,
    PahadiDialect? pahadiDialect,
    ThemeMode? themeMode,
    String? draftTutorQuestion,
  }) {
    return AppSettings(
      language: language ?? this.language,
      pahadiDialect: pahadiDialect ?? this.pahadiDialect,
      themeMode: themeMode ?? this.themeMode,
      draftTutorQuestion: draftTutorQuestion ?? this.draftTutorQuestion,
    );
  }
}
