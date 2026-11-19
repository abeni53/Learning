import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day60_lesson.dart';

void main() {
  group('Day 60: Performance Profiling & Release Hardening Tests', () {
    testWidgets('renders Day 60 title, concept banner and frame budget telemetry', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day60LessonView(),
        ),
      );

      expect(find.text('Day 60: Performance & Hardening'), findsOneWidget);
      expect(find.text('16.6ms Frame Budget & Release Hardening'), findsOneWidget);
      expect(find.text('Frame Timing Telemetry'), findsOneWidget);
      expect(find.text('SMOOTH 60/120 FPS'), findsOneWidget);
      expect(find.text('Total Frame Time'), findsOneWidget);
      expect(find.text('8.0 ms'), findsOneWidget);
    });

    testWidgets('injecting UI thread blocking workload triggers jank alert and dropped frames', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day60LessonView(),
        ),
      );

      final uiJankBtn = find.byKey(const Key('btn_workload_ui_blocking'));
      await tester.tap(uiJankBtn);
      await tester.pump();

      expect(find.text('JANK DETECTED'), findsOneWidget);
      expect(find.text('32.7 ms'), findsOneWidget);
      expect(find.text('~32 FPS'), findsOneWidget);
    });

    testWidgets('injecting Raster GPU jank updates raster thread latency', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day60LessonView(),
        ),
      );

      final rasterJankBtn = find.byKey(const Key('btn_workload_raster_jank'));
      await tester.tap(rasterJankBtn);
      await tester.pump();

      expect(find.text('JANK DETECTED'), findsOneWidget);
      expect(find.text('29.4 ms'), findsOneWidget);
    });

    testWidgets('resetting frame metrics returns to optimized 60+ FPS baseline', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day60LessonView(),
        ),
      );

      // Trigger jank first
      await tester.tap(find.byKey(const Key('btn_workload_ui_blocking')));
      await tester.pump();
      expect(find.text('JANK DETECTED'), findsOneWidget);

      // Tap reset
      final resetBtn = find.byKey(const Key('btn_reset_metrics'));
      await tester.tap(resetBtn);
      await tester.pump();

      expect(find.text('SMOOTH 60/120 FPS'), findsOneWidget);
      expect(find.text('8.0 ms'), findsOneWidget);
    });

    testWidgets('toggling hardening checklist updates check state', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day60LessonView(),
        ),
      );

      final firstCheckboxFinder = find.byType(Checkbox).first;
      await tester.tap(firstCheckboxFinder);
      await tester.pump();

      final checkboxWidget = tester.widget<Checkbox>(firstCheckboxFinder);
      expect(checkboxWidget.value, isFalse);
    });
  });
}
