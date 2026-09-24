import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day21_lesson.dart';

void main() {
  testWidgets('Day21LessonView Counter Widget Test', (WidgetTester tester) async {
    // 1. Build our widget and trigger a frame.
    // Because Day21LessonView needs a Scaffold/MaterialApp ancestor, we wrap it in a MaterialApp
    await tester.pumpWidget(const MaterialApp(home: Day21LessonView()));

    // 2. Verify that our counter starts at 0.
    // We search the entire screen for a Text widget displaying '0'.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // 3. Tap the '+' icon and trigger a frame.
    // We can find the button using the specific Key we gave it in the UI!
    await tester.tap(find.byKey(const Key('incrementButton')));
    
    // We MUST call pump() to tell Flutter to redraw the screen after the tap
    await tester.pump();

    // 4. Verify that our counter has incremented to 1 on the screen.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
