import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

// =====================================================================
// DAY 41: LOCALIZATION (l10n) — English & አማርኛ
// ---------------------------------------------------------------------
// Hard-coded strings lock an app to one language. Flutter's official
// setup keeps every user-facing string in .arb files and GENERATES a
// type-safe Dart class from them:
//
//   l10n.yaml                     where the files live
//   lib/l10n/app_en.arb           the template: English + descriptions
//   lib/l10n/app_am.arb           Amharic translations
//   lib/l10n/app_localizations*   generated — never edit by hand
//
// Then in any widget:   AppLocalizations.of(context).greeting(name)
//
// A typo in a key is a compile error, not a blank label in production.
// Plurals, dates, numbers and currency are formatted per locale.
//
// Tests: test/day41_localization_test.dart
// =====================================================================

const _pricePerItem = 249.99;

class Day41LessonView extends StatefulWidget {
  const Day41LessonView({super.key, this.now});

  /// Injected by tests so the date is predictable.
  final DateTime? now;

  @override
  State<Day41LessonView> createState() => _Day41LessonViewState();
}

class _Day41LessonViewState extends State<Day41LessonView> {
  Locale _locale = const Locale('en');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.translate, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 41: Localization'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 41 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          _Section(
            title: '1. One screen, two languages',
            subtitle:
                'Everything inside this card comes from the .arb files. '
                'Switch language, change the count, pick a delivery option.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<Locale>(
                  segments: const [
                    ButtonSegment(value: Locale('en'), label: Text('English')),
                    ButtonSegment(value: Locale('am'), label: Text('አማርኛ')),
                  ],
                  selected: {_locale},
                  onSelectionChanged: (s) => setState(() => _locale = s.first),
                ),
                const SizedBox(height: 12),
                // A real app sets `locale:` on MaterialApp. Overriding here keeps
                // the rest of the course in English while this card switches.
                Localizations.override(
                  context: context,
                  locale: _locale,
                  child: LocalizedShopCard(today: widget.now ?? DateTime.now()),
                ),
                const SizedBox(height: 10),
                const Text(
                  'The Amharic was written by an AI. You speak it — if '
                  'anything sounds unnatural, fix it in lib/l10n/app_am.arb '
                  'and hot restart. That is exactly how translators work on '
                  'real teams.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          const _Section(
            title: '2. The template file (app_en.arb)',
            subtitle:
                'Each message has a key, the text, and metadata for translators',
            child: _Code('''
"greeting": "Hello, {name}!",
"@greeting": {
  "description": "Personal welcome at the top of the card.",
  "placeholders": {
    "name": { "type": "String", "example": "Abenezer" }
  }
},

"cartSummary": "{count, plural,
  =0{Your cart is empty}
  =1{1 item in your cart}
  other{{count} items in your cart}}",

"cartTotal": "Total: {amount}",
"@cartTotal": {
  "placeholders": {
    "amount": {
      "type": "double",
      "format": "currency",
      "optionalParameters": { "name": "ETB", "decimalDigits": 2 }
    }
  }
}'''),
          ),

          const _Section(
            title: '3. Wiring it up',
            subtitle: 'Four steps, done once per app',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Step(
                  '1',
                  'pubspec.yaml',
                  'Add flutter_localizations (from the SDK) and intl, and set '
                      '`generate: true` under `flutter:`.',
                ),
                _Step(
                  '2',
                  'l10n.yaml',
                  'Points at lib/l10n and names app_en.arb as the template.',
                ),
                _Step(
                  '3',
                  'MaterialApp',
                  'Register the generated delegates so every screen can use '
                      'them — including Material\'s own date pickers and '
                      'tooltips.',
                ),
                _Code('''
MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  // Omit `locale` to follow the phone's language setting.
)'''),
                SizedBox(height: 10),
                _Step(
                  '4',
                  'Use it',
                  'Code regenerates on every build, or run `flutter gen-l10n`.',
                ),
                _Code('''
final l10n = AppLocalizations.of(context);
Text(l10n.cartSummary(count));   // plural picked for the locale
Text(l10n.cartTotal(count * price));'''),
              ],
            ),
          ),

          const _Section(
            title: '4. More than swapping words',
            subtitle: 'What separates a real localization from a translation',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Point(
                  'Never build sentences by concatenation',
                  '"You have " + n + " items" cannot be translated: word '
                      'order and plural rules differ by language. Put the whole '
                      'sentence in the .arb file with placeholders.',
                ),
                _Point(
                  'Plural rules are not "1 vs many"',
                  'English has one/other. Arabic has six plural forms. ICU '
                      'plural syntax lets each language define its own.',
                ),
                _Point(
                  'Dates and numbers are part of the language',
                  '26/09/2026 vs 09/26/2026, 1,249.95 vs 1.249,95. Always '
                      'format through the locale, never by hand.',
                ),
                _Point(
                  'Right-to-left languages',
                  'Arabic and Hebrew flip the whole layout. Use '
                      'EdgeInsetsDirectional and AlignmentDirectional (start/end '
                      'instead of left/right) and Flutter mirrors it for you.',
                ),
                _Point(
                  'Text length varies',
                  'German runs ~30% longer than English. Test layouts with '
                      'your longest language, not your own.',
                ),
                _Point(
                  'Fonts must cover the script',
                  'Ge\'ez script needs a font with Ethiopic glyphs. Most phones '
                      'have one; if you ever see empty boxes, bundle Noto Sans '
                      'Ethiopic.',
                ),
              ],
            ),
          ),

          const _Section(
            title: '5. Interview questions',
            subtitle: 'Try answering out loud before you open each one',
            child: Column(
              children: [
                _QA(
                  'How do you localize a Flutter app?',
                  'Add flutter_localizations and intl, enable generate: true, '
                      'and keep strings in .arb files with an English template. '
                      'gen-l10n produces an AppLocalizations class; register '
                      'its delegates and supportedLocales on MaterialApp and '
                      'read strings with AppLocalizations.of(context).',
                ),
                _QA(
                  'How do you handle plurals?',
                  'ICU message syntax inside the .arb string, e.g. {count, '
                      'plural, =0{…} =1{…} other{…}}. Each translation defines '
                      'the forms its own language needs.',
                ),
                _QA(
                  'Why not just use a Map<String, String> of translations?',
                  'No compile-time safety, no plural or gender rules, no locale '
                      'formatting of dates and numbers, and no tooling support '
                      'for translators. The generated class gives all of those.',
                ),
                _QA(
                  'How do you support right-to-left languages?',
                  'Add the locale to supportedLocales; Flutter sets '
                      'Directionality automatically. Use directional variants '
                      '(EdgeInsetsDirectional, start/end) so the layout '
                      'mirrors instead of breaking.',
                ),
                _QA(
                  'How does the app choose a language?',
                  'By default MaterialApp matches the device\'s preferred '
                      'locales against supportedLocales and falls back to the '
                      'first one. To let users choose, store their choice and '
                      'pass it to MaterialApp.locale.',
                ),
              ],
            ),
          ),

          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ Common mistakes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text('• Hard-coding strings "for now" — there is no later.'),
                  Text(
                    '• Concatenating translated fragments instead of using '
                    'placeholders.',
                  ),
                  Text(
                    '• Editing the generated app_localizations*.dart files. '
                    'They are overwritten on the next build.',
                  ),
                  Text(
                    '• Leaving out "description" metadata, so translators guess '
                    'what "Save" or "Close" refers to.',
                  ),
                  Text(
                    '• Forgetting to register the delegates on MaterialApp — '
                    'AppLocalizations.of(context) then fails at runtime.',
                  ),
                  Text(
                    '• Using EdgeInsets.only(left:) everywhere, which breaks in '
                    'right-to-left languages.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every string here comes from AppLocalizations — none are hard-coded.
class LocalizedShopCard extends StatefulWidget {
  const LocalizedShopCard({super.key, required this.today});

  final DateTime today;

  @override
  State<LocalizedShopCard> createState() => _LocalizedShopCardState();
}

class _LocalizedShopCardState extends State<LocalizedShopCard> {
  String _name = '';
  int _count = 0;
  String? _delivery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.teal.withAlpha(25),
        border: Border.all(color: Colors.teal.withAlpha(90)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${l10n.languageLabel}: ${locale.languageCode}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              labelText: l10n.yourName,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => setState(() => _name = value.trim()),
          ),
          if (_name.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.greeting(_name),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: l10n.removeItem,
                onPressed: _count == 0 ? null : () => setState(() => _count--),
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.addItem,
                onPressed: () => setState(() => _count++),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.cartSummary(_count))),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.cartTotal(_count * _pricePerItem),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.pickup),
                selected: _delivery == 'pickup',
                onSelected: (_) => setState(() => _delivery = 'pickup'),
              ),
              ChoiceChip(
                label: Text(l10n.delivery),
                selected: _delivery == 'delivery',
                onSelected: (_) => setState(() => _delivery = 'delivery'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.deliveryNote(_delivery ?? 'none')),
          const Divider(height: 24),
          Text(
            l10n.todayIs(widget.today),
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Presentational helpers
// ---------------------------------------------------------------------

class _Step extends StatelessWidget {
  const _Step(this.number, this.title, this.body);

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 11,
            child: Text(number, style: const TextStyle(fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(body, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(body, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class _QA extends StatelessWidget {
  const _QA(this.question, this.answer);

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      title: Text(question, style: const TextStyle(fontSize: 14)),
      children: [Text(answer, style: const TextStyle(fontSize: 13))],
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.source);

  final String source;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(120),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          source,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.45,
            color: Color(0xFFB9E4FF),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}
