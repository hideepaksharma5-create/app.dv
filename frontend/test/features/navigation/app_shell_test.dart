import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:students_own_ai/app/app.dart';

void main() {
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

  testWidgets(
    'Profile screen refreshes dialect dropdown when switching to Hindi',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('हिन्दी (Hindi)'));
      await tester.pumpAndSettle();

      expect(find.text('प्रोफ़ाइल और सेटिंग्स'), findsOneWidget);
      expect(find.text('पहाड़ी बोली प्राथमिकता'), findsOneWidget);
      expect(find.text('चयनित नहीं'), findsWidgets);
    },
  );

  testWidgets('Profile screen refreshes dialect dropdown when switching to Hindi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('हिन्दी (Hindi)'));
    await tester.pumpAndSettle();

    expect(find.text('प्रोफ़ाइल और सेटिंग्स'), findsOneWidget);
    expect(find.text('पहाड़ी बोली प्राथमिकता'), findsOneWidget);
    expect(find.text('चयनित नहीं'), findsWidgets);
  });

  testWidgets('System back returns from Profile tab to Home dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StudentsOwnAiApp()));

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Preferences'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Welcome, Student!'), findsOneWidget);
  });
}
