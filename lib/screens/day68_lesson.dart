import 'package:flutter/material.dart';

class Day68LessonView extends StatefulWidget {
  const Day68LessonView({super.key});

  @override
  State<Day68LessonView> createState() => _Day68LessonViewState();
}

class _Day68LessonViewState extends State<Day68LessonView> {
  // ── Feature Flag Rollout & Kill Switch ──────────────────────────────
  double _rolloutPercent = 10;
  bool _killSwitchEngaged = false;
  double _crashFreeRate = 99.8;

  // ── Breadcrumb & Error Telemetry Log ────────────────────────────────
  final List<Map<String, String>> _breadcrumbs = [
    {'type': 'nav', 'msg': 'Opened /checkout'},
    {'type': 'http', 'msg': 'POST /v1/orders → 200 (142ms)'},
  ];

  void _addBreadcrumb(String type, String msg) {
    setState(() {
      _breadcrumbs.add({'type': type, 'msg': msg});
      if (_breadcrumbs.length > 6) {
        _breadcrumbs.removeAt(0);
      }
    });
  }

  void _simulateError({required bool fatal}) {
    setState(() {
      _breadcrumbs.add({
        'type': fatal ? 'FATAL' : 'non-fatal',
        'msg': fatal
            ? 'StateError: Bad state in PaymentBloc (Crashlytics sent)'
            : 'TimeoutException: Retry #1 succeeded (logged)',
      });
      if (_breadcrumbs.length > 6) {
        _breadcrumbs.removeAt(0);
      }
      if (fatal) {
        _crashFreeRate = (_crashFreeRate - 1.2).clamp(90.0, 100.0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool featureActive = !_killSwitchEngaged && _rolloutPercent > 0;
    final bool healthy = _crashFreeRate >= 99.5;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 68 · Observability & Feature Flags'),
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
                    '📡 Production Observability & Safe Rollouts',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Capture FlutterError.onError & PlatformDispatcher.onError\n'
                    '• Attach breadcrumbs (routes, user actions, HTTP status)\n'
                    '• Strip PII before sending telemetry payloads\n'
                    '• Gate risky features with progressive % rollouts\n'
                    '• Keep a remote kill switch to revert without app review',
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

          // ── Release Health & Feature Flag Simulator ───────────────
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
                          '🚦 Gradual Rollout & Kill Switch',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          '${_crashFreeRate.toStringAsFixed(1)}% crash-free',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        backgroundColor:
                            healthy ? Colors.green : Colors.redAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'New Checkout UI Rollout: ${_rolloutPercent.round()}%',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Slider(
                    key: const Key('rollout_slider'),
                    value: _rolloutPercent,
                    min: 0,
                    max: 100,
                    divisions: 10,
                    label: '${_rolloutPercent.round()}%',
                    onChanged: _killSwitchEngaged
                        ? null
                        : (v) => setState(() => _rolloutPercent = v),
                  ),
                  SwitchListTile(
                    key: const Key('kill_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Emergency Kill Switch',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Instantly disables flag for 100% of users',
                    ),
                    value: _killSwitchEngaged,
                    activeThumbColor: Colors.redAccent,
                    onChanged: (v) => setState(() => _killSwitchEngaged = v),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: featureActive
                          ? Colors.green.withAlpha(25)
                          : Colors.red.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _killSwitchEngaged
                          ? '🛑 KILL SWITCH ACTIVE — Falling back to legacy checkout'
                          : featureActive
                              ? '✅ Flag enabled for ${_rolloutPercent.round()}% of sessions'
                              : '⏸ Flag at 0% — Inactive',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: featureActive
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

          // ── Breadcrumb & Crash Telemetry Simulator ────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🧾 Breadcrumb & Error Stream',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('btn_nav_crumb'),
                        onPressed: () =>
                            _addBreadcrumb('nav', 'Tapped Pay Now button'),
                        icon: const Icon(Icons.touch_app, size: 16),
                        label: const Text('Log Action'),
                      ),
                      OutlinedButton.icon(
                        key: const Key('btn_nonfatal'),
                        onPressed: () => _simulateError(fatal: false),
                        icon: const Icon(Icons.warning_amber, size: 16),
                        label: const Text('Non-Fatal'),
                      ),
                      ElevatedButton.icon(
                        key: const Key('btn_fatal'),
                        onPressed: () => _simulateError(fatal: true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.bug_report, size: 16),
                        label: const Text('Fatal Crash'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _breadcrumbs.map((b) {
                        final isFatal = b['type'] == 'FATAL';
                        final isWarn = b['type'] == 'non-fatal';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '[${b['type']}] ${b['msg']}',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: isFatal
                                  ? Colors.redAccent
                                  : isWarn
                                      ? Colors.amberAccent
                                      : Colors.greenAccent,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Production Recipe ─────────────────────────────────────
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Global Error Boundary Recipe',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'void main() {\n'
                    '  WidgetsFlutterBinding.ensureInitialized();\n'
                    '  FlutterError.onError = (details) {\n'
                    '    CrashReporter.recordFlutterError(details);\n'
                    '  };\n'
                    '  PlatformDispatcher.instance.onError = (err, stack) {\n'
                    '    CrashReporter.recordError(err, stack, fatal: true);\n'
                    '    return true;\n'
                    '  };\n'
                    '  runApp(const MyApp());\n'
                    '}',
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
