import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/models/learning_module.dart';

/// Primary top-level destinations shown in the bottom bar / navigation rail.
enum DashboardTab { home, tutor, pdfStudio, progress, profile }

/// Tracks the active navigation tab and optional module selected from the dashboard.
class NavigationState {
  const NavigationState({this.tab = DashboardTab.home, this.selectedModule});

  final DashboardTab tab;
  final LearningModuleId? selectedModule;

  NavigationState copyWith({
    DashboardTab? tab,
    LearningModuleId? selectedModule,
    bool clearSelectedModule = false,
  }) {
    return NavigationState(
      tab: tab ?? this.tab,
      selectedModule: clearSelectedModule
          ? null
          : (selectedModule ?? this.selectedModule),
    );
  }
}

class NavigationNotifier extends Notifier<NavigationState> {
  @override
  NavigationState build() => const NavigationState();

  void selectTab(DashboardTab tab) {
    state = state.copyWith(tab: tab, clearSelectedModule: true);
  }

  void openModule(LearningModuleId moduleId) {
    switch (moduleId) {
      case LearningModuleId.tutor:
        state = const NavigationState(
          tab: DashboardTab.tutor,
          selectedModule: LearningModuleId.tutor,
        );
      case LearningModuleId.pdfStudio:
        state = const NavigationState(
          tab: DashboardTab.pdfStudio,
          selectedModule: LearningModuleId.pdfStudio,
        );
      case LearningModuleId.progressTracker:
        state = const NavigationState(
          tab: DashboardTab.progress,
          selectedModule: LearningModuleId.progressTracker,
        );
      case LearningModuleId.personalizedLearning:
        state = const NavigationState(
          tab: DashboardTab.profile,
          selectedModule: LearningModuleId.personalizedLearning,
        );
      case LearningModuleId.questionGenerator:
      case LearningModuleId.smartNotes:
      case LearningModuleId.voiceTeacher:
      case LearningModuleId.examPrep:
      case LearningModuleId.translator:
      case LearningModuleId.photoSolver:
        state = NavigationState(
          tab: DashboardTab.home,
          selectedModule: moduleId,
        );
    }
  }

  void clearModuleSelection() {
    state = state.copyWith(clearSelectedModule: true);
  }
}

final navigationProvider =
    NotifierProvider<NavigationNotifier, NavigationState>(
      NavigationNotifier.new,
    );
