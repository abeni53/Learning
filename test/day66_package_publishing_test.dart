import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day66_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day66LessonView());

  group('Day 66 · Package Publishing & OSS', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 66 · Package Publishing & OSS'), findsOneWidget);
      expect(find.textContaining('Publishing to pub.dev'), findsOneWidget);
      expect(find.textContaining('Semantic versioning'), findsOneWidget);
    });

    testWidgets('publish pipeline runs through steps', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // Start pipeline
      await tester.tap(find.byKey(const Key('run_pipeline')));
      await tester.pump(const Duration(milliseconds: 100));

      // First step should be active
      expect(find.text('pubspec.yaml Validation'), findsOneWidget);

      // Advance a couple of steps
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 900));

      // Reset
      await tester.tap(find.byKey(const Key('reset_pipeline')));
      await tester.pumpAndSettle();

      expect(find.text('Run'), findsOneWidget);
    });

    testWidgets('pub points simulator updates score', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // Base score
      expect(find.text('40'), findsOneWidget);
      expect(find.textContaining('Needs Work'), findsOneWidget);

      // Toggle doc comments switch
      await tester.tap(find.text('Doc comments on all public APIs'));
      await tester.pumpAndSettle();

      expect(find.text('60'), findsOneWidget);

      // Toggle analysis switch
      await tester.tap(find.text('Passes static analysis (zero warnings)'));
      await tester.pumpAndSettle();

      expect(find.text('90'), findsOneWidget);
    });

    testWidgets('contribution checklist tracks progress', (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      // Scroll to checklist
      await tester.scrollUntilVisible(
        find.text('Fork the repository'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Fork the repository'), findsOneWidget);
      expect(find.text('Write a clear PR description'), findsOneWidget);

      // Check a box
      await tester.tap(find.text('Fork the repository'));
      await tester.pumpAndSettle();

      // Progress bar should exist
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('production recipe shows pubspec template', (tester) async {
      tester.view.physicalSize = const Size(800, 3600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.scrollUntilVisible(
        find.textContaining('pubspec.yaml Template'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.textContaining('pubspec.yaml Template'), findsOneWidget);
      expect(find.textContaining('my_awesome_package'), findsOneWidget);
    });
  });
}
