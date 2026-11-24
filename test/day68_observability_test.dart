import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day68_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day68LessonView());

  group('Day 68 · Observability & Feature Flags', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Day 68 · Observability & Feature Flags'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Production Observability & Safe Rollouts'),
        findsOneWidget,
      );
    });

    testWidgets('emergency kill switch overrides rollout flag', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.textContaining('Flag enabled for 10% of sessions'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('kill_switch')));
      await tester.pumpAndSettle();

      expect(find.textContaining('KILL SWITCH ACTIVE'), findsOneWidget);
    });

    testWidgets('breadcrumb and fatal crash actions update telemetry', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('99.8% crash-free'), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_nav_crumb')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tapped Pay Now button'), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_nonfatal')));
      await tester.pumpAndSettle();
      expect(find.textContaining('TimeoutException'), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_fatal')));
      await tester.pumpAndSettle();
      expect(find.textContaining('StateError'), findsOneWidget);
      expect(find.text('98.6% crash-free'), findsOneWidget);
    });

    testWidgets('global error boundary recipe renders', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.scrollUntilVisible(
        find.textContaining('Global Error Boundary Recipe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        find.textContaining('Global Error Boundary Recipe'),
        findsOneWidget,
      );
      expect(
        find.textContaining('PlatformDispatcher.instance.onError'),
        findsOneWidget,
      );
    });
  });
}
