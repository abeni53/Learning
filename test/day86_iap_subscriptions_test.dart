import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day86_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day86LessonView());

  group('Day 86 · In-App Purchases', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 86 · In-App Purchases'), findsOneWidget);
      expect(
        find.textContaining('In-App Purchases & Subscriptions'),
        findsOneWidget,
      );
    });

    testWidgets('product simulator and store compliance chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Subscription'));
      await tester.pumpAndSettle();
      expect(find.textContaining('RTDN webhooks'), findsOneWidget);

      await tester.tap(find.text('Google Play Billing'));
      await tester.pumpAndSettle();
      expect(find.textContaining('within 3 days'), findsOneWidget);
    });
  });
}
