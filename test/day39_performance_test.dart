import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day39_lesson.dart';

// Day 39 — each test proves one performance claim from the lesson.
// Run:  flutter test test/day39_performance_test.dart

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  setUp(BuildStats.reset);

  group('const skips rebuilds', () {
    testWidgets('a const child builds once; a non-const one every time', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const RebuildDemo()));
      expect(BuildStats.of('const'), 1);
      expect(BuildStats.of('non-const'), 1);

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('Tick'));
        await tester.pump();
      }

      expect(BuildStats.of('parent'), 6);
      expect(BuildStats.of('tick-display'), 6, reason: 'its input changed');
      expect(BuildStats.of('non-const'), 6, reason: 'rebuilt for nothing');
      expect(BuildStats.of('const'), 1, reason: 'identical instance, skipped');
    });
  });

  group('lazy lists', () {
    testWidgets('ListView.builder builds only the visible rows', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const ListBuildDemo()));

      expect(BuildStats.of('row'), greaterThan(0));
      expect(BuildStats.of('row'), lessThan(50));
    });

    testWidgets('a Column in a scroll view builds every row', (tester) async {
      await tester.pumpWidget(_host(const ListBuildDemo()));

      await tester.tap(find.text('Column in scroll view'));
      await tester.pump();

      expect(BuildStats.of('row'), listDemoRows);
    });
  });

  group('work in build()', () {
    testWidgets('inside build(), an unrelated rebuild repeats the sort', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const ExpensiveBuildDemo()));
      final initial = BuildStats.of('sort');

      await tester.tap(find.textContaining('Like'));
      await tester.pump();

      expect(BuildStats.of('sort'), initial + 1);
    });

    testWidgets('computed on change, an unrelated rebuild costs nothing', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const ExpensiveBuildDemo()));
      await tester.tap(find.byType(Switch));
      await tester.pump();
      final afterSwitch = BuildStats.of('sort');

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.textContaining('Like'));
        await tester.pump();
      }
      expect(BuildStats.of('sort'), afterSwitch);

      await tester.enterText(find.byType(TextField), '42');
      await tester.pump();
      expect(BuildStats.of('sort'), afterSwitch + 1, reason: 'query changed');
    });

    test('filterAndSort returns sorted matches', () {
      final results = filterAndSort('1999');

      expect(results, isNotEmpty);
      expect(results.every((p) => p.contains('1999')), isTrue);
      expect(results, orderedEquals([...results]..sort()));
    });
  });

  group('isolates', () {
    test('countPrimes is correct', () {
      expect(countPrimes(2), 0);
      expect(countPrimes(100), 25);
      expect(countPrimes(1000), 168);
    });

    test('compute() gives the same answer from another isolate', () async {
      expect(await compute(countPrimes, 1000), 168);
    });
  });

  group('repaint rainbow', () {
    testWidgets('the switch sets the global flag and dispose resets it', (
      tester,
    ) async {
      final originalColor = debugCurrentRepaintColor;
      await tester.pumpWidget(_host(const RepaintDemo()));

      await tester.tap(find.text('Show repaint rainbow'));
      await tester.pump();
      expect(debugRepaintRainbowEnabled, isTrue);

      // Leaving the screen must not leave the whole app flashing, nor the
      // rainbow's colour cursor advanced.
      await tester.pumpWidget(const SizedBox());
      expect(debugRepaintRainbowEnabled, isFalse);
      expect(debugCurrentRepaintColor, originalColor);
    });

    testWidgets('the boundary switch wraps only the gear', (tester) async {
      await tester.pumpWidget(_host(const RepaintDemo()));
      Finder boundaryAroundGear() => find.ancestor(
        of: find.byType(SpinningGear),
        matching: find.byType(RepaintBoundary),
      );
      final before = tester.widgetList(boundaryAroundGear()).length;

      await tester.tap(find.text('Wrap the gear in a RepaintBoundary'));
      await tester.pump();

      expect(tester.widgetList(boundaryAroundGear()).length, before + 1);
    });
  });

  testWidgets('the lesson renders without errors', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Day39LessonView()));
    // pump(), not pumpAndSettle(): the spinning gears never settle.
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Day 39: Performance'), findsOneWidget);
  });
}
