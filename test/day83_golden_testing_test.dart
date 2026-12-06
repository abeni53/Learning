import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day83_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day83LessonView());

  group('Day 83 · Golden Testing & Visual QA', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Day 83 · Golden Testing & Visual QA'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Golden Testing & Visual Regression'),
        findsOneWidget,
      );
    });

    testWidgets('failure triage and variant matrix switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('OS Skia Diff'));
      await tester.pumpAndSettle();
      expect(find.textContaining('LocalFileComparator'), findsOneWidget);

      await tester.tap(find.text('Dark · 390px'));
      await tester.pumpAndSettle();
      expect(find.textContaining('checkout_dark_390.png'), findsOneWidget);
    });
  });
}
