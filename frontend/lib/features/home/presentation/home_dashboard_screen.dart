import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/home/presentation/widgets/ask_ai_bar.dart';
import 'package:students_own_ai/features/home/presentation/widgets/brand_header.dart';
import 'package:students_own_ai/features/home/presentation/widgets/progress_summary_card.dart';
import 'package:students_own_ai/features/modules/data/module_catalog.dart';
import 'package:students_own_ai/features/modules/domain/learning_module.dart';
import 'package:students_own_ai/features/modules/presentation/widgets/module_card.dart';
import 'package:students_own_ai/features/navigation/domain/dashboard_tab.dart';
import 'package:students_own_ai/features/navigation/presentation/navigation_provider.dart';
import 'package:students_own_ai/features/settings/domain/app_settings.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';
import 'package:students_own_ai/features/tutor/presentation/tutor_draft_provider.dart';
import 'package:students_own_ai/shared/widgets/empty_state_card.dart';

/// Main responsive Student's Own AI dashboard homepage.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final strings = AppStrings(settings.language);
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            BrandHeader(
              strings: strings,
              settings: settings,
              onLanguageChanged: (lang) {
                ref.read(appSettingsProvider.notifier).setLanguage(lang);
              },
              onThemeToggle: () {
                final isDark = theme.brightness == Brightness.dark;
                final nextPreference = isDark
                    ? AppThemePreference.light
                    : AppThemePreference.dark;
                ref
                    .read(appSettingsProvider.notifier)
                    .setThemePreference(nextPreference);
              },
            ),
            const SizedBox(height: 16),
            AskAiBar(
              strings: strings,
              onSubmit: (question) {
                ref.read(tutorDraftProvider.notifier).setDraft(question);
                ref
                    .read(navigationProvider.notifier)
                    .openModule(LearningModuleId.tutor);
              },
            ),
            const SizedBox(height: 18),
            ProgressSummaryCard(
              strings: strings,
              onTap: () {
                ref
                    .read(navigationProvider.notifier)
                    .selectTab(DashboardTab.progress);
              },
            ),
            const SizedBox(height: 22),
            Text(
              strings.modulesSectionTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ModuleCatalog.modules.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 300,
                mainAxisExtent: 184,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final module = ModuleCatalog.modules[index];
                return ModuleCard(
                  module: module,
                  strings: strings,
                  onTap: () {
                    ref.read(navigationProvider.notifier).openModule(module.id);
                  },
                );
              },
            ),
            const SizedBox(height: 22),
            Text(
              strings.recentActivityTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            EmptyStateCard(
              icon: Icons.history_rounded,
              title: strings.recentActivityEmptyTitle,
              message: strings.recentActivityEmptyBody,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
