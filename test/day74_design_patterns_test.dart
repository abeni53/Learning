import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day74_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day74LessonView());

  group('Day 74 · Design Patterns', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 74 · Design Patterns'), findsOneWidget);
      expect(find.textContaining('Flutter Design Patterns'), findsOneWidget);
    });

    testWidgets('pattern matcher and anti-pattern detector switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Strategy'));
      await tester.pumpAndSettle();
      expect(find.textContaining('AuthStrategy'), findsOneWidget);

      await tester.tap(find.text('setState Tsunami'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Notifier/Bloc'), findsWidgets);
    });
  });
}
