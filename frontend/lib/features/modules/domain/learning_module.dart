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

/// Pure domain metadata for a learning module (visuals live in presentation/).
class LearningModule {
  const LearningModule({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.subtitleEn,
    required this.subtitleHi,
    required this.availabilityEn,
    required this.availabilityHi,
    required this.plannedCapabilitiesEn,
    required this.plannedCapabilitiesHi,
  });

  final LearningModuleId id;
  final String titleEn;
  final String titleHi;
  final String subtitleEn;
  final String subtitleHi;
  final String availabilityEn;
  final String availabilityHi;
  final List<String> plannedCapabilitiesEn;
  final List<String> plannedCapabilitiesHi;
}
