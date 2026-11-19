import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day51_lesson.dart';

void main() {
  group('Day 51: GraphQL & Subscriptions Widget Tests', () {
    testWidgets('renders Day 51 lesson and GraphQL query controls', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day51LessonView(),
        ),
      );

      // Settle the simulated 600ms initial query timer
      await tester.pumpAndSettle();

      expect(find.text('Day 51: GraphQL & Subscriptions'), findsOneWidget);
      expect(find.text('REST vs GraphQL'), findsOneWidget);
      expect(find.text('Customize GraphQL Request Payload'), findsOneWidget);
      expect(find.text('Include Rating (nested object)'), findsOneWidget);
    });

    testWidgets('toggling subscription switch updates connection status and clears timers', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day51LessonView(),
        ),
      );

      await tester.pumpAndSettle();

      // Scroll to ensure the switch is visible inside ListView
      final switchFinder = find.byType(Switch);
      await tester.scrollUntilVisible(switchFinder, 200);
      await tester.pumpAndSettle();

      // Tap subscription switch ON
      await tester.tap(switchFinder);
      await tester.pump();

      expect(find.textContaining('Listening to live subscription'), findsOneWidget);

      // Turn OFF immediately and advance timer so no pending timers leak in test
      await tester.tap(switchFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 2000));
    });
  });
}
