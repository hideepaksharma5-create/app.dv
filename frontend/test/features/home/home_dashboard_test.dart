import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/app/app.dart';

void main() {
  testWidgets(
    'Dashboard renders active AI Study Tutor, recent state, and prioritized roadmap',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

      expect(find.text("Student's Own AI"), findsOneWidget);
      expect(find.text('Welcome, Student!'), findsOneWidget);
      expect(find.text('AI Study Tutor'), findsAtLeastNWidgets(1));
      expect(find.text('Start studying'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('1. Notes & PDF Learning Studio'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Upcoming Roadmap (Planned)'), findsOneWidget);
      expect(find.text('1. Notes & PDF Learning Studio'), findsOneWidget);
    },
  );

  testWidgets('Language toggle switches focused dashboard labels to Hindi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    await tester.tap(find.text('हिं'));
    await tester.pumpAndSettle();

    expect(find.text('नमस्ते, विद्यार्थी!'), findsOneWidget);
    expect(find.text('बातचीत शुरू करें'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('आगामी रोडमैप (योजनाबद्ध)'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('आगामी रोडमैप (योजनाबद्ध)'), findsOneWidget);
  });

  testWidgets('Ask-AI bar routes to Tutor auth gate when signed out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    await tester.enterText(
      find.byType(TextField),
      'What is an Operating System?',
    );
    await tester.tap(find.text('Ask Tutor'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to AI Study Tutor'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
