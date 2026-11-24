import 'dart:async';
import 'package:flutter/material.dart';

class Day66LessonView extends StatefulWidget {
  const Day66LessonView({super.key});

  @override
  State<Day66LessonView> createState() => _Day66LessonViewState();
}

class _Day66LessonViewState extends State<Day66LessonView> {
  // ── Publish pipeline state ──────────────────────────────────────────
  int _currentStep = 0;
  bool _pipelineRunning = false;
  Timer? _stepTimer;

  static const _publishSteps = <Map<String, dynamic>>[
    {
      'title': 'pubspec.yaml Validation',
      'icon': Icons.description,
      'detail': 'Ensure name, version, description, homepage, '
          'repository, and environment SDK constraints are set.',
    },
    {
      'title': 'dart format & analyze',
      'icon': Icons.auto_fix_high,
      'detail': 'Run dart format . and dart analyze --fatal-infos. '
          'Zero warnings required for pub.dev scoring.',
    },
    {
      'title': 'API Documentation',
      'icon': Icons.menu_book,
      'detail': 'Every public class, method, and typedef needs a '
          '/// doc comment. Run dart doc to preview.',
    },
    {
      'title': 'Example App & Tests',
      'icon': Icons.science,
      'detail': 'Include example/ folder with a runnable demo. '
          'Minimum 80% test coverage for credibility.',
    },
    {
      'title': 'CHANGELOG & LICENSE',
      'icon': Icons.history,
      'detail': 'Follow Keep-a-Changelog format. Use a permissive '
          'license (MIT / BSD-3-Clause).',
    },
    {
      'title': 'dart pub publish --dry-run',
      'icon': Icons.cloud_upload,
      'detail': 'Validates everything locally. Fix all warnings '
          'before the real publish.',
    },
    {
      'title': 'dart pub publish',
      'icon': Icons.rocket_launch,
      'detail': 'Publishes to pub.dev. Immutable once published — '
          'you cannot delete a version.',
    },
  ];

  // ── Pub.dev score simulator ─────────────────────────────────────────
  bool _hasDocComments = false;
  bool _hasPlatformSupport = false;
  bool _passesAnalysis = false;
  bool _hasExample = false;
  bool _hasTests = false;

  int get _pubPoints {
    int points = 40; // base
    if (_hasDocComments) points += 20;
    if (_hasPlatformSupport) points += 20;
    if (_passesAnalysis) points += 30;
    if (_hasExample) points += 10;
    if (_hasTests) points += 10;
    return points > 140 ? 140 : points;
  }

  // ── Contribution checklist ──────────────────────────────────────────
  final _contributionChecks = <String, bool>{
    'Fork the repository': false,
    'Read CONTRIBUTING.md': false,
    'Create a feature branch': false,
    'Write tests for your change': false,
    'Run CI checks locally': false,
    'Write a clear PR description': false,
    'Address review feedback': false,
  };

  // ── Lifecycle ───────────────────────────────────────────────────────
  @override
  void dispose() {
    _stepTimer?.cancel();
    super.dispose();
  }

  void _runPipeline() {
    _stepTimer?.cancel();
    setState(() {
      _currentStep = 0;
      _pipelineRunning = true;
    });
    _advanceStep();
  }

  void _advanceStep() {
    _stepTimer = Timer(const Duration(milliseconds: 800), () {
      if (_currentStep < _publishSteps.length - 1) {
        setState(() => _currentStep++);
        _advanceStep();
      } else {
        setState(() => _pipelineRunning = false);
      }
    });
  }

  void _resetPipeline() {
    _stepTimer?.cancel();
    setState(() {
      _currentStep = 0;
      _pipelineRunning = false;
    });
  }

  // ── Build ───────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final scoreColor = _pubPoints >= 120
        ? Colors.green
        : _pubPoints >= 80
            ? Colors.orange
            : Colors.redAccent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 66 · Package Publishing & OSS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Concept card ──────────────────────────────────────────
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📦 Publishing to pub.dev',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Package = reusable library shared via pub.dev\n'
                    '• Plugin = package with platform-specific code\n'
                    '• Pub Points (0-160) measure quality & docs\n'
                    '• Likes, popularity, and pub points drive ranking\n'
                    '• Published versions are immutable — plan carefully\n'
                    '• Semantic versioning: MAJOR.MINOR.PATCH',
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

