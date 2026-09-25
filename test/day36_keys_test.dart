import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day36_lesson.dart';

// Day 36 — each test proves one claim the lesson makes.
// Run:  flutter test test/day36_keys_test.dart

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

Finder _tileIn(String columnKey, String label) => find.ancestor(
  of: find.descendant(
    of: find.byKey(Key(columnKey)),
    matching: find.text(label),
  ),
  matching: find.byType(CounterTile),
);

String _tapsOn(WidgetTester tester, String columnKey, String label) {
  final count = find.descendant(
    of: _tileIn(columnKey, label),
    matching: find.byWidgetPredicate(
      (w) => w is Text && int.tryParse(w.data ?? '') != null,
    ),
  );
  return tester.widget<Text>(count).data!;
}

Future<void> _tapTile(
  WidgetTester tester,
  String column,
  String label,
  int n,
) async {
  for (var i = 0; i < n; i++) {
    await tester.tap(_tileIn(column, label));
  }
  await tester.pump();
}

void main() {
  group('Widgets are rebuilt, Elements and State survive', () {
    testWidgets('parent setState creates a new widget but keeps the State', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const ElementProbeDemo()));

      final widgetBefore = tester.widget(find.byType(ElementProbe));
      final stateBefore = tester.state(find.byType(ElementProbe));

      await tester.tap(find.text('setState() in parent'));
      await tester.pump();

      expect(
        identical(tester.widget(find.byType(ElementProbe)), widgetBefore),
        isFalse,
        reason: 'the parent built a brand-new ElementProbe widget',
      );
      expect(
        identical(tester.state(find.byType(ElementProbe)), stateBefore),
        isTrue,
        reason: 'same type and key, so the Element and State were reused',
      );
    });

    testWidgets('State keeps its data across a parent rebuild', (tester) async {
      await tester.pumpWidget(_host(const ElementProbeDemo()));

      await tester.tap(find.byType(ElementProbe));
      await tester.tap(find.byType(ElementProbe));
      await tester.tap(find.text('setState() in parent'));
      await tester.pump();

      expect(
        tester.state<ElementProbeState>(find.byType(ElementProbe)).taps,
        2,
      );
    });

    testWidgets('a new key discards the old State', (tester) async {
      await tester.pumpWidget(_host(const ElementProbeDemo()));
      await tester.tap(find.byType(ElementProbe));
      final stateBefore = tester.state(find.byType(ElementProbe));

      await tester.tap(find.text('Give it a new key'));
      await tester.pump();

      final stateAfter = tester.state<ElementProbeState>(
        find.byType(ElementProbe),
      );
      expect(identical(stateAfter, stateBefore), isFalse);
      expect(stateAfter.taps, 0);
    });
  });

  group('Keys in lists', () {
    testWidgets(
      'without keys, State stays in its slot and lands on the wrong item',
      (tester) async {
        await tester.pumpWidget(_host(const KeyComparisonDemo()));
        await _tapTile(tester, 'column-unkeyed', 'Apple', 3);

        await tester.tap(find.text('Remove first'));
        await tester.pump();

        // Apple is gone, yet its 3 taps are now shown next to Banana.
        expect(
          find.descendant(
            of: find.byKey(const Key('column-unkeyed')),
            matching: find.text('Apple'),
          ),
          findsNothing,
        );
        expect(_tapsOn(tester, 'column-unkeyed', 'Banana'), '3');
      },
    );

    testWidgets('with ValueKey(item.id), State follows its item', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const KeyComparisonDemo()));
      await _tapTile(tester, 'column-keyed', 'Apple', 3);
      await _tapTile(tester, 'column-keyed', 'Banana', 1);

      await tester.tap(find.text('Remove first'));
      await tester.pump();

      expect(_tapsOn(tester, 'column-keyed', 'Banana'), '1');
    });

    testWidgets('keyed State survives a reorder', (tester) async {
      await tester.pumpWidget(_host(const KeyComparisonDemo()));
      await _tapTile(tester, 'column-keyed', 'Apple', 2);

      await tester.tap(find.text('Swap first two'));
      await tester.pump();

      expect(_tapsOn(tester, 'column-keyed', 'Apple'), '2');
      expect(_tapsOn(tester, 'column-keyed', 'Banana'), '0');
    });

    testWidgets('changing a parent key resets every tile', (tester) async {
      await tester.pumpWidget(_host(const KeyComparisonDemo()));
      await _tapTile(tester, 'column-keyed', 'Apple', 2);
      await _tapTile(tester, 'column-unkeyed', 'Cherry', 4);

      await tester.tap(find.text('Reset'));
      await tester.pump();

      expect(_tapsOn(tester, 'column-keyed', 'Apple'), '0');
      expect(_tapsOn(tester, 'column-unkeyed', 'Cherry'), '0');
    });
  });

  group('BuildContext position', () {
    testWidgets('only a context below the Scaffold can find it', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: Day36LessonView()));

      final label = find.text('Builder context');
      await tester.scrollUntilVisible(
        label,
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('no Scaffold found'), findsOneWidget);
      expect(find.text('Scaffold found'), findsOneWidget);
    });

    testWidgets('the Builder context opens the drawer', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: Day36LessonView()));

      final button = find.text('Open drawer with Builder context');
      await tester.scrollUntilVisible(
        button,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      // scrollUntilVisible stops once the widget is built, which can still be
      // just below the viewport; ensureVisible brings it fully on screen.
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.text('Opened with the right BuildContext'), findsOneWidget);
    });
  });
}
