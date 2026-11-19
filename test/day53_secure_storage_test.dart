import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/screens/day53_lesson.dart';

void main() {
  group('Day 53: Secure Storage & Encryption Widget Tests', () {
    testWidgets('renders Day 53 lesson with locked vault ciphertext', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day53LessonView(),
        ),
      );

      expect(find.text('Day 53: Secure Storage & Encryption'), findsOneWidget);
      expect(find.text('Hardware Enclave vs SharedPreferences'), findsOneWidget);
      expect(find.text('Vault Status: LOCKED (AES-256)'), findsOneWidget);
      expect(find.textContaining('enc_aes256_'), findsWidgets);
    });

    testWidgets('tapping decrypt reveals plaintext tokens in memory', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Day53LessonView(),
        ),
      );

      // Tap Decrypt button
      await tester.tap(find.text('Decrypt with Hardware Key'));
      await tester.pumpAndSettle();

      expect(find.text('Vault Status: UNLOCKED'), findsOneWidget);
      expect(find.textContaining('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'), findsOneWidget);
    });
  });
}
