import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day65_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day65LessonView());

  group('Day 65 · Live Coding Challenges', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 65 · Live Coding Challenges'), findsOneWidget);
      expect(find.textContaining('Live Coding Interview Patterns'),
          findsOneWidget);
      expect(find.textContaining('Clarify'), findsOneWidget);
    });

    testWidgets('shows first challenge by default', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Widget Tree Depth Counter'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('10 min limit'), findsOneWidget);
    });

    testWidgets('challenge selector switches question', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // Tap Q2 chip
      await tester.tap(find.text('Q2: Medium'));
      await tester.pumpAndSettle();

      expect(find.text('LRU Cache for Image Widgets'), findsOneWidget);
      expect(find.text('Medium'), findsWidgets); // chip + title chip
    });

    testWidgets('timer starts and stops', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // Start timer
      await tester.tap(find.byKey(const Key('start_timer')));
      await tester.pump(const Duration(seconds: 2));

      // Timer should show running countdown
      expect(find.textContaining(':'), findsWidgets);

      // Stop timer
      await tester.tap(find.byKey(const Key('stop_timer')));
      await tester.pumpAndSettle();

      // Start button should reappear
      expect(find.text('Start'), findsOneWidget);
    });

    testWidgets('hint toggle reveals and hides hint', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // No hint initially
      expect(find.textContaining('DFS recursion'), findsNothing);

      // Show hint
      await tester.tap(find.byKey(const Key('toggle_hint')));
      await tester.pumpAndSettle();
      expect(find.textContaining('DFS recursion'), findsOneWidget);

      // Hide hint
      await tester.tap(find.byKey(const Key('toggle_hint')));
      await tester.pumpAndSettle();
      expect(find.textContaining('DFS recursion'), findsNothing);
    });

    testWidgets('solution toggle reveals code', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // No solution code initially
      expect(find.textContaining('maxDepth'), findsNothing);

      // Reveal solution
      await tester.tap(find.byKey(const Key('toggle_solution')));
      await tester.pumpAndSettle();
      expect(find.textContaining('maxDepth'), findsOneWidget);
      expect(find.textContaining('O(n) time'), findsOneWidget);
    });

    testWidgets('approach selector highlights choice', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('DFS / BFS'));
      await tester.pumpAndSettle();

      expect(find.text('Selected: DFS / BFS'), findsOneWidget);
    });

    testWidgets('checklist card is present', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // Scroll to bottom
      await tester.scrollUntilVisible(
        find.textContaining('Interview Day Checklist'),
        200,
      );

      expect(find.textContaining('Interview Day Checklist'), findsOneWidget);
      expect(find.textContaining('edge cases'), findsOneWidget);
    });
  });
}
