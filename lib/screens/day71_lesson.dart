import 'package:flutter/material.dart';

class Day71LessonView extends StatefulWidget {
  const Day71LessonView({super.key});

  @override
  State<Day71LessonView> createState() => _Day71LessonViewState();
}

class _Day71LessonViewState extends State<Day71LessonView> {
  // ── Semantics Audit Simulator ───────────────────────────────────────
  bool _semanticsEnabled = false;
  int _selectedWidgetIndex = 0;

  static const _widgetAudits = <Map<String, dynamic>>[
    {
      'widget': 'Image.network(url)',
      'issue': 'No semantic label — screen reader says nothing.',
      'fix': "Semantics(label: 'User avatar photo', child: Image.network(url))",
      'wcag': 'WCAG 1.1.1 Non-text Content',
    },
    {
      'widget': 'IconButton(icon: Icon(Icons.delete))',
      'issue': 'Icon-only button with no tooltip — unclear action.',
      'fix': "IconButton(icon: Icon(Icons.delete), tooltip: 'Delete item')",
      'wcag': 'WCAG 4.1.2 Name, Role, Value',
    },
    {
      'widget': 'Text("Error", style: TextStyle(color: Colors.red))',
      'issue': 'Color-only error indication — invisible to color-blind users.',
      'fix': 'Row(children: [Icon(Icons.error), Text("Error")])',
      'wcag': 'WCAG 1.4.1 Use of Color',
    },
    {
      'widget': 'GestureDetector(onTap: fn, child: Container(...))',
      'issue': 'Custom tappable has no semantic role or label.',
      'fix':
          "Semantics(button: true, label: 'Submit order', child: GestureDetector(...))",
      'wcag': 'WCAG 4.1.2 Name, Role, Value',
    },
  ];

  // ── Contrast Checker ────────────────────────────────────────────────
  double _fontSize = 14;
  bool _isBold = false;
  int _selectedPairIndex = 0;

  static const _colorPairs = <Map<String, dynamic>>[
    {
      'name': 'Dark on White',
      'fg': Color(0xFF333333),
      'bg': Color(0xFFFFFFFF),
      'ratio': 12.63,
    },
    {
      'name': 'Light Gray on White',
      'fg': Color(0xFFAAAAAA),
      'bg': Color(0xFFFFFFFF),
      'ratio': 2.32,
    },
    {
      'name': 'Blue on Dark',
      'fg': Color(0xFF54C5F8),
      'bg': Color(0xFF1A1A2E),
      'ratio': 7.14,
    },
    {
      'name': 'Red on Green',
      'fg': Color(0xFFFF0000),
      'bg': Color(0xFF00AA00),
      'ratio': 1.28,
    },
  ];

  bool get _passesContrast {
    final pair = _colorPairs[_selectedPairIndex];
    final ratio = pair['ratio'] as double;
    final isLargeText = _fontSize >= 18 || (_fontSize >= 14 && _isBold);
    return isLargeText ? ratio >= 3.0 : ratio >= 4.5;
  }

  // ── A11y Checklist ──────────────────────────────────────────────────
  final Map<String, bool> _a11yChecks = {
    'All images have semantic labels': false,
    'Touch targets are at least 48x48dp': false,
    'Text contrast ratio meets WCAG AA (4.5:1)': false,
    'Focus order follows visual reading order': false,
    'Color is never the only indicator of state': false,
    'App tested with TalkBack / VoiceOver enabled': false,
  };

  @override
  Widget build(BuildContext context) {
    final audit = _widgetAudits[_selectedWidgetIndex];
    final pair = _colorPairs[_selectedPairIndex];
    final a11yProgress =
        _a11yChecks.values.where((v) => v).length / _a11yChecks.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 71 · Accessibility & Inclusive Design'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Concept Card ──────────────────────────────────────────
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '♿ Flutter Accessibility (a11y)',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Semantics tree = what screen readers consume\n'
                    '• Every interactive widget needs a label & role\n'
                    '• WCAG AA: 4.5:1 contrast for body, 3:1 for large text\n'
                    '• Minimum touch target: 48×48dp (Material guideline)\n'
                    '• Test with TalkBack (Android) & VoiceOver (iOS)',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Semantics Audit Simulator ─────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '🔍 Semantics Audit Simulator',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Switch(
                        key: const Key('semantics_switch'),
                        value: _semanticsEnabled,
                        onChanged: (v) =>
                            setState(() => _semanticsEnabled = v),
                      ),
                      Text(
                        _semanticsEnabled ? 'ON' : 'OFF',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _semanticsEnabled
                              ? Colors.green
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_widgetAudits.length, (i) {
                      final selected = i == _selectedWidgetIndex;
                      return ChoiceChip(
                        label: Text('Widget ${i + 1}'),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedWidgetIndex = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      audit['widget'] as String,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Colors.amberAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_semanticsEnabled) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '⚠️ Issue: ${audit['issue']}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '📋 ${audit['wcag']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✅ Fix:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            audit['fix'] as String,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else
                    const Text(
                      'Toggle Semantics ON to run the audit.',
                      style: TextStyle(color: Colors.grey),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Contrast Checker ──────────────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🎨 Color Contrast Checker',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_colorPairs.length, (i) {
                      final p = _colorPairs[i];
                      final selected = i == _selectedPairIndex;
                      return ChoiceChip(
                        label: Text(p['name'] as String),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedPairIndex = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: pair['bg'] as Color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(
                      'Sample Text (${_fontSize.round()}px${_isBold ? " Bold" : ""})',
                      style: TextStyle(
                        color: pair['fg'] as Color,
                        fontSize: _fontSize,
                        fontWeight: _isBold ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Font size: '),
                      Expanded(
                        child: Slider(
                          key: const Key('font_size_slider'),
                          value: _fontSize,
                          min: 10,
                          max: 24,
                          divisions: 14,
                          label: '${_fontSize.round()}px',
                          onChanged: (v) => setState(() => _fontSize = v),
                        ),
                      ),
                      SizedBox(
                        width: 70,
                        child: SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('B',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          value: _isBold,
                          onChanged: (v) => setState(() => _isBold = v),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _passesContrast
                          ? Colors.green.withAlpha(25)
                          : Colors.red.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_passesContrast ? "✅ PASS" : "❌ FAIL"} — '
                      'Ratio: ${pair['ratio']}:1 '
                      '(${(_fontSize >= 18 || (_fontSize >= 14 && _isBold)) ? "Large" : "Normal"} text, '
                      'requires ${(_fontSize >= 18 || (_fontSize >= 14 && _isBold)) ? "3.0" : "4.5"}:1)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _passesContrast
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── A11y Checklist ────────────────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '✅ Release A11y Checklist',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Text(
                        '${(a11yProgress * 100).round()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00B894),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._a11yChecks.entries.map((entry) {
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 13,
                          decoration: entry.value
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      value: entry.value,
                      onChanged: (v) => setState(
                        () => _a11yChecks[entry.key] = v ?? false,
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: a11yProgress,
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFF00B894),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
