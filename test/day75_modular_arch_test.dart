import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day75_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day75LessonView());

  group('Day 75 · Modular Architecture', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 75 · Modular Architecture'), findsOneWidget);
      expect(
        find.textContaining('Mono-Repo & Feature Modules'),
        findsOneWidget,
      );
    });

    testWidgets('module dependency mapper switches module details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('core'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Depends on: nothing'), findsOneWidget);
    });
  });
}
