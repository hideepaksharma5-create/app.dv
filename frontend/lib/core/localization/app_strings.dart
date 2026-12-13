import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/models/app_settings.dart';
import 'package:students_own_ai/models/learning_module.dart';

/// Centralized UI strings for English and Hindi interface support.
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

  String get phaseNotice => isHindi
      ? 'फ़ेज़ 2 डैशबोर्ड तैयार है — AI और PDF बैकएंड फ़ेज़ 3–5 में जुड़ेंगे।'
      : 'Phase 2 Dashboard · AI & PDF backend features connect in Phases 3–5.';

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

  String get progressEmptyNote => isHindi
      ? 'अभी कोई अध्ययन रिकॉर्ड नहीं है। फ़ेज़ 10 में वास्तविक प्रगति यहाँ दिखाई देगी।'
      : 'No study sessions recorded yet. Real progress tracking connects in Phase 10.';

  String get modulesSectionTitle =>
      isHindi ? 'मुख्य शिक्षण मॉड्यूल' : 'Learning Modules';

  String get recentActivityTitle =>
      isHindi ? 'हाल की गतिविधि' : 'Recent Activity';

  String get recentActivityEmptyTitle =>
      isHindi ? 'अभी कोई हालिया गतिविधि नहीं है' : 'No recent activity yet';

  String get recentActivityEmptyBody => isHindi
      ? 'जब आप AI ट्यूटर से प्रश्न पूछेंगे या PDF अपलोड करेंगे, तो आपका इतिहास यहाँ दिखेगा।'
      : 'Once the backend is connected, your AI chats, uploaded PDFs, and quizzes will appear here.';

  // Bottom / Rail Navigation labels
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

  String get pahadiDialectTitle =>
      isHindi ? 'पहाड़ी बोली प्राथमिकता' : 'Pahadi Dialect Preference';

  String get pahadiDialectNote => isHindi
      ? 'प्रत्येक पहाड़ी बोली को अलग रखा गया है। सत्यापित बोली सहायता फ़ेज़ 7 में आएगी।'
      : 'Each Pahadi dialect is kept separate (never merged). Verified dialect support arrives in Phase 7.';

  String get themeModeTitle => isHindi ? 'ऐप थीम' : 'Appearance Theme';
  String get themeSystem => isHindi ? 'सिस्टम' : 'System';
  String get themeLight => isHindi ? 'लाइट' : 'Light';
  String get themeDark => isHindi ? 'डार्क' : 'Dark';

  String get placeholderNoticeTitle => isHindi
      ? 'यह मॉड्यूल अभी योजनाबद्ध चरण में है'
      : 'Upcoming Module Workspace';

  String get placeholderNoticeBody => isHindi
      ? 'यह स्क्रीन केवल नेविगेशन पूर्वावलोकन है। इसमें कोई नकली AI उत्तर या नकली आँकड़े नहीं दिखाए गए हैं।'
      : 'This workspace is a Phase 2 navigation preview. No fake AI answers or placeholder statistics are shown.';

  String get draftQuestionLabel => isHindi
      ? 'डैशबोर्ड से भेजा गया प्रश्न:'
      : 'Question carried from dashboard:';

  String get plannedCapabilitiesTitle =>
      isHindi ? 'योजनाबद्ध क्षमताएँ' : 'Planned Capabilities';

  String moduleTitle(LearningModule module) =>
      isHindi ? module.titleHi : module.titleEn;

  String moduleSubtitle(LearningModule module) =>
      isHindi ? module.subtitleHi : module.subtitleEn;

  List<String> moduleCapabilities(LearningModule module) =>
      isHindi ? module.plannedCapabilitiesHi : module.plannedCapabilitiesEn;

  static const List<LearningModule> modules = [
    LearningModule(
      id: LearningModuleId.tutor,
      titleEn: 'AI Study Tutor',
      titleHi: 'AI स्टडी ट्यूटर',
      subtitleEn: 'Step-by-step explanations in simple English or Hindi',
      subtitleHi: 'सरल हिंदी और अंग्रेज़ी में चरणबद्ध उत्तर',
      icon: Icons.school_rounded,
      accentColor: Color(0xFF1B6B52),
      phaseBadge: 'Phase 4',
      plannedCapabilitiesEn: [
        'Ask school, college, and competitive exam questions',
        'Beginner-friendly step-by-step explanations with examples',
        'Follow-up questions with saved conversation history',
      ],
      plannedCapabilitiesHi: [
        'स्कूल, कॉलेज और प्रतियोगी परीक्षाओं के प्रश्न पूछें',
        'उदाहरणों के साथ सरल व चरणबद्ध व्याख्या',
        'पिछले प्रश्नों पर आधारित फॉलो-अप प्रश्न',
      ],
    ),
    LearningModule(
      id: LearningModuleId.pdfStudio,
      titleEn: 'PDF Learning Studio',
      titleHi: 'PDF लर्निंग स्टूडियो',
      subtitleEn:
          'Upload textbooks, summarize chapters, ask with page citations',
      subtitleHi:
          'PDF अपलोड करें, सारांश बनाएँ और पेज संदर्भ सहित प्रश्न पूछें',
      icon: Icons.picture_as_pdf_rounded,
      accentColor: Color(0xFFB44C2E),
      phaseBadge: 'Phase 5',
      plannedCapabilitiesEn: [
        'Extract text page by page (including OCR for scanned PDFs)',
        'Identify chapters and generate concise summaries',
        'Answer questions strictly grounded in page references',
      ],
      plannedCapabilitiesHi: [
        'पेज-दर-पेज टेक्स्ट और स्कैन किए गए PDF के लिए OCR',
        'अध्यायों की पहचान और संक्षिप्त सारांश',
        'सटीक पेज नंबर के साथ दस्तावेज़ आधारित उत्तर',
      ],
    ),
    LearningModule(
      id: LearningModuleId.questionGenerator,
      titleEn: 'AI Question Generator',
      titleHi: 'AI प्रश्न जनरेटर',
      subtitleEn: 'MCQs, short/long answers, true/false & explanations',
      subtitleHi: 'MCQ, लघु/दीर्घ उत्तर, सही/गलत और व्याख्या बनाएँ',
      icon: Icons.quiz_rounded,
      accentColor: Color(0xFF2B5B84),
      phaseBadge: 'Phase 6',
      plannedCapabilitiesEn: [
        'Generate MCQs, short-answer, long-answer, and fill-in-the-blanks',
        'Select subject, chapter, difficulty, and question count',
        'Include verified answers and clear explanations',
      ],
      plannedCapabilitiesHi: [
        'MCQ, लघु, दीर्घ, सत्य/असत्य और रिक्त स्थान प्रश्न बनाएँ',
        'विषय, अध्याय, कठिनाई स्तर और संख्या चुनें',
        'हर प्रश्न का उत्तर और सरल व्याख्या प्राप्त करें',
      ],
    ),
    LearningModule(
      id: LearningModuleId.smartNotes,
      titleEn: 'Smart Notes Maker',
      titleHi: 'स्मार्ट नोट्स मेकर',
      subtitleEn: 'Summaries, definitions, tables, flowcharts & PDF export',
      subtitleHi: 'संक्षिप्त नोट्स, परिभाषाएँ, तालिकाएँ और PDF डाउनलोड',
      icon: Icons.edit_note_rounded,
      accentColor: Color(0xFF6B4C9A),
      phaseBadge: 'Phase 6',
      plannedCapabilitiesEn: [
        'Chapter summaries, key definitions, and comparison tables',
        'Text-based revision flowcharts',
        'Export generated study notes as PDF',
      ],
      plannedCapabilitiesHi: [
        'अध्याय सारांश, मुख्य परिभाषाएँ और तुलनात्मक तालिकाएँ',
        'रिवीज़न के लिए टेक्स्ट-आधारित फ्लोचार्ट',
        'बनाए गए नोट्स को PDF के रूप में डाउनलोड करें',
      ],
    ),
    LearningModule(
      id: LearningModuleId.voiceTeacher,
      titleEn: 'Voice Teacher',
      titleHi: 'वॉइस टीचर',
      subtitleEn: 'Ask by voice and listen with adjustable playback speed',
      subtitleHi: 'माइक से प्रश्न पूछें और बोलकर उत्तर सुनें',
      icon: Icons.record_voice_over_rounded,
      accentColor: Color(0xFF0F766E),
      phaseBadge: 'Phase 7',
      plannedCapabilitiesEn: [
        'Speech-to-text question input and text-to-speech playback',
        'Playback speed controls for Hindi and English',
        'Pahadi speech added only after quality verification',
      ],
      plannedCapabilitiesHi: [
        'आवाज़ से प्रश्न पूछें और ऑडियो में उत्तर सुनें',
        'हिंदी और अंग्रेज़ी के लिए बोलने की गति नियंत्रण',
        'गुणवत्ता परीक्षण के बाद ही पहाड़ी आवाज़ सहायता',
      ],
    ),
    LearningModule(
      id: LearningModuleId.examPrep,
      titleEn: 'Exam Preparation',
      titleHi: 'परीक्षा तैयारी',
      subtitleEn: 'Previous papers, mark-based answers, mocks & timetables',
      subtitleHi: 'पिछले प्रश्नपत्र, अंक-आधारित उत्तर और मॉक टेस्ट',
      icon: Icons.assignment_turned_in_rounded,
      accentColor: Color(0xFF9A5B13),
      phaseBadge: 'Phase 9',
      plannedCapabilitiesEn: [
        'Analyze uploaded previous-year papers without fake predictions',
        'Prepare 2, 5, 10, and 15-mark structured answers',
        'Generate mock tests and revision timetables',
      ],
      plannedCapabilitiesHi: [
        'पिछले वर्षों के प्रश्नपत्रों का विश्लेषण (बिना झूठे अनुमान के)',
        '2, 5, 10 और 15 अंकों के अनुसार उत्तर तैयार करें',
        'मॉक टेस्ट और रिवीज़न टाइमटेबल बनाएँ',
      ],
    ),
    LearningModule(
      id: LearningModuleId.translator,
      titleEn: 'Language Translator',
      titleHi: 'भाषा अनुवादक',
      subtitleEn: 'Hindi, English & separate Pahadi dialect support',
      subtitleHi: 'हिंदी, अंग्रेज़ी और अलग-अलग पहाड़ी बोलियों का अनुवाद',
      icon: Icons.translate_rounded,
      accentColor: Color(0xFF3F6212),
      phaseBadge: 'Phase 7',
      plannedCapabilitiesEn: [
        'Hindi <-> English translation with technical word explanations',
        'Separate Shimla-region Pahari, Mandeali, Kangri, Kullui, Sirmauri',
        'Keep dialect differences visible and verifiable',
      ],
      plannedCapabilitiesHi: [
        'हिंदी <-> अंग्रेज़ी अनुवाद और कठिन शब्दों की व्याख्या',
        'शिमला पहाड़ी, मंडयाली, कांगड़ी, कुल्लुई, सिरमौरी की अलग पहचान',
        'बोलियों के अंतर को स्पष्ट और प्रमाणित बनाए रखना',
      ],
    ),
    LearningModule(
      id: LearningModuleId.photoSolver,
      titleEn: 'Photo Question Solver',
      titleHi: 'फ़ोटो प्रश्न सॉल्वर',
      subtitleEn: 'Capture question images, edit OCR text & solve step by step',
      subtitleHi: 'प्रश्न की फ़ोटो लें, OCR टेक्स्ट सुधारें और हल देखें',
      icon: Icons.photo_camera_rounded,
      accentColor: Color(0xFF0369A1),
      phaseBadge: 'Phase 8',
      plannedCapabilitiesEn: [
        'Capture or upload question photos and math expressions',
        'Manually correct OCR text before solving',
        'Get clear step-by-step solutions',
      ],
      plannedCapabilitiesHi: [
        'प्रश्न या गणित के सवाल की फ़ोटो अपलोड या कैप्चर करें',
        'हल से पहले गलत OCR टेक्स्ट को सुधारने की सुविधा',
        'चरणबद्ध समाधान और स्पष्ट व्याख्या',
      ],
    ),
    LearningModule(
      id: LearningModuleId.progressTracker,
      titleEn: 'Student Progress Tracker',
      titleHi: 'प्रगति ट्रैकर',
      subtitleEn: 'Study goals, completed chapters, quiz scores & weak topics',
      subtitleHi: 'लक्ष्य, पूर्ण अध्याय, क्विज़ अंक और कमज़ोर विषय',
      icon: Icons.insights_rounded,
      accentColor: Color(0xFF7C2D12),
      phaseBadge: 'Phase 10',
      plannedCapabilitiesEn: [
        'Track study time, completed chapters, and quiz scores',
        'Highlight weak topics and revision reminders',
        'View weekly progress reports',
      ],
      plannedCapabilitiesHi: [
        'अध्ययन समय, पूर्ण अध्याय और क्विज़ स्कोर ट्रैक करें',
        'कमज़ोर विषयों की पहचान और रिवीज़न रिमाइंडर',
        'साप्ताहिक प्रगति रिपोर्ट देखें',
      ],
    ),
    LearningModule(
      id: LearningModuleId.personalizedLearning,
      titleEn: 'Personalized Learning',
      titleHi: 'व्यक्तिगत शिक्षण योजना',
      subtitleEn: 'Course, subjects, language, difficulty & study plan',
      subtitleHi: 'कक्षा, विषय, भाषा, स्तर और व्यक्तिगत अध्ययन योजना',
      icon: Icons.tune_rounded,
      accentColor: Color(0xFF4338CA),
      phaseBadge: 'Phase 10',
      plannedCapabilitiesEn: [
        'Set education level, class/course, and subjects',
        'Choose preferred language and explanation difficulty',
        'Manage personal learning goals and study plans',
      ],
      plannedCapabilitiesHi: [
        'शिक्षा स्तर, कक्षा/कोर्स और विषय चुनें',
        'पसंदीदा भाषा और समझाने का स्तर तय करें',
        'अपने सीखने के लक्ष्य और अध्ययन योजना बनाएँ',
      ],
    ),
  ];
}
