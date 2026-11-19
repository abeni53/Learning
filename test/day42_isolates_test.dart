import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day42_lesson.dart';

void main() {
  group('Day 42 - Concurrency & Isolates Logic', () {
    test('heavyPrimeCount correctly counts primes up to a number', () {
      expect(heavyPrimeCount(10), 4);
      expect(heavyPrimeCount(20), 8);
    });

    testWidgets('Day42LessonView renders all controls and visual indicator', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day42LessonView(),
        ),
      );

      expect(find.text('Day 42: Concurrency & Isolates'), findsOneWidget);
      expect(find.text('Event Loop vs Isolates'), findsOneWidget);
      expect(find.textContaining('Main Thread'), findsOneWidget);
      expect(find.textContaining('Isolate / compute()'), findsOneWidget);
    });
  });
}
