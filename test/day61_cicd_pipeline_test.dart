import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day61_lesson.dart';

void main() {
  group('Day 61: CI/CD & Automated Quality Gates Widget Tests', () {
    testWidgets('renders Day 61 title, coverage gate and 5 workflow stages', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day61LessonView(),
        ),
      );

      expect(find.text('Day 61: CI/CD & Quality Gates'), findsOneWidget);
      expect(find.text('Continuous Integration & Delivery Gates'), findsOneWidget);
      expect(find.text('Automated Code Coverage Gate'), findsOneWidget);
      expect(find.text('84.5% / 80% Required'), findsOneWidget);
      expect(find.text('1. Environment Setup'), findsOneWidget);
      expect(find.text('2. Static Analysis & Linter'), findsOneWidget);
      expect(find.text('3. Test Matrix & Coverage Gate'), findsOneWidget);
      expect(find.text('4. Release Compilation'), findsOneWidget);
      expect(find.text('5. Artifact Distribution'), findsOneWidget);
      expect(find.text('Run CI/CD Pipeline'), findsOneWidget);
    });

    testWidgets('executing successful pipeline steps through all stages and uploads artifact', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day61LessonView(),
        ),
      );

      final runBtn = find.byKey(const Key('btn_run_pipeline'));
      await tester.tap(runBtn);
      await tester.pump();

      expect(find.text('Executing Runner...'), findsOneWidget);

      // Step through all 5 stages (5 * 600ms = 3000ms)
      for (int i = 0; i < 7; i++) {
        await tester.pump(const Duration(milliseconds: 650));
      }

      expect(find.textContaining('ALL QUALITY GATES PASSED!'), findsOneWidget);
      expect(find.textContaining('App bundle uploaded to internal track'), findsOneWidget);
      expect(find.text('Run CI/CD Pipeline'), findsOneWidget);
    });

    testWidgets('simulating linter failure stops pipeline at step 2 and blocks merge', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day61LessonView(),
        ),
      );

      // Enable linter error
      final checkboxFinder = find.byKey(const Key('checkbox_sim_linter_error'));
      await tester.tap(checkboxFinder);
      await tester.pump();

      // Trigger pipeline
      final runBtn = find.byKey(const Key('btn_run_pipeline'));
      await tester.tap(runBtn);
      await tester.pump();

      // Step through step 1 (setup) and step 2 (analyze failure)
      for (int i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 650));
      }

      expect(find.textContaining('ERROR: Analysis failed with 2 fatal warnings'), findsOneWidget);
      expect(find.textContaining('Workflow TERMINATED with exit code 1. PR merge BLOCKED.'), findsOneWidget);
      expect(find.byIcon(Icons.cancel), findsOneWidget);
    });

    testWidgets('reset button restores idle status and clears runner console', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day61LessonView(),
        ),
      );

      // Run partially then reset
      final runBtn = find.byKey(const Key('btn_run_pipeline'));
      await tester.tap(runBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final resetBtn = find.byKey(const Key('btn_reset_pipeline'));
      await tester.tap(resetBtn);
      await tester.pump();

      expect(find.textContaining('Pipeline reset. Ready to trigger.'), findsOneWidget);
    });
  });
}
