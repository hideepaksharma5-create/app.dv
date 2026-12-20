import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/settings/domain/app_settings.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';

/// Student profile, language, Pahadi dialect preference, and theme screen.
class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final strings = AppStrings(settings.language);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              strings.settingsTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.interfaceLanguageTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<AppLanguage>(
                      segments: AppLanguage.values
                          .map(
                            (lang) => ButtonSegment<AppLanguage>(
                              value: lang,
                              label: Text(strings.languageOptionLabel(lang)),
                            ),
                          )
                          .toList(),
                      selected: {settings.language},
                      onSelectionChanged: (selected) {
                        if (selected.isNotEmpty) {
                          ref
                              .read(appSettingsProvider.notifier)
                              .setLanguage(selected.first);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.themeModeTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<AppThemePreference>(
                      segments: [
                        ButtonSegment<AppThemePreference>(
                          value: AppThemePreference.system,
                          label: Text(strings.themeSystem),
                          icon: const Icon(Icons.brightness_auto_rounded),
                        ),
                        ButtonSegment<AppThemePreference>(
                          value: AppThemePreference.light,
                          label: Text(strings.themeLight),
                          icon: const Icon(Icons.light_mode_rounded),
                        ),
                        ButtonSegment<AppThemePreference>(
                          value: AppThemePreference.dark,
                          label: Text(strings.themeDark),
                          icon: const Icon(Icons.dark_mode_rounded),
                        ),
                      ],
                      selected: {settings.themePreference},
                      onSelectionChanged: (selected) {
                        if (selected.isNotEmpty) {
                          ref
                              .read(appSettingsProvider.notifier)
                              .setThemePreference(selected.first);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.pahadiDialectTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.pahadiDialectNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownMenu<PahadiDialect>(
                      key: ValueKey(settings.language),
                      expandedInsets: EdgeInsets.zero,
                      initialSelection: settings.pahadiDialect,
                      dropdownMenuEntries: PahadiDialect.values
                          .map(
                            (dialect) => DropdownMenuEntry<PahadiDialect>(
                              value: dialect,
                              label: strings.dialectLabel(dialect),
                            ),
                          )
                          .toList(),
                      onSelected: (dialect) {
                        if (dialect != null) {
                          ref
                              .read(appSettingsProvider.notifier)
                              .setPahadiDialect(dialect);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
