import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/features/settings/domain/app_settings.dart';

/// Manages persistent user preferences (language, Pahadi dialect, and theme).
class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void setLanguage(AppLanguage language) {
    state = state.copyWith(language: language);
  }

  void setPahadiDialect(PahadiDialect dialect) {
    state = state.copyWith(pahadiDialect: dialect);
  }

  void setThemePreference(AppThemePreference preference) {
    state = state.copyWith(themePreference: preference);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
