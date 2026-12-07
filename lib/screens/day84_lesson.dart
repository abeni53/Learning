import 'package:flutter/material.dart';

class Day84LessonView extends StatefulWidget {
  const Day84LessonView({super.key});
  @override
  State<Day84LessonView> createState() => _Day84LessonViewState();
}

class _Day84LessonViewState extends State<Day84LessonView> {
  int _selectedLayer = 0;
  int _selectedFlake = 0;

  static const _layers = [
    'Unit (70%)',
    'Widget / Golden (20%)',
    'E2E / Patrol (10%)',
  ];
  static const _layerDescs = [
    'Speed: < 10ms per test · Scope: Pure Dart logic, Notifiers, Repositories.\nMock external I/O and verify edge cases, state transitions, and error handling.',
    'Speed: ~50ms per test · Scope: UI trees, interactions, pixel goldens.\nUse MaterialApp + fake dependencies to verify layout and accessibility.',
    'Speed: 5–30s per flow · Scope: Real device, navigation, native permissions.\nCover critical revenue/auth journeys: Sign Up → Checkout → Push Notification.',
  ];

  static const _flakes = [
    'Network Timing',
    'Native Dialogs',
    'Animation Hang',
    'Fragile Finders',
  ];
  static const _flakeDescs = [
    '❌ Flaky: Calling live staging APIs that time out or mutate shared state.\n✅ Fix: Inject a deterministic fake server or `--dart-define=USE_MOCKS=true`.',
    '❌ Flaky: `flutter_test` cannot tap iOS/Android system permission popups.\n✅ Fix: Use `patrol` (`\$.native.grantPermissionWhenInUse()`) to automate OS dialogs.',
    '❌ Flaky: `pumpAndSettle()` times out on infinite loading spinners.\n✅ Fix: Pump explicit frames or wait until a target widget appears.',
    '❌ Flaky: `find.text("Submit")` breaks when copy or locale changes.\n✅ Fix: Use semantic `Key(\'checkout_submit_btn\')` or `find.bySemanticsLabel`.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 84 · Integration & Patrol E2E')),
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
                    '🧪 End-to-End & Patrol Testing',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• integration_test runs full user journeys on real devices/emulators\n'
                    '• Patrol automates native OS permission dialogs, WebViews & notifications\n'
                    '• Testing Pyramid: 70% Unit · 20% Widget/Golden · 10% E2E\n'
                    '• Eliminate flakiness: stable Keys, mock servers, bounded waits\n'
                    '• Run E2E suites in CI via Firebase Test Lab & Xcode Cloud',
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
                    '🔺 Testing Pyramid Advisor',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_layers.length, (i) {
                      final selected = i == _selectedLayer;
                      return ChoiceChip(
                        label: Text(_layers[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedLayer = i),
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
                      _layerDescs[_selectedLayer],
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
                    '🛡️ Flakiness Eliminator',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_flakes.length, (i) {
                      final selected = i == _selectedFlake;
                      return ChoiceChip(
                        label: Text(_flakes[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF00B894),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedFlake = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _flakeDescs[_selectedFlake],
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
                    '📋 Patrol E2E Flow Template',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'patrolTest(\'grants location and checks out\', (\$) async {\n'
                    '  await \$.pumpWidgetAndSettle(const MyApp());\n'
                    '  await \$(#enable_location_btn).tap();\n\n'
                    '  if (await \$.native.isPermissionDialogVisible()) {\n'
                    '    await \$.native.grantPermissionWhenInUse();\n'
                    '  }\n\n'
                    '  await \$(#checkout_submit_btn).tap();\n'
                    '  expect(\$(\'Order Confirmed\'), findsOneWidget);\n'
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
