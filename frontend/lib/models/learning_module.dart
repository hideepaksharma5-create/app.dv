import 'package:material_ui/material_ui.dart';

/// Identifies each of the 10 core learning modules in Student's Own AI.
enum LearningModuleId {
  tutor,
  pdfStudio,
  questionGenerator,
  smartNotes,
  voiceTeacher,
  examPrep,
  translator,
  photoSolver,
  progressTracker,
  personalizedLearning,
}

/// Metadata for rendering a learning module card and its placeholder workspace.
class LearningModule {
  const LearningModule({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.subtitleEn,
    required this.subtitleHi,
    required this.icon,
    required this.accentColor,
    required this.phaseBadge,
    required this.plannedCapabilitiesEn,
    required this.plannedCapabilitiesHi,
  });

  final LearningModuleId id;
  final String titleEn;
  final String titleHi;
  final String subtitleEn;
  final String subtitleHi;
  final IconData icon;
  final Color accentColor;
  final String phaseBadge;
  final List<String> plannedCapabilitiesEn;
  final List<String> plannedCapabilitiesHi;
}
