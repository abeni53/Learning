import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day62_lesson.dart';

void main() {
  group('Day 62: Fastlane & Store Automation Widget Tests', () {
    testWidgets('renders Day 62 title, concept banner and lane targets', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day62LessonView(),
        ),
      );

      expect(find.text('Day 62: Fastlane & Store Publishing'), findsOneWidget);
      expect(find.text('Fastlane & App Store Publishing'), findsOneWidget);
      expect(find.text('Select Fastlane Deployment Target'), findsOneWidget);
      expect(find.text('Android Beta'), findsOneWidget);
      expect(find.text('TestFlight'), findsOneWidget);
      expect(find.text('Play Prod'), findsOneWidget);
      expect(find.text('1. Credentials & Auth'), findsOneWidget);
      expect(find.text('Execute Lane'), findsOneWidget);
    });

    testWidgets('selecting Play Prod displays staged rollout controls', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day62LessonView(),
        ),
      );

      // Select Play Prod
      await tester.tap(find.text('Play Prod'));
      await tester.pump();

      expect(find.text('Google Play Staged Rollout'), findsOneWidget);
      expect(find.text('10% Active Users'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('executes Fastlane lane, advances steps and finishes with success log', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day62LessonView(),
        ),
      );

      final executeBtn = find.byKey(const Key('btn_execute_lane'));
      await tester.tap(executeBtn);
      await tester.pump();

      expect(find.text('Running Lane...'), findsOneWidget);
      expect(find.text('Target Build #43'), findsOneWidget);

      // Step through all 5 steps (5 * 600ms = 3000ms)
      for (int i = 0; i < 7; i++) {
        await tester.pump(const Duration(milliseconds: 650));
      }

      expect(find.textContaining('[SUCCESS] Fastlane finished successfully!'), findsOneWidget);
      expect(find.text('Execute Lane'), findsOneWidget);
    });

    testWidgets('reset button resets execution state and clears step index', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day62LessonView(),
        ),
      );

      final executeBtn = find.byKey(const Key('btn_execute_lane'));
      await tester.tap(executeBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final resetBtn = find.byKey(const Key('btn_reset_lane'));
      await tester.tap(resetBtn);
      await tester.pump();

      expect(find.textContaining('Fastlane CLI ready.'), findsOneWidget);
      expect(find.text('Execute Lane'), findsOneWidget);
    });
  });
}
