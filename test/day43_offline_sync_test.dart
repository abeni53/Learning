import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day43_lesson.dart';

void main() {
  group('Day 43: Offline-First Architecture Widget Tests', () {
    testWidgets('renders Day 43 lesson with initial tasks and network toggle', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day43LessonView(),
        ),
      );

      expect(find.text('Day 43: Offline-First & Sync'), findsOneWidget);
      expect(find.textContaining('Offline Mode'), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
      expect(find.text('Review production pull requests'), findsOneWidget);
      expect(find.text('Design offline cache architecture'), findsOneWidget);
    });

    testWidgets('adding task in offline mode marks it as pending sync', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day43LessonView(),
        ),
      );

      // Enter task title
      await tester.enterText(find.byType(TextField), 'Write integration tests');
      await tester.tap(find.byIcon(Icons.add_circle));
      await tester.pump();

      expect(find.text('Write integration tests'), findsOneWidget);
      // Because offline switch defaults to false, it should show 'Pending' chip
      expect(find.text('Pending'), findsWidgets);
    });
  });
}
