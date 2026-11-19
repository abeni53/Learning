import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day50_lesson.dart';

void main() {
  group('Day 50: Memory & Leak Profiling Widget Tests', () {
    testWidgets('renders Day 50 lesson and memory inspector metrics', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day50LessonView(),
        ),
      );

      expect(find.text('Day 50: Memory & Leak Profiling'), findsOneWidget);
      expect(find.text('Memory Retention Inspector'), findsOneWidget);
      expect(find.text('Allocate Resource'), findsOneWidget);
      expect(find.text('Senior Developer Memory Checklist'), findsOneWidget);
    });

    testWidgets('allocating in clean mode tracks allocations without leaking', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day50LessonView(),
        ),
      );

      // Tap Allocate Resource in clean mode
      await tester.tap(find.text('Allocate Resource'));
      await tester.pumpAndSettle();

      expect(find.text('1 objects'), findsOneWidget);
      // Retained should stay at 0 in clean mode
      expect(find.text('0'), findsOneWidget);
    });
  });
}
