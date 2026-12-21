import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/localization/app_strings.dart';
import 'package:students_own_ai/features/home/presentation/home_dashboard_screen.dart';
import 'package:students_own_ai/features/navigation/domain/dashboard_tab.dart';
import 'package:students_own_ai/features/navigation/presentation/navigation_provider.dart';
import 'package:students_own_ai/features/settings/presentation/app_settings_provider.dart';
import 'package:students_own_ai/features/settings/presentation/profile_settings_screen.dart';
import 'package:students_own_ai/features/tutor/presentation/tutor_screen.dart';

/// Adaptive navigation shell with Android system back-button handling via PopScope.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const double _wideLayoutBreakpoint = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final navState = ref.watch(navigationProvider);
    final strings = AppStrings(settings.language);

    final canPop = navState.tab == DashboardTab.home;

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
        tab: DashboardTab.profile,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: strings.navProfile,
      ),
    ];

    final currentIndex = navState.tab.index;
    final body = _buildTabContent(navState);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        ref.read(navigationProvider.notifier).selectTab(DashboardTab.home);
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

  Widget _buildTabContent(NavigationState navState) {
    switch (navState.tab) {
      case DashboardTab.home:
        return const HomeDashboardScreen();
      case DashboardTab.tutor:
        return const TutorScreen();
      case DashboardTab.profile:
        return const ProfileSettingsScreen();
    }
  }
}
