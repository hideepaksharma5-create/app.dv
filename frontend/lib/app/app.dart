import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/core/theme/app_theme.dart';
import 'package:students_own_ai/providers/app_settings_provider.dart';
import 'package:students_own_ai/screens/home/dashboard_shell.dart';

/// Root Material 3 application widget for Student's Own AI.
class StudentsOwnAiApp extends ConsumerWidget {
  const StudentsOwnAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp(
      title: "Student's Own AI",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      home: const DashboardShell(),
    );
  }
}
