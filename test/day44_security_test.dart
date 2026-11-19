import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day44_lesson.dart';

void main() {
  group('Day 44: Biometric & Security Privacy Widget Tests', () {
    testWidgets('renders Day 44 lesson with sensitive content and lock button', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day44LessonView(),
        ),
      );

      expect(find.text('Day 44: Security & Privacy'), findsOneWidget);
      expect(find.text('\$48,920.50'), findsOneWidget);
      expect(find.text('Lock Screen Now'), findsOneWidget);
      expect(find.text('Enable Biometrics'), findsOneWidget);
    });

    testWidgets('locking screen shows PIN keypad and allows unlock with 1234', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day44LessonView(),
        ),
      );

      // Tap lock button
      await tester.tap(find.text('Lock Screen Now'));
      await tester.pump();

      // Screen is locked
      expect(find.text('Enter Security PIN'), findsOneWidget);

      // Tap 1, 2, 3, 4
      await tester.tap(find.text('1'));
      await tester.pump();
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('3'));
      await tester.pump();
      await tester.tap(find.text('4'));
      await tester.pumpAndSettle();

      // Unlocks and shows balance again
      expect(find.text('\$48,920.50'), findsOneWidget);
      expect(find.text('Enter Security PIN'), findsNothing);
    });
  });
}
