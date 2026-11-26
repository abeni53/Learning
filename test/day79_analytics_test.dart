import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day79_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day79LessonView());

  group('Day 79 · Analytics & A/B Testing', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 79 · Analytics & A/B Testing'), findsOneWidget);
      expect(
        find.textContaining('Product Analytics & Experimentation'),
        findsOneWidget,
      );
      expect(find.text('App Open'), findsOneWidget);
    });

    testWidgets('A/B test result analyzer switches variants', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Variant B (Orange)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('98.2%'), findsOneWidget);
      expect(find.textContaining('Winner'), findsOneWidget);
    });
  });
}
