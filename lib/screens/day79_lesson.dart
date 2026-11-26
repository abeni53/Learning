import 'package:flutter/material.dart';

class Day79LessonView extends StatefulWidget {
  const Day79LessonView({super.key});
  @override
  State<Day79LessonView> createState() => _Day79LessonViewState();
}

class _Day79LessonViewState extends State<Day79LessonView> {
  int _selectedVariant = 0;
  static const _variants = ['Control (Blue CTA)', 'Variant A (Green)', 'Variant B (Orange)'];
  static const _variantDescs = [
    'Conversion: 4.2% · Confidence: baseline\nSample: 12,400 users',
    'Conversion: 5.1% · Confidence: 94%\nNot yet significant (need ≥95%)',
    'Conversion: 5.8% · Confidence: 98.2%\n✅ Winner — statistically significant uplift of +38%',
  ];
  static const _funnelStages = [
    {'label': 'App Open', 'pct': 100},
    {'label': 'Sign Up', 'pct': 62},
    {'label': 'Onboarding Done', 'pct': 41},
    {'label': 'First Purchase', 'pct': 18},
    {'label': 'Retained D7', 'pct': 12},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 79 · Analytics & A/B Testing')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFF1A1A2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📊 Product Analytics & Experimentation', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          Text('• Firebase Analytics: logEvent(), screen tracking\n• Funnel analysis: sign-up → onboarding → purchase\n• A/B Testing via Remote Config: variant by user %\n• Event taxonomy: noun_verb naming (cart_viewed)\n• Privacy: GDPR consent gates before tracking\n• KPIs: DAU/MAU, retention D1/D7/D30, ARPU', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📉 Conversion Funnel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 10),
          ...List.generate(_funnelStages.length, (i) {
            final stage = _funnelStages[i];
            final pct = stage['pct'] as int;
            return Padding(padding: const EdgeInsets.only(bottom: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Expanded(child: Text('${stage['label']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))), Text('$pct%', style: TextStyle(fontWeight: FontWeight.bold, color: pct > 40 ? Colors.green : pct > 15 ? Colors.orange : Colors.redAccent))]),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: pct / 100, backgroundColor: Colors.grey.shade200, color: pct > 40 ? Colors.green : pct > 15 ? Colors.orange : Colors.redAccent),
            ]));
          }),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🧪 A/B Test Result Analyzer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_variants.length, (i) {
            final selected = i == _selectedVariant;
            return ChoiceChip(label: Text(_variants[i]), selected: selected, selectedColor: const Color(0xFF0175C2), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedVariant = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _selectedVariant == 2 ? Colors.green.withAlpha(20) : Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_variantDescs[_selectedVariant], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📋 Firebase Analytics Setup', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 10),
          SelectableText('final analytics = FirebaseAnalytics.instance;\n\nawait analytics.logScreenView(\n  screenName: \'checkout\',\n  screenClass: \'CheckoutPage\',\n);\n\nawait analytics.logEvent(\n  name: \'order_placed\',\n  parameters: {\n    \'currency\': \'USD\',\n    \'value\': 29.99,\n    \'item_count\': 3,\n  },\n);', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
        ]))),
        const SizedBox(height: 24),
      ]),
    );
  }
}
