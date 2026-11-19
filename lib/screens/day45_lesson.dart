import 'package:flutter/material.dart';

// =====================================================================
// DAY 45: PRODUCTION CI/CD PIPELINE & CRASH REPORTING ARCHITECTURE
// ---------------------------------------------------------------------
// Building great code is only half the job. Production engineering requires:
// 1. Error boundary zones (FlutterError.onError vs PlatformDispatcher.onError).
// 2. Crash reporting breadcrumbs (capturing user taps & network calls before a crash).
// 3. Automated CI/CD GitHub Actions workflow (.github/workflows/flutter_ci.yml).
//
// In this lesson we explore:
// - Simulating global error boundaries without crashing the app.
// - Breadcrumb timeline logging (how Sentry / Firebase Crashlytics works).
// - Interactive CI/CD pipeline stage simulator (Analyze -> Test -> Build -> Deploy).
// =====================================================================

enum PipelineStageStatus { idle, running, passed, failed }

class Breadcrumb {
  final String message;
  final String category;
  final DateTime timestamp;

  Breadcrumb(this.message, {this.category = 'ui'}) : timestamp = DateTime.now();
}

class Day45LessonView extends StatefulWidget {
  const Day45LessonView({super.key});

  @override
  State<Day45LessonView> createState() => _Day45LessonViewState();
}

class _Day45LessonViewState extends State<Day45LessonView> {
  final List<Breadcrumb> _breadcrumbs = [];
  String? _lastCapturedCrash;

  // CI/CD Simulator states
  PipelineStageStatus _lintStage = PipelineStageStatus.idle;
  PipelineStageStatus _testStage = PipelineStageStatus.idle;
  PipelineStageStatus _buildStage = PipelineStageStatus.idle;
  bool _isPipelineRunning = false;

  @override
  void initState() {
    super.initState();
    _addBreadcrumb('Navigated to Day 45 Lesson', category: 'navigation');
  }

  void _addBreadcrumb(String message, {String category = 'ui'}) {
    setState(() {
      _breadcrumbs.insert(0, Breadcrumb(message, category: category));
      if (_breadcrumbs.length > 8) {
        _breadcrumbs.removeLast();
      }
    });
  }

  void _triggerSimulatedCrash() {
    _addBreadcrumb('Tapped "Trigger Crash" button', category: 'ui');

    try {
      // Simulate an unhandled exception
      throw StateError('Null pointer exception in PaymentGateway.processPayment()');
    } catch (error, stackTrace) {
      // How Firebase Crashlytics / Sentry captures caught global errors
      setState(() {
        _lastCapturedCrash = '$error\n${stackTrace.toString().split('\n').take(3).join('\n')}';
      });

      _addBreadcrumb('Crash captured by Global Error Boundary', category: 'crash');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Crash intercepted & uploaded to Crashlytics log! (App stayed alive)'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _runCIPipeline() async {
    setState(() {
      _isPipelineRunning = true;
      _lintStage = PipelineStageStatus.running;
      _testStage = PipelineStageStatus.idle;
      _buildStage = PipelineStageStatus.idle;
    });

    // Step 1: flutter analyze
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _lintStage = PipelineStageStatus.passed;
      _testStage = PipelineStageStatus.running;
    });

    // Step 2: flutter test
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() {
      _testStage = PipelineStageStatus.passed;
      _buildStage = PipelineStageStatus.running;
    });

    // Step 3: flutter build appbundle / web
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    setState(() {
      _buildStage = PipelineStageStatus.passed;
      _isPipelineRunning = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('GitHub Actions CI build passed! Ready for Release.'),
        backgroundColor: Colors.teal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.build_circle, color: Color(0xFF6C5CE7)),
            SizedBox(width: 12),
            Text('Day 45: CI/CD & Crash Reporting'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: CI/CD Pipeline Simulator
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'GitHub Actions CI Pipeline',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isPipelineRunning ? null : _runCIPipeline,
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Run CI'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C5CE7),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildPipelineStep(
                    name: '1. Code Analysis',
                    command: 'flutter analyze',
                    status: _lintStage,
                  ),
                  const SizedBox(height: 10),
                  _buildPipelineStep(
                    name: '2. Unit & Widget Tests',
                    command: 'flutter test --coverage',
                    status: _testStage,
                  ),
                  const SizedBox(height: 10),
                  _buildPipelineStep(
                    name: '3. Release Build',
                    command: 'flutter build appbundle --release',
                    status: _buildStage,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Crashlytics & Error Boundary Demo
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Crash Reporting & Breadcrumbs',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Breadcrumbs record what the user did right before a crash occurred.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _triggerSimulatedCrash,
                    icon: const Icon(Icons.bug_report),
                    label: const Text('Simulate Critical Error'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[700],
                      foregroundColor: Colors.white,
                    ),
                  ),
                  if (_lastCapturedCrash != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.warning, color: Colors.red, size: 18),
                              SizedBox(width: 8),
                              Text('Captured Stack Trace', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _lastCapturedCrash!,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Live Breadcrumb Feed
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Live Breadcrumb Log', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  ..._breadcrumbs.map((crumb) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            crumb.category == 'crash'
                                ? Icons.error
                                : crumb.category == 'navigation'
                                    ? Icons.navigation
                                    : Icons.touch_app,
                            size: 16,
                            color: crumb.category == 'crash' ? Colors.red : Colors.blueGrey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(crumb.message, style: const TextStyle(fontSize: 12)),
                          ),
                          Text(
                            '${crumb.timestamp.hour.toString().padLeft(2, '0')}:${crumb.timestamp.minute.toString().padLeft(2, '0')}:${crumb.timestamp.second.toString().padLeft(2, '0')}',
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPipelineStep({
    required String name,
    required String command,
    required PipelineStageStatus status,
  }) {
    Widget trailing;
    Color color;

    switch (status) {
      case PipelineStageStatus.idle:
        trailing = const Text('Pending', style: TextStyle(color: Colors.grey, fontSize: 12));
        color = Colors.grey;
        break;
      case PipelineStageStatus.running:
        trailing = const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
        color = Colors.blue;
        break;
      case PipelineStageStatus.passed:
        trailing = const Icon(Icons.check_circle, color: Colors.teal, size: 20);
        color = Colors.teal;
        break;
      case PipelineStageStatus.failed:
        trailing = const Icon(Icons.cancel, color: Colors.red, size: 20);
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        border: Border.all(color: color.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text(command, style: const TextStyle(fontFamily: 'monospace', color: Colors.grey, fontSize: 11)),
            ],
          ),
          trailing,
        ],
      ),
    );
  }
}
