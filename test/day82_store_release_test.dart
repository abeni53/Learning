import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day82_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day82LessonView());

  group('Day 82 · Store Release & Fastlane', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Day 82 · Store Release & Fastlane'),
        findsOneWidget,
      );
      expect(find.textContaining('Store Release Automation'), findsOneWidget);
    });

    testWidgets('release track and code signing chips switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Staged 10%'));
      await tester.pumpAndSettle();
      expect(find.textContaining('99.5%'), findsOneWidget);

      await tester.tap(find.text('iOS (.ipa + Match)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('fastlane match'), findsWidgets);
    });
  });
}
