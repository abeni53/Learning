import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day56_lesson.dart';

void main() {
  group('Day 56: Deferred Components & Dynamic Feature Modules Tests', () {
    testWidgets('renders Day 56 title, concept banner and bundle impact analysis', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day56LessonView(),
        ),
      );

      expect(find.text('Day 56: Deferred Components'), findsOneWidget);
      expect(find.text('AOT Code Splitting & Dynamic Modules'), findsOneWidget);
      expect(find.text('Bundle Size Impact Analysis'), findsOneWidget);
      expect(find.text('Dynamic Module Catalog'), findsOneWidget);
      expect(find.text('AR 3D Model Explorer'), findsOneWidget);
      expect(find.text('Vector PDF Report Generator'), findsOneWidget);
      expect(find.text('On-Device OCR & Barcode ML'), findsOneWidget);
    });

    testWidgets('switching selected module updates the active control panel', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day56LessonView(),
        ),
      );

      // Initially AR module selected
      expect(find.text('AR 3D Model Explorer Control Panel'), findsOneWidget);

      // Tap on PDF module card
      final pdfCard = find.byKey(const Key('module_card_pdf_engine'));
      await tester.tap(pdfCard);
      await tester.pump();

      expect(find.text('Vector PDF Report Generator Control Panel'), findsOneWidget);
      expect(find.text('Download & Mount 3.1 MB Module'), findsOneWidget);
    });

    testWidgets('downloads, mounts and unmounts deferred module cleanly', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day56LessonView(),
        ),
      );

      // Download AR module
      final downloadBtn = find.byKey(const Key('load_module_button'));
      expect(downloadBtn, findsOneWidget);
      await tester.tap(downloadBtn);
      await tester.pump();

      // Step timers through download (10 intervals of 100ms)
      for (int i = 0; i < 11; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }

      // Verify mounted state
      expect(find.text('Module Successfully Mounted & Linked!'), findsOneWidget);
      expect(find.text('Mounted'), findsOneWidget);

      // Reset / unmount
      final uninstallBtn = find.byKey(const Key('uninstall_module_button'));
      await tester.tap(uninstallBtn);
      await tester.pump();

      expect(find.text('Download & Mount 6.4 MB Module'), findsOneWidget);
    });

    testWidgets('simulates network failure and recovers via retry', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day56LessonView(),
        ),
      );

      // Enable error simulation
      final errorCheckbox = find.byKey(const Key('sim_error_checkbox'));
      await tester.tap(errorCheckbox);
      await tester.pump();

      // Start download
      final downloadBtn = find.byKey(const Key('load_module_button'));
      await tester.tap(downloadBtn);
      await tester.pump();

      // Step timers until failure happens around 50%
      for (int i = 0; i < 7; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }

      // Assert error view
      expect(find.text('Deferred Loading Failed (Network Timeout)'), findsOneWidget);
      expect(find.text('Retry Download'), findsOneWidget);

      // Retry download (error checkbox will be automatically cleared)
      final retryBtn = find.byKey(const Key('retry_load_button'));
      await tester.tap(retryBtn);
      await tester.pump();

      // Step through full download
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }

      expect(find.text('Module Successfully Mounted & Linked!'), findsOneWidget);
    });
  });
}
