import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/app/app_shell.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/core/theme/app_theme.dart';
import 'package:students_own_ai/features/settings/domain/app_settings.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';

/// Root Material 3 application widget for Student's Own AI.
class StudentsOwnAiApp extends ConsumerWidget {
  const StudentsOwnAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final strings = AppStrings(settings.language);

    return MaterialApp(
      title: strings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _mapThemeMode(settings.themePreference),
      home: const AppShell(),
    );
  }

  ThemeMode _mapThemeMode(AppThemePreference preference) {
    switch (preference) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }
}
