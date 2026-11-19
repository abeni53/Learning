import 'dart:async';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 61: GITHUB ACTIONS CI/CD & AUTOMATED QUALITY GATES
// ---------------------------------------------------------------------
// Welcome to Phase 5: Portfolio, DevOps & Career Mastery!
//
// In senior Flutter engineering roles, writing clean code is only half the battle.
// Production teams rely on Continuous Integration and Continuous Delivery (CI/CD)
// to automatically validate, build, and deploy apps with zero manual intervention.
//
// Key Concepts:
// 1. Quality Gateways:
//    - Static Analysis: `flutter analyze --fatal-infos` prevents sloppy code or deprecations.
//    - Code Formatting: `dart format --output=none --set-exit-if-changed .` enforces team style.
//    - Test Coverage: Running tests with `--coverage` and parsing `lcov.info` to block PRs
//      dropping below minimum thresholds (e.g. 80%).
// 2. Multi-Platform Matrix:
//    - Running tests in parallel on Linux (fast & cheap) and macOS (required for iOS/Xcode builds).
// 3. Secret Management & Secure Signing:
//    - Encrypted Base64 Android release keystores and Apple Developer API Keys stored
//      in repository secrets and decoded ephemerally during runner execution.
// 4. Automated Distribution:
//    - Delivering builds directly to Firebase App Distribution, TestFlight, or Google Play Tracks.
// =====================================================================

enum PipelineStageStatus {
  idle,
  running,
  passed,
  failed,
}

class PipelineStage {
  final String id;
  final String name;
  final String command;
  final String description;
  final IconData icon;

  const PipelineStage({
    required this.id,
    required this.name,
    required this.command,
    required this.description,
    required this.icon,
  });
}

class Day61LessonView extends StatefulWidget {
  const Day61LessonView({super.key});

  @override
  State<Day61LessonView> createState() => _Day61LessonViewState();
}

class _Day61LessonViewState extends State<Day61LessonView> {
  final List<PipelineStage> _stages = const [
    PipelineStage(
      id: 'checkout',
      name: '1. Environment Setup',
      command: 'subosito/flutter-action@v2 (Flutter 3.29.2, Java 17)',
      description: 'Spins up isolated runner container and caches pub dependencies.',
      icon: Icons.cloud_done_outlined,
    ),
    PipelineStage(
      id: 'analyze',
      name: '2. Static Analysis & Linter',
      command: 'flutter analyze --fatal-infos --fatal-warnings',
      description: 'Zero-tolerance quality gate: blocks unused imports and warnings.',
      icon: Icons.checklist_rtl,
    ),
    PipelineStage(
      id: 'test',
      name: '3. Test Matrix & Coverage Gate',
      command: 'flutter test --coverage --test-randomize-ordering-seed=random',
      description: 'Executes all unit/widget tests and validates >= 80% lcov branch coverage.',
      icon: Icons.flaky,
    ),
    PipelineStage(
      id: 'build',
      name: '4. Release Compilation',
      command: 'flutter build appbundle --release --obfuscate --split-debug-info',
      description: 'Decodes signing keys, applies R8 shrinking, and generates unsigned/signed AAB.',
      icon: Icons.build_circle_outlined,
    ),
    PipelineStage(
      id: 'deploy',
      name: '5. Artifact Distribution',
      command: 'r0adkll/upload-google-play@v1 (Track: internal)',
      description: 'Publishes compiled bundle to Google Play Internal Test Track & TestFlight.',
      icon: Icons.rocket_launch,
    ),
  ];

  final Map<String, PipelineStageStatus> _stageStatuses = {};
  bool _isPipelineRunning = false;
  bool _simulateLinterError = false;
  double _codeCoveragePercent = 84.5;
  String _activeConsoleLog = 'Pipeline ready. Tap "Run CI/CD Pipeline" to trigger workflow.';
  Timer? _stageTimer;
  int _currentStageIndex = 0;