          // ── Publish pipeline ──────────────────────────────────────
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
                          'Publish Pipeline',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      if (!_pipelineRunning)
                        ElevatedButton.icon(
                          key: const Key('run_pipeline'),
                          onPressed: _runPipeline,
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text('Run'),
                        )
                      else
                        OutlinedButton.icon(
                          key: const Key('reset_pipeline'),
                          onPressed: _resetPipeline,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Reset'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(_publishSteps.length, (i) {
                    final step = _publishSteps[i];
                    final done = i < _currentStep ||
                        (i == _currentStep && !_pipelineRunning &&
                            _currentStep == _publishSteps.length - 1);
                    final active = i == _currentStep && _pipelineRunning;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            done
                                ? Icons.check_circle
                                : active
                                    ? Icons.hourglass_top
                                    : Icons.radio_button_unchecked,
                            color: done
                                ? Colors.green
                                : active
                                    ? Colors.orange
                                    : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step['title'] as String,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: done
                                        ? Colors.green
                                        : active
                                            ? Colors.orange
                                            : null,
                                  ),
                                ),
                                if (active || done)
                                  Text(
                                    step['detail'] as String,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Pub Points Simulator ──────────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pub Points Simulator',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '$_pubPoints',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: scoreColor,
                        ),
                      ),
                      Text(
                        ' / 140',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const Spacer(),
                      Chip(
                        label: Text(
                          _pubPoints >= 120
                              ? '🏆 Excellent'
                              : _pubPoints >= 80
                                  ? '👍 Good'
                                  : '⚠️ Needs Work',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        backgroundColor: scoreColor,
                      ),
                    ],
                  ),
                  const Divider(),
                  _scoreToggle('Doc comments on all public APIs',
                      _hasDocComments, (v) => setState(() => _hasDocComments = v)),
                  _scoreToggle('Multi-platform support (iOS+Android+Web)',
                      _hasPlatformSupport, (v) => setState(() => _hasPlatformSupport = v)),
                  _scoreToggle('Passes static analysis (zero warnings)',
                      _passesAnalysis, (v) => setState(() => _passesAnalysis = v)),
                  _scoreToggle('Includes example/ app',
                      _hasExample, (v) => setState(() => _hasExample = v)),
                  _scoreToggle('Has comprehensive tests',
                      _hasTests, (v) => setState(() => _hasTests = v)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── OSS Contribution Checklist ────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🤝 Open Source Contribution Workflow',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._contributionChecks.entries.map((entry) {
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 14,
                          decoration: entry.value
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      value: entry.value,
                      onChanged: (v) => setState(
                          () => _contributionChecks[entry.key] = v ?? false),
                    );
                  }),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _contributionChecks.values
                            .where((v) => v)
                            .length /
                        _contributionChecks.length,
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFF0175C2),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Production recipe ─────────────────────────────────────
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 pubspec.yaml Template',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'name: my_awesome_package\n'
                    'description: A short, useful description.\n'
                    'version: 1.0.0\n'
                    'homepage: https://github.com/you/pkg\n'
                    'repository: https://github.com/you/pkg\n'
                    'issue_tracker: https://github.com/you/pkg/issues\n'
                    '\n'
                    'environment:\n'
                    '  sdk: ">=3.0.0 <4.0.0"\n'
                    '  flutter: ">=3.10.0"\n'
                    '\n'
                    'platforms:\n'
                    '  android:\n'
                    '  ios:\n'
                    '  web:\n'
                    '\n'
                    'dependencies:\n'
                    '  flutter:\n'
                    '    sdk: flutter\n'
                    '\n'
                    'dev_dependencies:\n'
                    '  flutter_test:\n'
                    '    sdk: flutter\n'
                    '  flutter_lints: ^5.0.0',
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

  Widget _scoreToggle(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontSize: 13)),
      value: value,
      onChanged: (v) => onChanged(v),
    );
  }
}
