import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day85_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day85LessonView());

  group('Day 85 · App Startup & Bundle Size', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Day 85 · App Startup & Bundle Size'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Startup & Bundle Optimization'),
        findsOneWidget,
      );
    });

    testWidgets('bottleneck fixer and bundle size chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Heavy First Frame'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Impeller pre-compiled'), findsOneWidget);

      await tester.tap(find.text('Assets & Fonts (~20%)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Convert PNG → WebP'), findsOneWidget);
    });
  });
}
