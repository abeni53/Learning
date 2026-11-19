import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day45_lesson.dart';

void main() {
  group('Day 45: CI/CD & Crash Reporting Widget Tests', () {
    testWidgets('renders Day 45 lesson with CI simulator and crash controls', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day45LessonView(),
        ),
      );

      expect(find.text('Day 45: CI/CD & Crash Reporting'), findsOneWidget);
      expect(find.text('GitHub Actions CI Pipeline'), findsOneWidget);
      expect(find.text('Run CI'), findsOneWidget);
      expect(find.text('Simulate Critical Error'), findsOneWidget);
    });

    testWidgets('running CI advances pipeline stages to passed', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day45LessonView(),
        ),
      );

      // Tap Run CI
      await tester.tap(find.text('Run CI'));
      await tester.pump();

      // Fast-forward through the 3 simulated stages
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();

      // 3 checkmark icons for 3 passed stages
      expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    });
  });
}
