import 'package:students_own_ai/features/settings/domain/app_settings.dart';
import 'package:students_own_ai/features/tutor/domain/tutor_models.dart';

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
      ? 'आपका सक्रिय AI स्टडी ट्यूटर — हिंदी और अंग्रेज़ी में चरणबद्ध उत्तर व सहेजी गई बातचीत।'
      : 'Active AI Study Tutor with saved conversations in simple English and Hindi.';

  String get askAiHint => isHindi
      ? 'कोई भी विषय या प्रश्न लिखें (जैसे: ऑपरेटिंग सिस्टम क्या है?)'
      : 'Ask any study question (e.g., Explain Operating System)...';

  String get askAiButton => isHindi ? 'ट्यूटर खोलें' : 'Ask Tutor';

  // Navigation labels
  String get navHome => isHindi ? 'होम' : 'Home';
  String get navTutor => isHindi ? 'AI ट्यूटर' : 'AI Tutor';
  String get navProfile => isHindi ? 'प्रोफ़ाइल' : 'Profile';

  // Auth Gate
  String get signInTitle => isHindi
      ? 'AI स्टडी ट्यूटर के लिए साइन इन करें'
      : 'Sign in to AI Study Tutor';

  String get signInSubtitle => isHindi
      ? 'अपनी बातचीत सहेजने के लिए स्थानीय विद्यार्थी खाते से लॉग इन करें।'
      : 'Sign in with a local development account to save and continue your study conversations.';

  String get emailLabel => isHindi ? 'ईमेल पता' : 'Email address';
  String get emailHint => 'student@example.com';
  String get emailRequiredError => isHindi
      ? 'कृपया मान्य ईमेल पता दर्ज करें।'
      : 'Please enter a valid email address.';

  String get displayNameLabel =>
      isHindi ? 'आपका नाम (वैकल्पिक)' : 'Display name (optional)';
  String get displayNameHint => isHindi ? 'जैसे: आशा' : 'e.g., Asha';

  String get signInButton => isHindi ? 'साइन इन करें' : 'Sign in';
  String get signingInLabel =>
      isHindi ? 'साइन इन हो रहा है...' : 'Signing in...';
  String get signOutButton => isHindi ? 'साइन आउट' : 'Sign out';
  String get signedInAsLabel => isHindi ? 'लॉग इन:' : 'Signed in as';

  // Active Tutor & Conversations
  String get tutorTitle => isHindi ? 'AI स्टडी ट्यूटर' : 'AI Study Tutor';
  String get tutorSubtitle => isHindi
      ? 'सरल हिंदी और अंग्रेज़ी में चरणबद्ध व्याख्या और उदाहरण'
      : 'Step-by-step explanations with examples in simple English or Hindi';

  String get openTutorButton => isHindi ? 'बातचीत शुरू करें' : 'Start studying';
  String get newChatButton => isHindi ? 'नई बातचीत' : 'New chat';
  String get conversationsTitle =>
      isHindi ? 'बातचीत का इतिहास' : 'Conversations';
  String get recentConversationsTitle =>
      isHindi ? 'हाल की बातचीत' : 'Recent Conversations';

  String get noConversationsTitle => isHindi
      ? 'अभी कोई बातचीत सहेजी नहीं गई है'
      : 'No saved conversations yet';
  String get noConversationsBody => isHindi
      ? 'अपना पहला अध्ययन प्रश्न पूछें—आपकी पूरी बातचीत यहाँ सुरक्षित रहेगी।'
      : 'Ask your first study question in AI Study Tutor and your history will appear here.';

  String get signInToViewHistory => isHindi
      ? 'अपनी सहेजी गई बातचीत देखने के लिए साइन इन करें।'
      : 'Sign in to view your saved study conversations.';

  String get subjectLabel => isHindi ? 'विषय (वैकल्पिक)' : 'Subject (optional)';
  String get subjectHint =>
      isHindi ? 'जैसे: कंप्यूटर विज्ञान' : 'e.g., Computer Science';

  String get difficultyLabel =>
      isHindi ? 'समझाने का स्तर' : 'Explanation level';
  String difficultyName(ExplanationDifficulty difficulty) {
    switch (difficulty) {
      case ExplanationDifficulty.beginner:
        return isHindi ? 'सरल (Beginner)' : 'Beginner';
      case ExplanationDifficulty.intermediate:
        return isHindi ? 'मध्यम (Intermediate)' : 'Intermediate';
      case ExplanationDifficulty.advanced:
        return isHindi ? 'उन्नत (Advanced)' : 'Advanced';
    }
  }

  String get tutorEmptyPromptTitle =>
      isHindi ? 'कुछ भी पूछकर शुरुआत करें' : 'Ask anything to get started';
  String get tutorEmptyPromptBody => isHindi
      ? 'सरल हिंदी या अंग्रेज़ी में अवधारणाएँ, उदाहरण और चरणबद्ध समाधान प्राप्त करें।'
      : 'Get clear, beginner-friendly explanations and everyday examples.';

  String get messageInputHint =>
      isHindi ? 'अपना अध्ययन प्रश्न लिखें...' : 'Type your study question...';
  String get sendButtonLabel => isHindi ? 'भेजें' : 'Send';
  String get stopButtonLabel => isHindi ? 'रोकें' : 'Stop';
  String get retryButtonLabel => isHindi ? 'पुनः प्रयास करें' : 'Retry';
  String get deleteConversationTooltip =>
      isHindi ? 'बातचीत हटाएँ' : 'Delete conversation';

  String get streamingStatusLabel =>
      isHindi ? 'ट्यूटर उत्तर लिख रहा है...' : 'Tutor is writing...';
  String get referencesLabel => isHindi ? 'संदर्भ' : 'References';

  String get offlineBannerTitle =>
      isHindi ? 'ऑफ़लाइन या सर्वर अनुपलब्ध' : 'Offline or server unreachable';
  String get offlineBannerBody => isHindi
      ? 'बैकएंड से संपर्क नहीं हो सका। नेटवर्क या सर्वर जाँचकर पुनः प्रयास करें।'
      : 'Could not reach the backend server. Check your connection and retry.';

  // Focused Roadmap (Planned, not active)
  String get roadmapSectionTitle =>
      isHindi ? 'आगामी रोडमैप (योजनाबद्ध)' : 'Upcoming Roadmap (Planned)';
  String get roadmapSectionNote => isHindi
      ? 'ये सुविधाएँ अभी निर्माणाधीन हैं और प्राथमिकता के क्रम में जोड़ी जाएँगी:'
      : 'These modules are planned next in priority order and are not active yet:';

  List<({String title, String summary})> get prioritizedRoadmapItems => isHindi
      ? const [
          (
            title: '1. स्मार्ट नोट्स और PDF स्टूडियो',
            summary:
                'PDF अपलोड, पेज-उद्धरण आधारित प्रश्नोत्तर और संक्षिप्त नोट्स',
          ),
          (
            title: '2. AI प्रश्न जनरेटर',
            summary: 'MCQ, लघु/दीर्घ उत्तर और परीक्षा-उन्मुख अभ्यास सेट',
          ),
          (
            title: '3. प्रगति ट्रैकर और परीक्षा तैयारी',
            summary:
                'अध्ययन लक्ष्य, क्विज़ स्कोर, पिछले प्रश्नपत्र और टाइमटेबल',
          ),
          (
            title: '4. वॉइस टीचर, पहाड़ी अनुवादक और फ़ोटो सॉल्वर',
            summary:
                'बोलकर पूछना, सत्यापित पहाड़ी बोलियाँ और OCR प्रश्न समाधान',
          ),
        ]
      : const [
          (
            title: '1. Notes & PDF Learning Studio',
            summary: 'Textbook PDF uploads, page-cited Q&A, and revision notes',
          ),
          (
            title: '2. AI Question Generator',
            summary: 'MCQs, short/long answers, and verified explanations',
          ),
          (
            title: '3. Progress Tracker & Exam Prep',
            summary: 'Study goals, quiz analytics, past papers, and timetables',
          ),
          (
            title: '4. Voice Teacher, Pahadi Translator & Photo Solver',
            summary: 'Speech input/output, separate Pahadi dialects, and OCR solving',
          ),
        ];

  // Profile & Settings
  String get settingsTitle =>
      isHindi ? 'प्रोफ़ाइल और सेटिंग्स' : 'Profile & Preferences';

  String get accountSectionTitle => isHindi ? 'खाता' : 'Student Account';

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

  String get clearDraftLabel => isHindi ? 'साफ़ करें' : 'Clear';
}
