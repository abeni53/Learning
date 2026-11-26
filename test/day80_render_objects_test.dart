import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day80_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day80LessonView());

  group('Day 80 · Custom RenderObjects', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 80 · Custom RenderObjects'), findsOneWidget);
      expect(
        find.textContaining('Layout Protocol & RenderObjects'),
        findsOneWidget,
      );
    });

    testWidgets('BoxConstraints simulator and lifecycle chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Unbounded (∞)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('double.infinity'), findsOneWidget);

      await tester.tap(find.text('performLayout'));
      await tester.pumpAndSettle();
      expect(find.textContaining('constraints.constrain'), findsWidgets);
    });
  });
}
