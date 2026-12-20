import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/modules/data/module_catalog.dart';
import 'package:students_own_ai/features/modules/domain/learning_module.dart';
import 'package:students_own_ai/features/modules/presentation/module_visuals.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';
import 'package:students_own_ai/features/tutor/presentation/tutor_draft_provider.dart';
import 'package:students_own_ai/shared/widgets/empty_state_card.dart';

/// Workspace view for a selected learning module.
class ModuleWorkspaceScreen extends ConsumerWidget {
  const ModuleWorkspaceScreen({super.key, required this.moduleId, this.onBack});

  final LearningModuleId moduleId;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final draftQuestion = ref.watch(tutorDraftProvider);
    final strings = AppStrings(settings.language);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final module = ModuleCatalog.modules.firstWhere(
      (item) => item.id == moduleId,
    );

    final capabilities = strings.moduleCapabilities(module);
    final icon = ModuleVisuals.iconFor(module.id);
    final accentColor = ModuleVisuals.accentColorFor(module.id);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (onBack != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextButton.icon(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(strings.navHome),
                  ),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, color: accentColor, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.moduleTitle(module),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            strings.moduleSubtitle(module),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Chip(
                            label: Text(strings.moduleAvailability(module)),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (moduleId == LearningModuleId.tutor &&
                draftQuestion.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: colorScheme.secondaryContainer.withValues(alpha: 0.45),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              strings.draftQuestionLabel,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              ref.read(tutorDraftProvider.notifier).clear();
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: Text(strings.clearDraftLabel),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(draftQuestion, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            EmptyStateCard(
              icon: Icons.hub_outlined,
              title: strings.workspaceEmptyTitle,
              message: strings.workspaceEmptyBody,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.plannedCapabilitiesTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...capabilities.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 20,
                              color: accentColor,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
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
