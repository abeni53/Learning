import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day64_lesson.dart';

void main() {
  group('Day 64: Senior System Design & Technical Interview Tests', () {
    testWidgets('renders Day 64 title, concepts and system design outbox', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day64LessonView(),
        ),
      );

      expect(find.text('Day 64: System Design & Interviews'), findsOneWidget);
      expect(find.text('Senior Interview & System Design'), findsOneWidget);
      expect(find.text('System Design: Offline Outbox Queue'), findsOneWidget);
      expect(find.text('OFFLINE (Pending Queue)'), findsOneWidget);
      expect(find.text('Senior Technical Questions & Rubrics'), findsOneWidget);
      expect(find.text('The 4-Pillar Senior Interview Formula'), findsOneWidget);
    });

    testWidgets('sending message offline queues it as pending with clock icon', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day64LessonView(),
        ),
      );

      // Enter chat message
      final inputFinder = find.byKey(const Key('input_chat_msg'));
      await tester.enterText(inputFinder, 'Offline message test payload');
      await tester.pump();

      // Tap send
      final sendBtn = find.byKey(const Key('btn_send_chat_msg'));
      await tester.tap(sendBtn);
      await tester.pump();

      expect(find.text('Offline message test payload'), findsOneWidget);
      expect(find.byIcon(Icons.access_time), findsOneWidget);
    });

    testWidgets('restoring network flushes queue and transitions pending message to sent', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day64LessonView(),
        ),
      );

      // Send pending message first
      final inputFinder = find.byKey(const Key('input_chat_msg'));
      await tester.enterText(inputFinder, 'Queued item');
      await tester.tap(find.byKey(const Key('btn_send_chat_msg')));
      await tester.pump();

      expect(find.byIcon(Icons.access_time), findsOneWidget);

      // Toggle network to online
      final toggleBtn = find.byKey(const Key('btn_toggle_network'));
      await tester.tap(toggleBtn);
      await tester.pump();

      expect(find.text('ONLINE (Synced)'), findsOneWidget);
      expect(find.byIcon(Icons.access_time), findsNothing);
      expect(find.byIcon(Icons.done_all), findsWidgets);
    });

    testWidgets('expanding question accordion displays deep-dive technical rubric', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day64LessonView(),
        ),
      );

      // Question 1 initially expanded
      expect(find.textContaining('When setState() is called, Flutter walks the Element Tree'), findsOneWidget);

      // Tap question 2 to expand
      final q2Finder = find.byKey(const Key('question_tile_1'));
      await tester.tap(q2Finder);
      await tester.pumpAndSettle();

      expect(find.textContaining('The event loop processes all pending microtasks'), findsOneWidget);
    });
  });
}
