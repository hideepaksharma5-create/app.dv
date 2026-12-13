import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/app/app.dart';

void main() {
  testWidgets('Dashboard renders branding, honest progress, and modules', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    expect(find.text("Student's Own AI"), findsOneWidget);
    expect(find.text('Welcome, Student!'), findsOneWidget);
    expect(find.text('Your Study Progress'), findsOneWidget);
    expect(find.text('0 min'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('AI Study Tutor'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('AI Study Tutor'), findsOneWidget);
    expect(find.text('PDF Learning Studio'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('No recent activity yet'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No recent activity yet'), findsOneWidget);
  });

  testWidgets('Language toggle switches dashboard labels to Hindi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    await tester.tap(find.text('हिं'));
    await tester.pumpAndSettle();

    expect(find.text('नमस्ते, विद्यार्थी!'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('मुख्य शिक्षण मॉड्यूल'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('मुख्य शिक्षण मॉड्यूल'), findsOneWidget);
  });

  testWidgets('Ask-AI bar routes draft question to AI Tutor preview', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    await tester.enterText(
      find.byType(TextField),
      'What is an Operating System?',
    );
    await tester.tap(find.text('Open Tutor'));
    await tester.pumpAndSettle();

    expect(find.text('Question carried from dashboard:'), findsOneWidget);
    expect(find.text('What is an Operating System?'), findsOneWidget);
    expect(find.text('Upcoming Module Workspace'), findsOneWidget);
  });

  testWidgets(
    'Responsive layouts render cleanly on mobile and wide web sizes',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets('Profile screen shows distinct Pahadi dialect choices', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Preferences'), findsOneWidget);
    expect(find.text('Pahadi Dialect Preference'), findsOneWidget);
    expect(find.text('Appearance Theme'), findsOneWidget);
  });
}
