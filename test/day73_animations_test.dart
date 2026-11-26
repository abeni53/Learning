import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day73_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day73LessonView());

  group('Day 73 · Advanced Animations', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 73 · Advanced Animations'), findsOneWidget);
      expect(find.textContaining('Flutter Motion Design'), findsOneWidget);
    });

    testWidgets('curve visualizer and animation type tree update descriptions', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('elasticOut'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Overshoots target'), findsOneWidget);

      await tester.tap(find.text('Explicit'));
      await tester.pumpAndSettle();
      expect(find.textContaining('AnimationController + Tween'), findsOneWidget);
    });
  });
}
