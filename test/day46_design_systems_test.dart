import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day46_lesson.dart';

void main() {
  group('Day 46: Design Systems & Atomic Components Widget Tests', () {
    testWidgets('renders Day 46 lesson and design token chips', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day46LessonView(),
        ),
      );

      expect(find.text('Day 46: Design Systems'), findsOneWidget);
      expect(find.text('Design Tokens & ThemeExtensions'), findsOneWidget);
      expect(find.text('Spacing.md: 16px'), findsOneWidget);
      expect(find.text('Primary Token'), findsOneWidget);
      expect(find.text('Danger'), findsOneWidget);
    });

    testWidgets('tapping primary button triggers loading state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day46LessonView(),
        ),
      );

      // Tap Primary button
      await tester.tap(find.text('Primary Token'));
      await tester.pump();

      // Shows circular spinner inside button
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Fast forward
      await tester.pump(const Duration(milliseconds: 1600));
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
