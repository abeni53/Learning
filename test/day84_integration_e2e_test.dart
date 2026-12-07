import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day84_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day84LessonView());

  group('Day 84 · Integration & Patrol E2E', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Day 84 · Integration & Patrol E2E'),
        findsOneWidget,
      );
      expect(
        find.textContaining('End-to-End & Patrol Testing'),
        findsOneWidget,
      );
    });

    testWidgets('testing pyramid and flakiness chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('E2E / Patrol (10%)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Real device'), findsOneWidget);

      await tester.tap(find.text('Native Dialogs'));
      await tester.pumpAndSettle();
      expect(find.textContaining('grantPermissionWhenInUse'), findsWidgets);
    });
  });
}
