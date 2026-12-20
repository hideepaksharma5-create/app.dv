import 'package:students_own_ai/features/modules/domain/learning_module.dart';
import 'package:students_own_ai/features/settings/domain/app_settings.dart';

/// Centralized UI strings for English and Hindi student-facing copy.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isHindi => language == AppLanguage.hindi;

  String get appTitle => "Student's Own AI";

  String get tagline => isHindi
      ? 'हिंदी, अंग्रेज़ी और पहाड़ी बोलियों के लिए छात्र सहायक'
      : 'AI Student Assistant · Hindi, English & Pahadi Dialects';

  String get welcomeTitle =>
      isHindi ? 'नमस्ते, विद्यार्थी!' : 'Welcome, Student!';

  String get welcomeSubtitle => isHindi
      ? 'आज आप क्या सीखना चाहते हैं?'
      : 'What would you like to learn today?';

  String get studySpaceNotice => isHindi
      ? 'आपका व्यक्तिगत अध्ययन स्थान — हिंदी, अंग्रेज़ी और पहाड़ी बोलियों के लिए तैयार।'
      : 'Your personal study workspace for school, college, and competitive exams.';

  String get askAiHint => isHindi
      ? 'कोई भी विषय या प्रश्न लिखें (जैसे: ऑपरेटिंग सिस्टम क्या है?)'
      : 'Ask any study question (e.g., Explain Operating System)...';

  String get askAiButton => isHindi ? 'खोलें' : 'Open Tutor';

  String get progressSectionTitle =>
      isHindi ? 'आपकी पढ़ाई की प्रगति' : 'Your Study Progress';

  String get chaptersCompletedLabel =>
      isHindi ? 'पूर्ण अध्याय' : 'Chapters done';

  String get quizzesTakenLabel => isHindi ? 'पूर्ण क्विज़' : 'Quizzes taken';

  String get studyTimeLabel => isHindi ? 'अध्ययन समय' : 'Study time';

  String formatMinutes(int minutes) =>
      isHindi ? '$minutes मिनट' : '$minutes min';

  String get progressEmptyNote => isHindi
      ? 'अभी कोई अध्ययन सत्र दर्ज नहीं है। जब आप पढ़ना शुरू करेंगे, तो वास्तविक प्रगति यहाँ दिखेगी।'
      : 'No study sessions recorded yet. Real study progress will appear here as you learn.';

  String get modulesSectionTitle =>
      isHindi ? 'मुख्य शिक्षण मॉड्यूल' : 'Learning Modules';

  String get recentActivityTitle =>
      isHindi ? 'हाल की गतिविधि' : 'Recent Activity';

  String get recentActivityEmptyTitle =>
      isHindi ? 'अभी कोई हालिया गतिविधि नहीं है' : 'No recent activity yet';

  String get recentActivityEmptyBody => isHindi
      ? 'जब आप AI ट्यूटर से प्रश्न पूछेंगे या PDF अपलोड करेंगे, तो आपका अध्ययन इतिहास यहाँ दिखेगा।'
      : 'Your AI chats, uploaded PDFs, and practice quizzes will appear here once you start studying.';

  // Navigation labels
  String get navHome => isHindi ? 'होम' : 'Home';
  String get navTutor => isHindi ? 'AI ट्यूटर' : 'AI Tutor';
  String get navPdf => isHindi ? 'PDF स्टूडियो' : 'PDF Studio';
  String get navProgress => isHindi ? 'प्रगति' : 'Progress';
  String get navProfile => isHindi ? 'प्रोफ़ाइल' : 'Profile';

  // Profile & Settings
  String get settingsTitle =>
      isHindi ? 'प्रोफ़ाइल और सेटिंग्स' : 'Profile & Preferences';

  String get interfaceLanguageTitle =>
      isHindi ? 'ऐप की भाषा' : 'Interface Language';

  String get languageShortEnglish => 'EN';
  String get languageShortHindi => 'हिं';

  String languageOptionLabel(AppLanguage option) {
    switch (option) {
      case AppLanguage.english:
        return isHindi ? 'अंग्रेज़ी (English)' : 'English';
      case AppLanguage.hindi:
        return isHindi ? 'हिन्दी' : 'हिन्दी (Hindi)';
    }
  }

  String get pahadiDialectTitle =>
      isHindi ? 'पहाड़ी बोली प्राथमिकता' : 'Pahadi Dialect Preference';

  String get pahadiDialectNote => isHindi
      ? 'प्रत्येक पहाड़ी बोली को अलग-अलग रूप में सहेजा जाता है ताकि बोलियों की पहचान बनी रहे।'
      : 'Each Pahadi dialect is kept separate so regional vocabulary and grammar stay distinct.';

  String dialectLabel(PahadiDialect dialect) {
    switch (dialect) {
      case PahadiDialect.none:
        return isHindi ? 'चयनित नहीं' : 'Not selected';
      case PahadiDialect.shimlaPahari:
        return isHindi ? 'शिमला पहाड़ी' : 'Shimla-region Pahari';
      case PahadiDialect.mandeali:
        return isHindi ? 'मंडयाली' : 'Mandeali';
      case PahadiDialect.kangri:
        return isHindi ? 'कांगड़ी' : 'Kangri';
      case PahadiDialect.kullui:
        return isHindi ? 'कुल्लुई' : 'Kullui';
      case PahadiDialect.sirmauri:
        return isHindi ? 'सिरमौरी' : 'Sirmauri';
    }
  }

  String get themeModeTitle => isHindi ? 'ऐप थीम' : 'Appearance Theme';
  String get switchToLightThemeTooltip =>
      isHindi ? 'लाइट थीम चुनें' : 'Switch to light theme';
  String get switchToDarkThemeTooltip =>
      isHindi ? 'डार्क थीम चुनें' : 'Switch to dark theme';
  String get themeSystem => isHindi ? 'सिस्टम' : 'System';
  String get themeLight => isHindi ? 'लाइट' : 'Light';
  String get themeDark => isHindi ? 'डार्क' : 'Dark';

  String get workspaceEmptyTitle =>
      isHindi ? 'AI सेवा अभी जुड़ी नहीं है' : 'Ready for Study Connection';

  String get workspaceEmptyBody => isHindi
      ? 'यह मॉड्यूल तभी उत्तर या सारांश दिखाएगा जब बैकएंड AI सेवा जुड़ी हो। बिना जुड़े कोई कृत्रिम उत्तर नहीं दिखाया जाता।'
      : 'This module will display live answers once connected to the backend study service.';

  String get draftQuestionLabel => isHindi
      ? 'डैशबोर्ड से भेजा गया प्रश्न:'
      : 'Question carried from dashboard:';

  String get clearDraftLabel => isHindi ? 'साफ़ करें' : 'Clear';

  String get plannedCapabilitiesTitle =>
      isHindi ? 'मुख्य सुविधाएँ' : 'Module Capabilities';

  String moduleTitle(LearningModule module) =>
      isHindi ? module.titleHi : module.titleEn;

  String moduleSubtitle(LearningModule module) =>
      isHindi ? module.subtitleHi : module.subtitleEn;

  String moduleAvailability(LearningModule module) =>
      isHindi ? module.availabilityHi : module.availabilityEn;

  List<String> moduleCapabilities(LearningModule module) =>
      isHindi ? module.plannedCapabilitiesHi : module.plannedCapabilitiesEn;
}
