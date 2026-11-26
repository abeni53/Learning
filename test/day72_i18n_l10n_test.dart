import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day72_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day72LessonView());

  group('Day 72 · Internationalization & l10n', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Day 72 · Internationalization & l10n'),
        findsOneWidget,
      );
      expect(find.textContaining('Flutter i18n & l10n'), findsOneWidget);
    });

    testWidgets('locale switcher and plural engine update output', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(find.text('Welcome back, Abenezer!'), findsOneWidget);

      await tester.tap(find.text('Amharic (am)'));
      await tester.pumpAndSettle();
      expect(find.text('እንኳን ደህና መጡ፣ አቤኔዘር!'), findsOneWidget);

      await tester.tap(find.text('English (en)'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('inc_count')));
      await tester.pumpAndSettle();
      expect(find.text('Result: 2 new messages'), findsOneWidget);

      await tester.tap(find.byKey(const Key('dec_count')));
      await tester.tap(find.byKey(const Key('dec_count')));
      await tester.pumpAndSettle();
      expect(find.text('Result: No new messages'), findsOneWidget);
    });
  });
}
