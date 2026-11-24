import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day70_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day70LessonView());

  group('Day 70 · Capstone & Career Launchpad', () {
    testWidgets('renders title and capstone summary', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Day 70 · Capstone & Career Launchpad'), findsOneWidget);
      expect(find.textContaining('70-Day Senior Flutter Capstone'),
          findsOneWidget);
    });

    testWidgets('resume bullet transformer upgrades bullet with metrics',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.textContaining('Generic Bullet'), findsOneWidget);

      await tester.tap(find.byKey(const Key('transform_bullet_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Senior Impact Bullet'), findsOneWidget);
      expect(find.textContaining('94% of raster jank'), findsOneWidget);

      await tester.tap(find.text('Architecture & CI/CD'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Generic Bullet'), findsOneWidget);
    });

    testWidgets('career launch checklist updates percentage and renders XYZ',
        (tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('0%'), findsOneWidget);

      await tester.tap(
        find.text('GitHub README includes architecture diagram & GIFs'),
      );
      await tester.pumpAndSettle();

      expect(find.text('20%'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.textContaining('Google XYZ Resume Formula'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Google XYZ Resume Formula'), findsOneWidget);
    });
  });
}
