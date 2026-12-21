import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/features/navigation/domain/dashboard_tab.dart';

/// Tracks active navigation tab.
class NavigationState {
  const NavigationState({this.tab = DashboardTab.home});

  final DashboardTab tab;

  NavigationState copyWith({DashboardTab? tab}) {
    return NavigationState(tab: tab ?? this.tab);
  }
}

class NavigationNotifier extends Notifier<NavigationState> {
  @override
  NavigationState build() => const NavigationState();

  void selectTab(DashboardTab tab) {
    state = NavigationState(tab: tab);
  }
}

final navigationProvider =
    NotifierProvider<NavigationNotifier, NavigationState>(
      NavigationNotifier.new,
    );
