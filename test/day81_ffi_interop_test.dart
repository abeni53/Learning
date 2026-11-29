import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day81_lesson.dart';

void main() {
  Widget buildApp() => const MaterialApp(home: Day81LessonView());

  group('Day 81 · Dart FFI & Native Interop', () {
    testWidgets('renders title and concept card', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      expect(
        find.text('Day 81 · Dart FFI & Native Interop'),
        findsOneWidget,
      );
      expect(find.textContaining('Dart FFI & C/Rust Interop'), findsOneWidget);
    });

    testWidgets('FFI type mapper and interop advisor switch details', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Callbacks'));
      await tester.pumpAndSettle();
      expect(find.textContaining('NativeCallable'), findsOneWidget);

      await tester.tap(find.text('Type-Safe Plugin API'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Use Pigeon'), findsOneWidget);
    });
  });
}
