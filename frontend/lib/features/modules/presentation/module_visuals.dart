import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/core/theme/app_colors.dart';
import 'package:students_own_ai/features/modules/domain/learning_module.dart';

/// Maps pure domain module IDs to presentation icons and accent colors.
class ModuleVisuals {
  ModuleVisuals._();

  static IconData iconFor(LearningModuleId id) {
    switch (id) {
      case LearningModuleId.tutor:
        return Icons.school_rounded;
      case LearningModuleId.pdfStudio:
        return Icons.picture_as_pdf_rounded;
      case LearningModuleId.questionGenerator:
        return Icons.quiz_rounded;
      case LearningModuleId.smartNotes:
        return Icons.edit_note_rounded;
      case LearningModuleId.voiceTeacher:
        return Icons.record_voice_over_rounded;
      case LearningModuleId.examPrep:
        return Icons.assignment_turned_in_rounded;
      case LearningModuleId.translator:
        return Icons.translate_rounded;
      case LearningModuleId.photoSolver:
        return Icons.photo_camera_rounded;
      case LearningModuleId.progressTracker:
        return Icons.insights_rounded;
      case LearningModuleId.personalizedLearning:
        return Icons.tune_rounded;
    }
  }

  static Color accentColorFor(LearningModuleId id) {
    switch (id) {
      case LearningModuleId.tutor:
        return AppColors.tutorAccent;
      case LearningModuleId.pdfStudio:
        return AppColors.pdfStudioAccent;
      case LearningModuleId.questionGenerator:
        return AppColors.questionGeneratorAccent;
      case LearningModuleId.smartNotes:
        return AppColors.smartNotesAccent;
      case LearningModuleId.voiceTeacher:
        return AppColors.voiceTeacherAccent;
      case LearningModuleId.examPrep:
        return AppColors.examPrepAccent;
      case LearningModuleId.translator:
        return AppColors.translatorAccent;
      case LearningModuleId.photoSolver:
        return AppColors.photoSolverAccent;
      case LearningModuleId.progressTracker:
        return AppColors.progressTrackerAccent;
      case LearningModuleId.personalizedLearning:
        return AppColors.personalizedLearningAccent;
    }
  }
}
