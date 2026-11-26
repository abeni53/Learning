import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day77_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day77LessonView());

  group('Day 77 · AI/ML in Flutter', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 77 · AI/ML in Flutter'), findsOneWidget);
      expect(find.textContaining('On-Device & Cloud AI/ML'), findsOneWidget);
    });

    testWidgets('on-device vs cloud decision chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Cloud Gemini API'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Powerful LLM'), findsOneWidget);
    });
  });
}
