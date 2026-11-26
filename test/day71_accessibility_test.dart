import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day71_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day71LessonView());

  group('Day 71 · Accessibility & Inclusive Design', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 71 · Accessibility & Inclusive Design'),
          findsOneWidget);
      expect(find.textContaining('Flutter Accessibility'), findsOneWidget);
    });

    testWidgets('semantics audit shows issue and fix when toggled on',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.textContaining('Toggle Semantics ON'), findsOneWidget);

      await tester.tap(find.byKey(const Key('semantics_switch')));
      await tester.pumpAndSettle();

      expect(find.textContaining('No semantic label'), findsOneWidget);
      expect(find.textContaining('WCAG 1.1.1'), findsOneWidget);

      // Switch to widget 2
      await tester.tap(find.text('Widget 2'));
      await tester.pumpAndSettle();
      expect(find.textContaining('no tooltip'), findsOneWidget);
    });

    testWidgets('contrast checker shows pass/fail for color pairs',
        (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.scrollUntilVisible(
        find.text('Dark on White'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      // Dark on White should pass
      expect(find.textContaining('PASS'), findsOneWidget);

      // Switch to Light Gray on White (fails)
      await tester.tap(find.text('Light Gray on White'));
      await tester.pumpAndSettle();
      expect(find.textContaining('FAIL'), findsOneWidget);
    });

    testWidgets('a11y checklist tracks progress', (tester) async {
      tester.view.physicalSize = const Size(800, 3600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.scrollUntilVisible(
        find.text('All images have semantic labels'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('0%'), findsOneWidget);

      await tester.tap(find.text('All images have semantic labels'));
      await tester.pumpAndSettle();

      // 1 of 6 = ~17%
      expect(find.text('17%'), findsOneWidget);
    });
  });
}
