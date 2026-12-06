import 'package:flutter/material.dart';

class Day83LessonView extends StatefulWidget {
  const Day83LessonView({super.key});
  @override
  State<Day83LessonView> createState() => _Day83LessonViewState();
}

class _Day83LessonViewState extends State<Day83LessonView> {
  int _selectedFailure = 0;
  int _selectedVariant = 0;

  static const _failures = [
    'Ahem Boxes',
    'OS Skia Diff',
    'Timer Pending',
    'Real Regression',
  ];
  static const _failureDescs = [
    'Symptom: All text renders as black rectangles.\nCause: Flutter test runner uses the Ahem font unless app fonts are loaded.\nFix: Load Roboto/Inter in flutter_test_config.dart or use Alchemist.',
    'Symptom: Passes on macOS, fails on Linux CI by 0.4% pixels.\nCause: Sub-pixel font anti-aliasing differs across OSes.\nFix: Generate goldens inside Linux Docker or configure a custom LocalFileComparator tolerance.',
    'Symptom: Golden captures an empty/skeleton state or throws Timer pending.\nCause: Shimmer/infinite animation never settles with pumpAndSettle().\nFix: Use tester.pump(const Duration(milliseconds: 300)) for deterministic frames.',
    'Symptom: Diff image highlights shifted button padding or clipped text.\nFix: Inspect failure *_testImage.png & *_maskedDiff.png, fix layout, or run `flutter test --update-goldens` if intentional.',
  ];

  static const _variants = [
    'Light · 390px',
    'Dark · 390px',
    'Tablet · 840px',
    'a11y · 1.5x Text',
  ];
  static const _variantDescs = [
    'File: goldens/checkout_light_390.png\nSize: Size(390, 844) · Brightness: light · textScaler: 1.0',
    'File: goldens/checkout_dark_390.png\nSize: Size(390, 844) · Brightness: dark · Verifies contrast & surface elevation.',
    'File: goldens/checkout_tablet_840.png\nSize: Size(840, 1180) · Verifies NavigationRail & two-column responsive layout.',
    'File: goldens/checkout_a11y_1_5x.png\nSize: Size(390, 844) · textScaler: TextScaler.linear(1.5) · Catches Row/Button text overflow!',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 83 · Golden Testing & Visual QA')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🖼️ Golden Testing & Visual Regression',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Pixel-level UI regression checks with matchesGoldenFile()\n'
                    '• Update baseline snapshots via `flutter test --update-goldens`\n'
                    '• Deterministic setup: fixed physicalSize, devicePixelRatio: 1.0, loaded fonts\n'
                    '• Matrix testing: Light/Dark × Phone/Tablet × 1.5x TextScaler\n'
                    '• CI consistency: generate goldens in Linux Docker or use package:alchemist',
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
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🔍 Golden Failure Triage',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_failures.length, (i) {
                      final selected = i == _selectedFailure;
                      return ChoiceChip(
                        label: Text(_failures[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedFailure = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _failureDescs[_selectedFailure],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📐 Golden Variant Matrix',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_variants.length, (i) {
                      final selected = i == _selectedVariant;
                      return ChoiceChip(
                        label: Text(_variants[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF6C5CE7),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedVariant = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _variantDescs[_selectedVariant],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Golden Test Pattern',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'testWidgets(\'checkout card golden\', (tester) async {\n'
                    '  tester.view.physicalSize = const Size(390, 844);\n'
                    '  tester.view.devicePixelRatio = 1.0;\n'
                    '  addTearDown(tester.view.reset);\n\n'
                    '  await tester.pumpWidget(const MaterialApp(home: CheckoutCard()));\n'
                    '  await expectLater(\n'
                    '    find.byType(CheckoutCard),\n'
                    '    matchesGoldenFile(\'goldens/checkout_card.png\'),\n'
                    '  );\n'
                    '});',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.greenAccent,
                      height: 1.5,
                    ),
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
