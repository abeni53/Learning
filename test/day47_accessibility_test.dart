import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day47_lesson.dart';

void main() {
  group('Day 47: Accessibility & Semantics Widget Tests', () {
    testWidgets('renders Day 47 lesson and TalkBack simulator box', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day47LessonView(),
        ),
      );

      expect(find.text('Day 47: Accessibility & Semantics'), findsOneWidget);
      expect(find.text('TalkBack / VoiceOver Simulator'), findsOneWidget);
      expect(find.text('1. Custom Semantics with Actions'), findsOneWidget);
      expect(find.text('2. MergeSemantics (Single Target Focus)'), findsOneWidget);
    });

    testWidgets('toggling bookmark updates custom semantics and UI state', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day47LessonView(),
        ),
      );

      // Initial state
      expect(find.text('Add to Wishlist'), findsOneWidget);

      // Tap to toggle
      await tester.tap(find.text('Add to Wishlist'));
      await tester.pumpAndSettle();

      // Updated state
      expect(find.text('Bookmarked'), findsOneWidget);
    });
  });
}
