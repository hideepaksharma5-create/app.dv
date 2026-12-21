import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/auth/presentation/auth_provider.dart';
import 'package:students_own_ai/features/home/presentation/widgets/ask_ai_bar.dart';
import 'package:students_own_ai/features/home/presentation/widgets/brand_header.dart';
import 'package:students_own_ai/features/navigation/domain/dashboard_tab.dart';
import 'package:students_own_ai/features/navigation/presentation/navigation_provider.dart';
import 'package:students_own_ai/features/settings/domain/app_settings.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';
import 'package:students_own_ai/features/tutor/presentation/tutor_draft_provider.dart';
import 'package:students_own_ai/features/tutor/presentation/tutor_provider.dart';
import 'package:students_own_ai/shared/widgets/empty_state_card.dart';

/// Focused Student's Own AI dashboard centered on the active AI Study Tutor.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final authState = ref.watch(authProvider);
    final tutorState = ref.watch(tutorProvider);
    final strings = AppStrings(settings.language);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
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
                    .selectTab(DashboardTab.tutor);
              },
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.school_rounded,
                            color: colorScheme.onPrimaryContainer,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.tutorTitle,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.tutorSubtitle,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      button: true,
                      label: strings.openTutorButton,
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: () {
                            ref
                                .read(navigationProvider.notifier)
                                .selectTab(DashboardTab.tutor);
                          },
                          icon: const Icon(Icons.chat_bubble_outline_rounded),
                          label: Text(strings.openTutorButton),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              strings.recentConversationsTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (!authState.isAuthenticated)
              EmptyStateCard(
                icon: Icons.lock_outline_rounded,
                title: strings.signInTitle,
                message: strings.signInToViewHistory,
              )
            else if (tutorState.conversations.isEmpty)
              EmptyStateCard(
                icon: Icons.history_rounded,
                title: strings.noConversationsTitle,
                message: strings.noConversationsBody,
              )
            else
              Card(
                child: Column(
                  children: tutorState.conversations.take(5).map((conv) {
                    return ListTile(
                      minTileHeight: 52,
                      leading: Icon(
                        Icons.chat_outlined,
                        color: colorScheme.primary,
                      ),
                      title: Text(
                        conv.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: conv.subject != null && conv.subject!.isNotEmpty
                          ? Text(conv.subject!)
                          : null,
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        ref
                            .read(tutorProvider.notifier)
                            .selectConversation(conv.id);
                        ref
                            .read(navigationProvider.notifier)
                            .selectTab(DashboardTab.tutor);
                      },
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 22),
            Text(
              strings.roadmapSectionTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              strings.roadmapSectionNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: strings.prioritizedRoadmapItems
                    .map(
                      (item) => ListTile(
                        minTileHeight: 52,
                        leading: Icon(
                          Icons.schedule_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        title: Text(
                          item.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(item.summary),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
