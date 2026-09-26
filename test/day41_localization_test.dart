import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:learning/l10n/app_localizations.dart';
import 'package:learning/screens/day41_lesson.dart';

// Day 41 — localization.
// Run:  flutter test test/day41_localization_test.dart

Map<String, dynamic> readArb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Iterable<String> messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@'));

void main() {
  // Unit tests call lookupAppLocalizations directly, without the Material
  // delegates that normally load each locale's date names.
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('am');
  });

  final en = lookupAppLocalizations(const Locale('en'));
  final am = lookupAppLocalizations(const Locale('am'));

  group('ARB files stay in sync', () {
    test('Amharic translates every English message, and nothing extra', () {
      expect(
        messageKeys(readArb('am')).toSet(),
        messageKeys(readArb('en')).toSet(),
      );
    });

    test('every English message has a description for translators', () {
      final template = readArb('en');
      for (final key in messageKeys(template)) {
        final meta = template['@$key'] as Map<String, dynamic>?;
        expect(meta?['description'], isNotEmpty, reason: key);
      }
    });

    test('translations keep every placeholder', () {
      final template = readArb('en');
      final amharic = readArb('am');
      for (final key in messageKeys(template)) {
        final placeholders =
            ((template['@$key'] as Map?)?['placeholders'] as Map?)?.keys ??
            const [];
        for (final name in placeholders) {
          // Simple use is {name}; plural/select use is {name, ...}.
          expect(
            amharic[key],
            anyOf(contains('{$name}'), contains('{$name,')),
            reason: '"$key" lost {$name} in Amharic',
          );
        }
      }
    });
  });

  group('plurals', () {
    test('English', () {
      expect(en.cartSummary(0), 'Your cart is empty');
      expect(en.cartSummary(1), '1 item in your cart');
      expect(en.cartSummary(5), '5 items in your cart');
    });

    test('Amharic', () {
      expect(am.cartSummary(0), 'ጋሪዎ ባዶ ነው');
      expect(am.cartSummary(1), 'በጋሪዎ ውስጥ 1 ዕቃ አለ');
      expect(am.cartSummary(5), 'በጋሪዎ ውስጥ 5 ዕቃዎች አሉ');
    });
  });

  group('select', () {
    test('each option, plus the fallback', () {
      expect(en.deliveryNote('pickup'), 'Pick up at the store');
      expect(en.deliveryNote('delivery'), 'Delivered to your door');
      expect(en.deliveryNote('anything-else'), 'Choose a delivery option');
      expect(am.deliveryNote('pickup'), 'ከሱቁ ይውሰዱ');
    });
  });

  group('placeholders and formats', () {
    test('names are inserted as-is', () {
      expect(en.greeting('Abenezer'), 'Hello, Abenezer!');
      expect(am.greeting('Abenezer'), 'ሰላም፣ Abenezer!');
    });

    test('money is formatted as Ethiopian birr', () {
      for (final l10n in [en, am]) {
        final total = l10n.cartTotal(1249.5);
        expect(total, contains('ETB'));
        expect(total, contains('1,249.50'));
      }
    });

    test('dates use each language\'s own month and weekday names', () {
      final date = DateTime(2026, 9, 26);

      expect(en.todayIs(date), 'Today is Saturday, September 26, 2026');
      expect(am.todayIs(date), allOf(startsWith('ዛሬ'), contains('2026')));
      expect(am.todayIs(date), isNot(contains('Saturday')));
    });
  });

  group('Day41LessonView', () {
    Future<void> pumpLesson(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Day41LessonView(now: DateTime(2026, 9, 26)),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> addItems(WidgetTester tester, int n) async {
      for (var i = 0; i < n; i++) {
        await tester.tap(find.byIcon(Icons.add));
        await tester.pump();
      }
    }

    testWidgets('starts in English and pluralises as items are added', (
      tester,
    ) async {
      await pumpLesson(tester);
      expect(find.text('Your cart is empty'), findsOneWidget);

      await addItems(tester, 2);

      expect(find.text('2 items in your cart'), findsOneWidget);
      expect(
        find.text('Today is Saturday, September 26, 2026'),
        findsOneWidget,
      );
    });

    testWidgets('switching to Amharic translates the card', (tester) async {
      await pumpLesson(tester);

      await tester.tap(find.text('አማርኛ'));
      await tester.pumpAndSettle();

      expect(find.text('ጋሪዎ ባዶ ነው'), findsOneWidget);
      expect(find.text('ከሱቅ መውሰድ'), findsOneWidget);
      // The lesson's own explanations stay in English.
      expect(find.text('Day 41: Localization'), findsOneWidget);
    });

    testWidgets('the cart and name survive a language switch', (tester) async {
      await pumpLesson(tester);
      await tester.enterText(find.byType(TextField), 'Abenezer');
      await addItems(tester, 3);

      await tester.tap(find.text('አማርኛ'));
      await tester.pumpAndSettle();

      // Same widget type in the same slot, so its State is kept (Day 36).
      expect(find.text('በጋሪዎ ውስጥ 3 ዕቃዎች አሉ'), findsOneWidget);
      expect(find.text('ሰላም፣ Abenezer!'), findsOneWidget);
    });
  });
}
