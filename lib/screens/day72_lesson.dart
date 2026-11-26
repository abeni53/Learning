import 'package:flutter/material.dart';

class Day72LessonView extends StatefulWidget {
  const Day72LessonView({super.key});
  @override
  State<Day72LessonView> createState() => _Day72LessonViewState();
}

class _Day72LessonViewState extends State<Day72LessonView> {
  int _selectedLocale = 0;
  int _messageCount = 1;

  static const _locales = <Map<String, String>>[
    {'label': 'English (en)', 'greeting': 'Welcome back, Abenezer!', 'messages': '{count} new message(s)', 'zero': 'No new messages', 'one': '1 new message', 'other': '{n} new messages'},
    {'label': 'Amharic (am)', 'greeting': 'እንኳን ደህና መጡ፣ አቤኔዘር!', 'messages': '{count} አዲስ መልእክት(ቶች)', 'zero': 'አዲስ መልእክቶች የሉም', 'one': '1 አዲስ መልእክት', 'other': '{n} አዲስ መልእክቶች'},
    {'label': 'Arabic (ar)', 'greeting': 'مرحبًا بعودتك يا أبينيزر!', 'messages': '{count} رسالة جديدة', 'zero': 'لا رسائل جديدة', 'one': 'رسالة جديدة واحدة', 'other': '{n} رسائل جديدة'},
  ];

  String _pluralized(Map<String, String> locale) {
    if (_messageCount == 0) return locale['zero']!;
    if (_messageCount == 1) return locale['one']!;
    return locale['other']!.replaceAll('{n}', '$_messageCount');
  }

  @override
  Widget build(BuildContext context) {
    final locale = _locales[_selectedLocale];
    return Scaffold(
      appBar: AppBar(title: const Text('Day 72 · Internationalization & l10n')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                Text('🌍 Flutter i18n & l10n', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 8),
                Text('• flutter_localizations + intl for ARB-based translations\n• AppLocalizations.of(context) for type-safe strings\n• ARB files: app_en.arb, app_am.arb — one per locale\n• Locale resolution: device → supported → fallback\n• Plurals & gender via ICU MessageFormat\n• RTL layout support for Arabic & Hebrew', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('🌐 Locale Switcher Simulator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: List.generate(_locales.length, (i) {
              final selected = i == _selectedLocale;
              return ChoiceChip(label: Text(_locales[i]['label']!), selected: selected, selectedColor: const Color(0xFF0175C2), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedLocale = i));
            })),
            const SizedBox(height: 12),
            Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(locale['greeting']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 6),
              Text(_pluralized(locale), style: const TextStyle(fontSize: 14)),
            ])),
          ]))),
          const SizedBox(height: 16),
          Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('🔢 Plural Rules Engine', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 8),
            Row(children: [
              const Text('Messages: ', style: TextStyle(fontWeight: FontWeight.bold)),
              IconButton(key: const Key('dec_count'), icon: const Icon(Icons.remove_circle_outline), onPressed: () => setState(() => _messageCount = (_messageCount - 1).clamp(0, 99))),
              Text('$_messageCount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(key: const Key('inc_count'), icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => _messageCount = (_messageCount + 1).clamp(0, 99))),
            ]),
            const SizedBox(height: 8),
            Text('Result: ${_pluralized(locale)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ]))),
          const SizedBox(height: 16),
          Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('📋 ARB Localization Setup', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
            SizedBox(height: 10),
            SelectableText('# l10n.yaml\narb-dir: lib/l10n\ntemplate-arb-file: app_en.arb\noutput-localization-file: app_localizations.dart\n\n# lib/l10n/app_en.arb\n{\n  "welcome": "Welcome, {name}!",\n  "@welcome": {\n    "placeholders": { "name": {"type": "String"} }\n  },\n  "messageCount": "{count,plural, =0{No messages} =1{1 message} other{{count} messages}}"\n}', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
          ]))),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
