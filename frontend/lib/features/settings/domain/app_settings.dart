/// Supported primary interface languages with exact backend wire codes.
enum AppLanguage {
  english('en'),
  hindi('hi');

  const AppLanguage(this.code);
  final String code;
}

/// Supported Pahadi dialects kept strictly distinct with exact backend wire codes.
enum PahadiDialect {
  none(''),
  shimlaPahari('shimla_pahari'),
  mandeali('mandeali'),
  kangri('kangri'),
  kullui('kullui'),
  sirmauri('sirmauri');

  const PahadiDialect(this.code);
  final String code;

  /// Wire code sent to the backend when a specific dialect is selected.
  String? get apiCode => this == PahadiDialect.none ? null : code;
}

/// Pure-domain theme preference mapped to Material ThemeMode in the UI layer.
enum AppThemePreference { system, light, dark }

/// Persistent student UI preferences (separated from ephemeral input state).
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.english,
    this.pahadiDialect = PahadiDialect.none,
    this.themePreference = AppThemePreference.system,
  });

  final AppLanguage language;
  final PahadiDialect pahadiDialect;
  final AppThemePreference themePreference;

  AppSettings copyWith({
    AppLanguage? language,
    PahadiDialect? pahadiDialect,
    AppThemePreference? themePreference,
  }) {
    return AppSettings(
      language: language ?? this.language,
      pahadiDialect: pahadiDialect ?? this.pahadiDialect,
      themePreference: themePreference ?? this.themePreference,
    );
  }
}
