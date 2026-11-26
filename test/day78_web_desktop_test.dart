import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day78_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day78LessonView());

  group('Day 78 · Web & Desktop Adaptation', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 78 · Web & Desktop Adaptation'), findsOneWidget);
      expect(find.textContaining('Multi-Platform Flutter'), findsOneWidget);
    });

    testWidgets('breakpoint simulator and platform matrix work', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Width: 400px → Compact (Phone)'),
        findsOneWidget,
      );

      await tester.tap(find.text('Desktop'));
      await tester.pumpAndSettle();
      expect(find.textContaining('MSIX, DMG, Snap'), findsOneWidget);
    });
  });
}
