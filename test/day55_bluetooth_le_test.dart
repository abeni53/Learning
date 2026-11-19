import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day55_lesson.dart';

void main() {
  group('Day 55: Bluetooth LE & GATT Architecture Widget Tests', () {
    testWidgets('renders Day 55 title, concepts and GATT hierarchy', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day55LessonView(),
        ),
      );

      expect(find.text('Day 55: Bluetooth LE & GATT'), findsOneWidget);
      expect(find.text('BLE GAP & GATT Architecture'), findsOneWidget);
      expect(find.text('GATT Profile Structure'), findsOneWidget);
      expect(find.text('Central Scanner'), findsOneWidget);
      expect(find.text('Scanner idle'), findsOneWidget);
      expect(find.text('CardioPro Smart Sensor'), findsOneWidget);
    });

    testWidgets('toggling scan switches status to scanning and back', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day55LessonView(),
        ),
      );

      final scanBtn = find.byKey(const Key('toggle_scan_button'));
      expect(find.text('Start Scan'), findsOneWidget);

      await tester.tap(scanBtn);
      await tester.pump();

      expect(find.text('Stop Scan'), findsOneWidget);
      expect(find.text('Scanning for nearby peripherals...'), findsOneWidget);

      await tester.tap(scanBtn);
      await tester.pump();

      expect(find.text('Start Scan'), findsOneWidget);
      expect(find.text('Scanner idle'), findsOneWidget);
    });

    testWidgets('connects to CardioPro sensor, discovers GATT services and toggles notification stream', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day55LessonView(),
        ),
      );

      // Connect to CardioPro
      final connectBtn = find.byKey(const Key('connect_EC:2A:6F:89:12:44'));
      await tester.tap(connectBtn);
      await tester.pump();

      // Check connected state & MTU negotiation
      expect(find.text('CardioPro Smart Sensor'), findsWidgets);
      expect(find.textContaining('MTU: 247 bytes'), findsOneWidget);
      expect(find.text('GATT Services & Characteristic Explorer'), findsOneWidget);
      expect(find.text('Heart Rate Service'), findsOneWidget);
      expect(find.text('Heart Rate Measurement'), findsOneWidget);

      // Subscribe to Notify
      final notifyBtn = find.byKey(const Key('notify_toggle_button'));
      expect(find.text('Subscribe (Notify)'), findsOneWidget);
      await tester.tap(notifyBtn);
      await tester.pump();

      expect(find.text('Unsubscribe'), findsOneWidget);
      expect(find.textContaining('Raw GATT Packet:'), findsOneWidget);

      // Step periodic timer without leaking
      await tester.pump(const Duration(milliseconds: 1300));
      expect(find.textContaining('BPM'), findsWidgets);

      // Unsubscribe
      await tester.tap(notifyBtn);
      await tester.pump();
      expect(find.text('Subscribe (Notify)'), findsOneWidget);
      expect(find.text('Subscription Off'), findsOneWidget);

      // Disconnect
      final disconnectBtn = find.byKey(const Key('disconnect_button'));
      await tester.tap(disconnectBtn);
      await tester.pump();

      expect(find.text('Discovered Peripherals (Advertisements):'), findsOneWidget);
    });

    testWidgets('connects to SafeLock beacon and issues characteristic write command', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day55LessonView(),
        ),
      );

      // Connect to SafeLock
      final connectBtn = find.byKey(const Key('connect_AA:BB:CC:33:44:55'));
      await tester.tap(connectBtn);
      await tester.pump();

      expect(find.text('SafeLock Gateway Beacon'), findsWidgets);
      expect(find.text('Custom Lock Control'), findsOneWidget);

      // Find UNLOCK command button
      final unlockBtn = find.byKey(const Key('lock_unlock_btn'));
      await tester.tap(unlockBtn);
      await tester.pump();

      expect(find.textContaining('Sent UNLOCK (0x01) -> Characteristic 0xFFE1 ACK received'), findsOneWidget);

      // Disconnect
      final disconnectBtn = find.byKey(const Key('disconnect_button'));
      await tester.tap(disconnectBtn);
      await tester.pump();

      expect(find.text('Discovered Peripherals (Advertisements):'), findsOneWidget);
    });
  });
}
