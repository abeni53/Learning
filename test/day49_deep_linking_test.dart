import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day49_lesson.dart';

void main() {
  group('Day 49: Deep Linking & URL Routing Widget Tests', () {
    testWidgets('renders Day 49 lesson and default parsed deep link', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day49LessonView(),
        ),
      );

      expect(find.text('Day 49: Deep Linking'), findsOneWidget);
      expect(find.text('Simulate Incoming Deep Link URL'), findsOneWidget);
      expect(find.text('Product Details Screen (ID: 104)'), findsOneWidget);
      expect(find.text('Extracted Path: /products/104'), findsOneWidget);
      expect(find.text('FLASH50'), findsOneWidget);
    });

    testWidgets('tapping Cart preset routes to Cart & Checkout', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day49LessonView(),
        ),
      );

      // Tap Cart Screen preset
      await tester.tap(find.text('Cart Screen'));
      await tester.pumpAndSettle();

      expect(find.text('Shopping Cart & Checkout'), findsOneWidget);
      expect(find.text('checkout'), findsOneWidget);
      expect(find.text('true'), findsOneWidget);
    });
  });
}
