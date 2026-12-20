import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/home/presentation/home_dashboard_screen.dart';
import 'package:students_own_ai/features/modules/domain/learning_module.dart';
import 'package:students_own_ai/features/modules/presentation/module_workspace_screen.dart';
import 'package:students_own_ai/features/navigation/domain/dashboard_tab.dart';
import 'package:students_own_ai/features/navigation/presentation/navigation_provider.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';
import 'package:students_own_ai/features/settings/presentation/profile_settings_screen.dart';

/// Adaptive navigation shell with Android system back-button handling via PopScope.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const double _wideLayoutBreakpoint = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final navState = ref.watch(navigationProvider);
    final strings = AppStrings(settings.language);

    final canPop =
        navState.tab == DashboardTab.home && navState.selectedModule == null;

    final destinations = [
      (
        tab: DashboardTab.home,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        label: strings.navHome,
      ),
      (
        tab: DashboardTab.tutor,
        icon: Icons.school_outlined,
        selectedIcon: Icons.school_rounded,
        label: strings.navTutor,
      ),
      (
        tab: DashboardTab.pdfStudio,
        icon: Icons.picture_as_pdf_outlined,
        selectedIcon: Icons.picture_as_pdf_rounded,
        label: strings.navPdf,
      ),
      (
        tab: DashboardTab.progress,
        icon: Icons.insights_outlined,
        selectedIcon: Icons.insights_rounded,
        label: strings.navProgress,
      ),
      (
        tab: DashboardTab.profile,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: strings.navProfile,
      ),
    ];

    final currentIndex = navState.tab.index;
    final body = _buildTabContent(ref, navState);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final notifier = ref.read(navigationProvider.notifier);
        if (navState.selectedModule != null) {
          notifier.clearModuleSelection();
        }
        if (navState.tab != DashboardTab.home) {
          notifier.selectTab(DashboardTab.home);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wideLayoutBreakpoint;

          if (isWide) {
            return Scaffold(
              body: SafeArea(
                child: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: currentIndex,
                      labelType: NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Icon(
                          Icons.auto_stories_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                      ),
                      onDestinationSelected: (index) {
                        ref
                            .read(navigationProvider.notifier)
                            .selectTab(DashboardTab.values[index]);
                      },
                      destinations: destinations
                          .map(
                            (item) => NavigationRailDestination(
                              icon: Icon(item.icon),
                              selectedIcon: Icon(item.selectedIcon),
                              label: Text(item.label),
                            ),
                          )
                          .toList(),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            body: SafeArea(child: body),
            bottomNavigationBar: NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: (index) {
                ref
                    .read(navigationProvider.notifier)
                    .selectTab(DashboardTab.values[index]);
              },
              destinations: destinations
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabContent(WidgetRef ref, NavigationState navState) {
    switch (navState.tab) {
      case DashboardTab.home:
        if (navState.selectedModule != null) {
          return ModuleWorkspaceScreen(
            moduleId: navState.selectedModule!,
            onBack: () {
              ref.read(navigationProvider.notifier).clearModuleSelection();
            },
          );
        }
        return const HomeDashboardScreen();
      case DashboardTab.tutor:
        return const ModuleWorkspaceScreen(moduleId: LearningModuleId.tutor);
      case DashboardTab.pdfStudio:
        return const ModuleWorkspaceScreen(
          moduleId: LearningModuleId.pdfStudio,
        );
      case DashboardTab.progress:
        return const ModuleWorkspaceScreen(
          moduleId: LearningModuleId.progressTracker,
        );
      case DashboardTab.profile:
        return const ProfileSettingsScreen();
    }
  }
}
