import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day87_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day87LessonView());

  group('Day 87 · Impeller & Shaders', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 87 · Impeller & Shaders'), findsOneWidget);
      expect(
        find.textContaining('Impeller & GPU Fragment Shaders'),
        findsOneWidget,
      );
    });

    testWidgets('shader pipeline and effect recipe chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Impeller vs Skia'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Metal/Vulkan pipelines'), findsOneWidget);

      await tester.tap(find.text('Water Ripple'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 texture sample per pixel'), findsOneWidget);
    });
  });
}
