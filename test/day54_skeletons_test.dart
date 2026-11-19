import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day54_lesson.dart';

void main() {
  group('Day 54: Skeletons & Micro-Interactions Widget Tests', () {
    testWidgets('renders Day 54 lesson and shimmer skeleton initially', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day54LessonView(),
        ),
      );

      expect(find.text('Day 54: Skeletons & Micro-Interactions'), findsOneWidget);
      expect(find.text('Perceived Performance & Feedback'), findsOneWidget);
      expect(find.text('State: SKELETON SHIMMER'), findsOneWidget);
    });

    testWidgets('toggling switch reveals loaded content card', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day54LessonView(),
        ),
      );

      // Tap toggle switch
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('State: CONTENT LOADED'), findsOneWidget);
      expect(find.text('Noise Cancelling Studio Headphones'), findsOneWidget);
      expect(find.text('\$299.00 · In Stock'), findsOneWidget);
    });

    testWidgets('scrolling to heart button and tapping triggers like micro-interaction', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day54LessonView(),
        ),
      );

      final heartFinder = find.byIcon(Icons.favorite_border);
      await tester.scrollUntilVisible(heartFinder, 200);
      await tester.pump();

      expect(find.text('142 likes'), findsOneWidget);

      await tester.tap(heartFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('143 likes'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });
}
