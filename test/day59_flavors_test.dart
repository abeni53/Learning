import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day59_lesson.dart';

void main() {
  group('Day 59: Multi-Flavor & Environments Widget Tests', () {
    testWidgets('renders Day 59 title, concept banner and default Dev flavor', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day59LessonView(),
        ),
      );

      expect(find.text('Day 59: Multi-Flavor Configuration'), findsOneWidget);
      expect(find.text('Flavors & Build Variant Isolation'), findsOneWidget);
      expect(find.text('Store [DEV]'), findsOneWidget);
      expect(find.text('com.company.store.dev'), findsOneWidget);
      expect(find.text('https://dev-api.internal.company.io/v1'), findsOneWidget);
      expect(find.text('DEV'), findsWidgets);
    });

    testWidgets('switching to Staging updates config and bundle ID', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day59LessonView(),
        ),
      );

      // Select Staging
      await tester.tap(find.text('Staging'));
      await tester.pump();

      expect(find.text('Store [STAGING]'), findsOneWidget);
      expect(find.text('com.company.store.staging'), findsOneWidget);
      expect(find.text('https://staging-api.company.io/v1'), findsOneWidget);
      expect(find.text('STAGING'), findsWidgets);
    });

    testWidgets('switching to Production disables verbose logging and configures live payment', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day59LessonView(),
        ),
      );

      // Select Production
      await tester.tap(find.text('Production'));
      await tester.pump();

      expect(find.text('Store'), findsOneWidget);
      expect(find.text('com.company.store'), findsOneWidget);
      expect(find.text('https://api.company.com/v1'), findsOneWidget);
      expect(find.text('DISABLED (Secure)'), findsOneWidget);
      expect(find.text('Live Stripe / Apple Pay'), findsOneWidget);
    });

    testWidgets('testing API ping executes request and returns simulated headers', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day59LessonView(),
        ),
      );

      final pingBtn = find.byKey(const Key('test_api_button'));
      await tester.tap(pingBtn);
      await tester.pump();

      expect(find.textContaining('Connecting to https://dev-api.internal.company.io/v1/health...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 700));

      expect(find.textContaining('HTTP 200 OK'), findsOneWidget);
      expect(find.textContaining('[VERBOSE LOG] Host: https://dev-api.internal.company.io/v1'), findsOneWidget);
    });
  });
}
