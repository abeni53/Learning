import 'package:flutter/material.dart';

class Day70LessonView extends StatefulWidget {
  const Day70LessonView({super.key});

  @override
  State<Day70LessonView> createState() => _Day70LessonViewState();
}

class _Day70LessonViewState extends State<Day70LessonView> {
  // ── Resume Impact Bullet Transformer ────────────────────────────────
  int _selectedBulletIndex = 0;
  bool _showStrongVersion = false;

  static const _resumeBullets = <Map<String, String>>[
    {
      'area': 'Performance',
      'weak': 'Made the Flutter app faster and fixed laggy scrolling.',
      'strong':
          'Eliminated 94% of raster jank in feed lists using RepaintBoundary '
          'and const item builders, maintaining <16.6ms p95 frame times at 60fps.',
    },
    {
      'area': 'Architecture & CI/CD',
      'weak': 'Set up GitHub Actions and Fastlane for the team.',
      'strong':
          'Automated multi-flavor CI/CD pipelines (GitHub Actions + Fastlane), '
          'cutting release prep from 3 hours to 12 minutes with 100% test gates.',
    },
    {
      'area': 'Offline & Reliability',
      'weak': 'Added offline mode with local storage.',
      'strong':
          'Engineered an offline-first outbox sync queue with idempotency keys '
          'and exponential backoff, achieving 99.8% crash-free sessions.',
    },
  ];

  // ── Graduation Readiness Checklist ──────────────────────────────────
  final Map<String, bool> _launchChecks = {
    'GitHub README includes architecture diagram & GIFs': false,
    'Live portfolio app passes flutter analyze & full test suite': false,
    '3 STAR-format project stories prepared for behavioral rounds': false,
    'System design & live coding patterns practiced under timer': false,
    'Target companies & referral outreach list finalized': false,
  };

  @override
  Widget build(BuildContext context) {
    final bullet = _resumeBullets[_selectedBulletIndex];
    final readiness =
        _launchChecks.values.where((v) => v).length / _launchChecks.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 70 · Capstone & Career Launchpad'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Milestone Concept Card ────────────────────────────────
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🎓 70-Day Senior Flutter Capstone',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Phase 1–2: Dart internals, layouts, animations & gestures\n'
                    '• Phase 3: Riverpod/Bloc, networking, offline persistence\n'
                    '• Phase 4: Native channels, BLE, profiling & hardening\n'
                    '• Phase 5: CI/CD, Fastlane, system design, OSS & security',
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

          // ── Resume Impact Bullet Transformer ──────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📄 Resume Impact Bullet Transformer',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_resumeBullets.length, (i) {
                      final selected = i == _selectedBulletIndex;
                      return ChoiceChip(
                        label: Text(_resumeBullets[i]['area']!),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() {
                          _selectedBulletIndex = i;
                          _showStrongVersion = false;
                        }),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _showStrongVersion
                          ? Colors.green.withAlpha(25)
                          : Colors.orange.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _showStrongVersion
                              ? '🚀 Senior Impact Bullet (XYZ Formula)'
                              : '⚠️ Generic Bullet (Before)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _showStrongVersion
                                ? Colors.green.shade800
                                : Colors.orange.shade900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _showStrongVersion
                              ? bullet['strong']!
                              : bullet['weak']!,
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    key: const Key('transform_bullet_btn'),
                    onPressed: () => setState(
                      () => _showStrongVersion = !_showStrongVersion,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0175C2),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: Text(
                      _showStrongVersion
                          ? 'Show Generic Version'
                          : 'Upgrade with Metrics',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Career Launch Readiness Checklist ─────────────────────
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
                          '🚀 Career Launch Checklist',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Text(
                        '${(readiness * 100).round()}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00B894),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ..._launchChecks.entries.map((entry) {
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
                        () => _launchChecks[entry.key] = v ?? false,
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: readiness,
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFF00B894),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── XYZ Formula Card ──────────────────────────────────────
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🏆 Google XYZ Resume Formula',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    '"Accomplished [X] as measured by [Y],\n'
                    ' by doing [Z]."\n\n'
                    'Example:\n'
                    'Reduced cold-start time [X] by 38% [Y]\n'
                    'by deferring non-critical SDK init [Z].',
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
