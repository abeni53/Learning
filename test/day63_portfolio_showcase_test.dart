import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day63_lesson.dart';

void main() {
  group('Day 63: GitHub Portfolio & Architecture Showcase Widget Tests', () {
    testWidgets('renders Day 63 title, review score and architecture layers', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day63LessonView(),
        ),
      );

      expect(find.text('Day 63: Portfolio & Architecture'), findsOneWidget);
      expect(find.text('Recruiter-Ready GitHub Polish'), findsOneWidget);
      expect(find.text('Repository Review Score'), findsOneWidget);
      expect(find.text('100 / 100 PTS'), findsOneWidget);
      expect(find.text('Presentation Layer (Widgets & Notifiers)'), findsOneWidget);
      expect(find.text('Domain Layer (Pure Dart Entities & Use Cases)'), findsOneWidget);
      expect(find.text('Data Layer (Repositories, DTOs & Sources)'), findsOneWidget);
    });

    testWidgets('toggling checklist items decreases repository review score', (tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day63LessonView(),
        ),
      );

      expect(find.text('100 / 100 PTS'), findsOneWidget);

      // Untick first checkbox
      final firstCheckbox = find.byType(Checkbox).first;
      await tester.tap(firstCheckbox);
      await tester.pump();

      expect(find.text('86 / 100 PTS'), findsOneWidget);
    });

    testWidgets('switching ADR choice chips updates displayed rationale', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Day63LessonView(),
        ),
      );

      // Initially State Management is selected
      expect(find.text('Chosen: Riverpod 2.x'), findsOneWidget);
      expect(find.text('Alternative Evaluated: Provider / Vanilla StatefulWidget'), findsOneWidget);

      // Switch to Local Persistence
      await tester.tap(find.text('Local Persistence'));
      await tester.pump();

      expect(find.text('Chosen: Hive KV Box'), findsOneWidget);
      expect(find.text('Alternative Evaluated: SharedPreferences'), findsOneWidget);
      expect(find.textContaining('Sub-millisecond binary serialization'), findsOneWidget);

      // Switch to Network Client
      await tester.tap(find.text('Network Client'));
      await tester.pump();

      expect(find.text('Chosen: Dio + Interceptors'), findsOneWidget);
      expect(find.text('Alternative Evaluated: package:http'), findsOneWidget);
    });
  });
}
