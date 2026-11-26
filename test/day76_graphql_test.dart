import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day76_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day76LessonView());

  group('Day 76 · GraphQL & Subscriptions', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 76 · GraphQL & Subscriptions'), findsOneWidget);
      expect(find.textContaining('GraphQL in Flutter'), findsOneWidget);
    });

    testWidgets('REST vs GraphQL comparison switches descriptions', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Real-time'));
      await tester.pumpAndSettle();
      expect(find.textContaining('subscription { onMessage'), findsOneWidget);
    });
  });
}
