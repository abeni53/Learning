import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day48_lesson.dart';

void main() {
  group('Day 48: CustomPainter & 2D Canvas Widget Tests', () {
    testWidgets('renders Day 48 lesson and CustomPaint canvases', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day48LessonView(),
        ),
      );

      expect(find.text('Day 48: CustomPainter & Canvas'), findsOneWidget);
      expect(find.text('Direct 2D Canvas Drawing'), findsOneWidget);
      expect(find.text('Interactive Wave Line Chart'), findsOneWidget);

      // Verify that CustomPaint widgets are mounted in widget tree
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('tapping point chip updates selected metric', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day48LessonView(),
        ),
      );

      // Tap P1 chip
      await tester.tap(find.text('P1'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Selected metric:'), findsOneWidget);
    });
  });
}
