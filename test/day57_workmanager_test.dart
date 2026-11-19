import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day57_lesson.dart';

void main() {
  group('Day 57: WorkManager & Background Sync Widget Tests', () {
    testWidgets('renders Day 57 title, hardware states and task choices', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day57LessonView(),
        ),
      );

      expect(find.text('Day 57: WorkManager & Background Sync'), findsOneWidget);
      expect(find.text('Reliable Background Processing'), findsOneWidget);
      expect(find.text('Device Hardware State (Simulated Environment)'), findsOneWidget);
      expect(find.text('Periodic Order & Catalog Sync'), findsWidgets);
      expect(find.text('Batch Receipt Upload Queue'), findsOneWidget);
      expect(find.text('Cache Prune & Log Compaction'), findsOneWidget);
    });

    testWidgets('switching selected task updates active policy panel', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day57LessonView(),
        ),
      );

      // Select Batch Receipt Upload Queue
      final uploadCard = find.byKey(const Key('task_card_upload_receipts'));
      await tester.tap(uploadCard);
      await tester.pump();

      expect(find.text('Batch Receipt Upload Queue Policy & Constraints'), findsOneWidget);
    });

    testWidgets('enqueuing task with satisfied constraints runs and logs success', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day57LessonView(),
        ),
      );

      final enqueueBtn = find.byKey(const Key('enqueue_task_button'));
      await tester.tap(enqueueBtn);
      await tester.pump();

      expect(find.text('Status: ENQUEUED'), findsOneWidget);

      // Step past enqueue delay to running
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('Status: RUNNING (Isolate Active)'), findsOneWidget);

      // Step past isolate execution to succeeded
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('Status: SUCCEEDED'), findsOneWidget);
      expect(find.textContaining('Work completed with Result.success()'), findsOneWidget);
    });

    testWidgets('unmet constraint holds task in WAITING and automatically executes when constraint is fulfilled', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day57LessonView(),
        ),
      );

      // Disconnect charger
      final chargingToggle = find.byKey(const Key('sim_toggle_charging'));
      await tester.tap(chargingToggle);
      await tester.pump();

      // Enqueue task requiring charging
      final enqueueBtn = find.byKey(const Key('enqueue_task_button'));
      await tester.tap(enqueueBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.text('Status: WAITING (Constraints Unmet)'), findsOneWidget);
      expect(find.textContaining('Waiting for Charger'), findsOneWidget);

      // Plug in charger
      await tester.tap(chargingToggle);
      await tester.pump();

      expect(find.text('Status: RUNNING (Isolate Active)'), findsOneWidget);

      // Let it finish
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('Status: SUCCEEDED'), findsOneWidget);
    });

    testWidgets('canceling active task resets status to IDLE', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day57LessonView(),
        ),
      );

      final enqueueBtn = find.byKey(const Key('enqueue_task_button'));
      await tester.tap(enqueueBtn);
      await tester.pump();

      expect(find.text('Status: ENQUEUED'), findsOneWidget);

      final cancelBtn = find.byKey(const Key('cancel_task_button'));
      await tester.tap(cancelBtn);
      await tester.pump();

      expect(find.text('Status: IDLE'), findsOneWidget);
      expect(find.textContaining('Task cancelled via Workmanager().cancelByUniqueName()'), findsOneWidget);
    });
  });
}
