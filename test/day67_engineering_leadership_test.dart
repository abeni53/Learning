import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day67_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day67LessonView());

  group('Day 67 · Engineering Leadership', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 67 · Engineering Leadership'), findsOneWidget);
      expect(
        find.textContaining('Staff/Senior Engineering Habits'),
        findsOneWidget,
      );
    });

    testWidgets('PR review simulator switches scenarios and tones', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.textContaining('PR #412'), findsOneWidget);

      await tester.tap(find.byKey(const Key('tone_blunt')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Unhelpful / Demotivating'), findsOneWidget);

      await tester.tap(find.byKey(const Key('tone_senior')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Actionable & Respectful'), findsOneWidget);

      await tester.tap(find.text('PR #2'));
      await tester.pumpAndSettle();
      expect(find.textContaining('PR #418'), findsOneWidget);
    });

    testWidgets('tech debt triage updates quadrant', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.scrollUntilVisible(
        find.text('Debt 2: High'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Debt 2: High'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Quick Win'), findsOneWidget);
    });

    testWidgets('RFC checklist and cheat sheet render', (tester) async {
      tester.view.physicalSize = const Size(800, 3400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.scrollUntilVisible(
        find.text('Problem statement & measurable goal'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Problem statement & measurable goal'));
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.scrollUntilVisible(
        find.textContaining('Conventional Comments Cheat Sheet'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.textContaining('Conventional Comments Cheat Sheet'),
        findsOneWidget,
      );
    });
  });
}
