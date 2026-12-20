import 'package:students_own_ai/features/modules/domain/learning_module.dart';

/// Pure catalog of the 10 Student's Own AI learning modules.
class ModuleCatalog {
  ModuleCatalog._();

  static const List<LearningModule> modules = [
    LearningModule(
      id: LearningModuleId.tutor,
      titleEn: 'AI Study Tutor',
      titleHi: 'AI स्टडी ट्यूटर',
      subtitleEn: 'Step-by-step explanations in simple English or Hindi',
      subtitleHi: 'सरल हिंदी और अंग्रेज़ी में चरणबद्ध उत्तर',
      availabilityEn: 'Preview',
      availabilityHi: 'पूर्वावलोकन',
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
      availabilityEn: 'Preview',
      availabilityHi: 'पूर्वावलोकन',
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
      availabilityEn: 'Coming soon',
      availabilityHi: 'जल्द उपलब्ध',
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
      availabilityEn: 'Coming soon',
      availabilityHi: 'जल्द उपलब्ध',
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
      availabilityEn: 'Coming soon',
      availabilityHi: 'जल्द उपलब्ध',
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
      availabilityEn: 'Coming soon',
      availabilityHi: 'जल्द उपलब्ध',
      plannedCapabilitiesEn: [
        'Analyze uploaded previous-year papers from historical frequency',
        'Prepare 2, 5, 10, and 15-mark structured answers',
        'Generate mock tests and revision timetables',
      ],
      plannedCapabilitiesHi: [
        'पिछले वर्षों के प्रश्नपत्रों के ऐतिहासिक पैटर्न का विश्लेषण',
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
      availabilityEn: 'Coming soon',
      availabilityHi: 'जल्द उपलब्ध',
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
      availabilityEn: 'Coming soon',
      availabilityHi: 'जल्द उपलब्ध',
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
      availabilityEn: 'Preview',
      availabilityHi: 'पूर्वावलोकन',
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
      availabilityEn: 'Preview',
      availabilityHi: 'पूर्वावलोकन',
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