  @override
  void initState() {
    super.initState();
    for (final s in _stages) {
      _stageStatuses[s.id] = PipelineStageStatus.idle;
    }
  }

  @override
  void dispose() {
    _stageTimer?.cancel();
    super.dispose();
  }

  void _runPipeline() {
    _stageTimer?.cancel();
    setState(() {
      _isPipelineRunning = true;
      _currentStageIndex = 0;
      for (final s in _stages) {
        _stageStatuses[s.id] = PipelineStageStatus.idle;
      }
      _activeConsoleLog = 'Triggering workflow on branch: main [commit: 7afef68]...\n';
    });

    _executeCurrentStage();
  }

  void _executeCurrentStage() {
    if (_currentStageIndex >= _stages.length) {
      setState(() {
        _isPipelineRunning = false;
        _activeConsoleLog += '\n🎉 ALL QUALITY GATES PASSED! App bundle uploaded to internal track.\n'
            'Coverage: $_codeCoveragePercent% | Status: GREEN.';
      });
      return;
    }

    final stage = _stages[_currentStageIndex];
    setState(() {
      _stageStatuses[stage.id] = PipelineStageStatus.running;
      _activeConsoleLog += '> Step [${_currentStageIndex + 1}/${_stages.length}]: ${stage.name} running...\n'
          '  Executing: ${stage.command}\n';
    });

    _stageTimer?.cancel();
    _stageTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      if (stage.id == 'analyze' && _simulateLinterError) {
        setState(() {
          _stageStatuses[stage.id] = PipelineStageStatus.failed;
          _isPipelineRunning = false;
          _activeConsoleLog += '✖ ERROR: Analysis failed with 2 fatal warnings:\n'
              '  - lib/screens/home.dart:14: Unused import "package:http/http.dart".\n'
              '  - lib/models/cart.dart:88: Missing override annotation.\n'
              '✖ Workflow TERMINATED with exit code 1. PR merge BLOCKED.\n';
        });
        return;
      }

      setState(() {
        _stageStatuses[stage.id] = PipelineStageStatus.passed;
        _activeConsoleLog += '✔ Step completed successfully in 0.6s\n';
        _currentStageIndex++;
      });

      _executeCurrentStage();
    });
  }

  void _resetPipeline() {
    _stageTimer?.cancel();
    setState(() {
      _isPipelineRunning = false;
      _currentStageIndex = 0;
      for (final s in _stages) {
        _stageStatuses[s.id] = PipelineStageStatus.idle;
      }
      _activeConsoleLog = 'Pipeline reset. Ready to trigger.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 61: CI/CD & Quality Gates'),
        backgroundColor: const Color(0xFF24292E),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Card(
            color: const Color(0xFF1E272E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.integration_instructions, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'Continuous Integration & Delivery Gates',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Phase 5 begins! Senior engineers automate code verification before code '
                    'ever merges to main. A modern Flutter CI/CD pipeline validates linting rules, '
                    'enforces test coverage metrics, signs binary artifacts using encrypted secrets, '
                    'and deploys internal test tracks on every push.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Code Coverage Threshold Meter Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Automated Code Coverage Gate',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _codeCoveragePercent >= 80 ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_codeCoveragePercent.toStringAsFixed(1)}% / 80% Required',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (_codeCoveragePercent / 100).clamp(0.0, 1.0),
                    color: _codeCoveragePercent >= 80 ? Colors.green : Colors.red,
                    backgroundColor: Colors.grey.shade200,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'If test coverage drops below 80.0%, GitHub Actions automatically fails the check '
                    'and disables the "Merge Pull Request" button.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Pipeline Stages Visual Flow Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Workflow Execution Stages',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  ..._stages.map((stage) {
                    final status = _stageStatuses[stage.id] ?? PipelineStageStatus.idle;
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getStageBackground(status),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _getStageBorder(status)),
                      ),
                      child: Row(
                        children: [
                          Icon(stage.icon, color: _getStageIconColor(status), size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stage.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  stage.command,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _buildStatusIcon(status),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),

                  // Simulation Controls
                  CheckboxListTile(
                    key: const Key('checkbox_sim_linter_error'),
                    dense: true,
                    title: const Text('Simulate Linter/Analysis Failure', style: TextStyle(fontSize: 13)),
                    subtitle: const Text('Triggers exit code 1 on Step 2 to test branch protection.', style: TextStyle(fontSize: 11)),
                    value: _simulateLinterError,
                    onChanged: _isPipelineRunning
                        ? null
                        : (val) {
                            setState(() => _simulateLinterError = val ?? false);
                          },
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const Key('btn_run_pipeline'),
                          onPressed: _isPipelineRunning ? null : _runPipeline,
                          icon: _isPipelineRunning
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.play_arrow),
                          label: Text(_isPipelineRunning ? 'Executing Runner...' : 'Run CI/CD Pipeline'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF24292E),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        key: const Key('btn_reset_pipeline'),
                        onPressed: _resetPipeline,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Live GitHub Actions Runner Console Log
          Card(
            color: const Color(0xFF0D1117),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.terminal, color: Color(0xFF58A6FF), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'GitHub Actions Runner Output',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF30363D)),
                    ),
                    child: Text(
                      _activeConsoleLog,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Color(0xFF7EE787),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Production YAML Recipe Card
          Card(
            color: const Color(0xFF2D3436),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.code, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'Production .github/workflows/ci.yml',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'name: Flutter CI/CD\n'
                    'on:\n'
                    '  push:\n'
                    '    branches: [main]\n'
                    '  pull_request:\n'
                    '    branches: [main]\n\n'
                    'jobs:\n'
                    '  quality_gate:\n'
                    '    runs-on: ubuntu-latest\n'
                    '    steps:\n'
                    '      - uses: actions/checkout@v4\n'
                    '      - uses: subosito/flutter-action@v2\n'
                    '        with:\n'
                    '          flutter-version: "3.29.2"\n'
                    '          cache: true\n'
                    '      - run: flutter pub get\n'
                    '      - run: flutter analyze --fatal-infos\n'
                    '      - run: flutter test --coverage\n'
                    '      - uses: VeryGoodOpenSource/very_good_coverage@v3\n'
                    '        with:\n'
                    '          min_coverage: 80',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Color(0xFF55EFC4),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStageBackground(PipelineStageStatus status) {
    switch (status) {
      case PipelineStageStatus.idle:
        return Colors.grey.shade50;
      case PipelineStageStatus.running:
        return Colors.blue.shade50;
      case PipelineStageStatus.passed:
        return Colors.green.shade50;
      case PipelineStageStatus.failed:
        return Colors.red.shade50;
    }
  }

  Color _getStageBorder(PipelineStageStatus status) {
    switch (status) {
      case PipelineStageStatus.idle:
        return Colors.grey.shade300;
      case PipelineStageStatus.running:
        return Colors.blue.shade300;
      case PipelineStageStatus.passed:
        return Colors.green.shade300;
      case PipelineStageStatus.failed:
        return Colors.red.shade300;
    }
  }

  Color _getStageIconColor(PipelineStageStatus status) {
    switch (status) {
      case PipelineStageStatus.idle:
        return Colors.grey.shade600;
      case PipelineStageStatus.running:
        return Colors.blue;
      case PipelineStageStatus.passed:
        return Colors.green;
      case PipelineStageStatus.failed:
        return Colors.red;
    }
  }

  Widget _buildStatusIcon(PipelineStageStatus status) {
    switch (status) {
      case PipelineStageStatus.idle:
        return const Icon(Icons.circle_outlined, size: 18, color: Colors.grey);
      case PipelineStageStatus.running:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case PipelineStageStatus.passed:
        return const Icon(Icons.check_circle, size: 20, color: Colors.green);
      case PipelineStageStatus.failed:
        return const Icon(Icons.cancel, size: 20, color: Colors.red);
    }
  }
}
