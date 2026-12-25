import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day88_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day88LessonView());

  group('Day 88 · Drift SQL & Migrations', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 88 · Drift SQL & Migrations'), findsOneWidget);
      expect(
        find.textContaining('Drift SQL & Schema Migrations'),
        findsOneWidget,
      );
    });

    testWidgets('migration simulator and performance chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('v2 → v3 (New Table)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('CREATE TABLE IF NOT EXISTS'), findsOneWidget);

      await tester.tap(find.text('Batch Insert'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Single SQLite transaction'), findsOneWidget);
    });
  });
}
