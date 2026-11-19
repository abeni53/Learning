import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day52_lesson.dart';

void main() {
  group('Day 52: Platform Channels & Native Interop Widget Tests', () {
    testWidgets('renders Day 52 lesson and native invocation actions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day52LessonView(),
        ),
      );

      expect(find.text('Day 52: Platform Channels & Native Interop'), findsOneWidget);
      expect(find.text('Native Method Invocations'), findsOneWidget);
      expect(find.text('Read Native Battery'), findsOneWidget);
      expect(find.text('Read Device Info'), findsOneWidget);
      expect(find.text('Native Battery Level'), findsOneWidget);
    });

    testWidgets('invoking battery method updates battery level to 84%', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day52LessonView(),
        ),
      );

      // Tap Read Native Battery
      await tester.tap(find.text('Read Native Battery'));
      await tester.pump();

      // Settle simulated IPC latency
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('84%'), findsOneWidget);
      expect(find.textContaining('getBatteryLevel'), findsOneWidget);
    });
  });
}
