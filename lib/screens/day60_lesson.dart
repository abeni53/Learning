import 'package:flutter/material.dart';

// =====================================================================
// DAY 60: PERFORMANCE PROFILING, FRAME BUDGETS & RELEASE HARDENING
// ---------------------------------------------------------------------
// Phase 4 Milestone: Production Readiness!
//
// To achieve 60 FPS (16.6ms budget) or 120 FPS (8.33ms budget on ProMotion
// screens), Flutter divides work between two primary engines:
// 1. UI Thread: Executes Dart code, builds widget trees, computes RenderObject
//    layouts. If Dart does heavy work in build(), the UI thread blocks.
// 2. Raster Thread (GPU): Executes Skia/Impeller drawing commands to push
//    pixels to the display buffer. Expensive saveLayers (e.g. Opacity, ClipPath)
//    cause GPU raster jank.
//
// Key Optimization Rules:
// - Never perform sync parsing or heavy compute in build(). Use Isolate.run().
// - Wrap complex animated or static widgets in `RepaintBoundary` to prevent
//   cascading repaints.
// - Use `WidgetsBinding.instance.addTimingsCallback` for runtime telemetry.
// - Build release artifacts with `--obfuscate --split-debug-info=/<dir>`.
// =====================================================================

enum WorkloadSimulationType {
  optimized,
  uiThreadBlocking,
  rasterOffscreenLayer,
}

class Day60LessonView extends StatefulWidget {
  const Day60LessonView({super.key});

  @override
  State<Day60LessonView> createState() => _Day60LessonViewState();
}

class _Day60LessonViewState extends State<Day60LessonView> {
  WorkloadSimulationType _simulationMode = WorkloadSimulationType.optimized;

  // Frame statistics
  double _uiThreadTimeMs = 4.2;
  double _rasterThreadTimeMs = 3.8;
  int _droppedFramesCount = 0;
  int _totalFramesMeasured = 1240;

  // Release hardening checklist states
  final Map<String, bool> _hardeningChecklist = {
    'Impeller GPU Rendering Backend Active': true,
    'Symbol Obfuscation & Debug Split (--obfuscate)': true,
    'Android R8 Full Mode & ProGuard Rules Enabled': true,
    'No Tree-Shake Icons stripped': true,
    'RepaintBoundaries applied to heavy painters': true,
  };

  void _applySimulation(WorkloadSimulationType mode) {
    setState(() {
      _simulationMode = mode;
      switch (mode) {
        case WorkloadSimulationType.optimized:
          _uiThreadTimeMs = 4.2;
          _rasterThreadTimeMs = 3.8;
          break;
        case WorkloadSimulationType.uiThreadBlocking:
          // Simulate expensive build computation (blocks UI thread)
          _uiThreadTimeMs = 28.6;
          _rasterThreadTimeMs = 4.1;
          _droppedFramesCount += 2;
          _totalFramesMeasured += 3;
          break;
        case WorkloadSimulationType.rasterOffscreenLayer:
          // Simulate un-cached saveLayer / expensive GPU compositing
          _uiThreadTimeMs = 5.1;
          _rasterThreadTimeMs = 24.3;
          _droppedFramesCount += 1;
          _totalFramesMeasured += 2;
          break;
      }
    });
  }

  void _resetMetrics() {
    setState(() {
      _simulationMode = WorkloadSimulationType.optimized;
      _uiThreadTimeMs = 4.2;
      _rasterThreadTimeMs = 3.8;
      _droppedFramesCount = 0;
      _totalFramesMeasured = 1240;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalFrameTime = _uiThreadTimeMs + _rasterThreadTimeMs;
    final isJank = totalFrameTime > 16.6;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 60: Performance & Hardening'),
        backgroundColor: const Color(0xFF6C5CE7),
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
                      Icon(Icons.speed, color: Color(0xFF55EFC4)),
                      SizedBox(width: 8),
                      Text(
                        '16.6ms Frame Budget & Release Hardening',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'To hit a rock-solid 60 FPS, every frame has exactly 16.6ms to build, layout, '
                    'and paint across both the UI and Raster threads. On 120 FPS high-refresh '
                    'screens, that drops to 8.33ms. Understanding frame budgets and release obfuscation '
                    'separates junior coders from production systems engineers.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Live Frame Timing Telemetry Card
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
                        'Frame Timing Telemetry',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isJank ? Colors.red : Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isJank ? 'JANK DETECTED' : 'SMOOTH 60/120 FPS',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // UI Thread Latency Bar
                  _buildThreadBar(
                    title: 'UI Thread (Dart Build & Layout)',
                    timeMs: _uiThreadTimeMs,
                    budgetMs: 16.6,
                    color: _uiThreadTimeMs > 16.6 ? Colors.red : const Color(0xFF0984E3),
                  ),
                  const SizedBox(height: 10),

                  // Raster Thread Latency Bar
                  _buildThreadBar(
                    title: 'Raster Thread (GPU Painting & Shaders)',
                    timeMs: _rasterThreadTimeMs,
                    budgetMs: 16.6,
                    color: _rasterThreadTimeMs > 16.6 ? Colors.red : const Color(0xFF6C5CE7),
                  ),
                  const Divider(height: 24),

                  // Aggregated Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetricTile('Total Frame Time', '${totalFrameTime.toStringAsFixed(1)} ms', isJank ? Colors.red : Colors.green),
                      _buildMetricTile('Dropped Frames', '$_droppedFramesCount', _droppedFramesCount > 0 ? Colors.orange : Colors.grey),
                      _buildMetricTile('FPS Performance', isJank ? '~32 FPS' : '60+ FPS', isJank ? Colors.red : Colors.green),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Workload Simulation Selector
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Inject Workload Scenarios',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Simulate performance bottlenecks to observe how threads react:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        key: const Key('btn_workload_optimized'),
                        onPressed: () => _applySimulation(WorkloadSimulationType.optimized),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Optimized (RepaintBoundary)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _simulationMode == WorkloadSimulationType.optimized ? Colors.green : Colors.grey.shade200,
                          foregroundColor: _simulationMode == WorkloadSimulationType.optimized ? Colors.white : Colors.black87,
                        ),
                      ),
                      ElevatedButton.icon(
                        key: const Key('btn_workload_ui_blocking'),
                        onPressed: () => _applySimulation(WorkloadSimulationType.uiThreadBlocking),
                        icon: const Icon(Icons.warning_amber_rounded, size: 18),
                        label: const Text('Heavy Sync build() (UI Jank)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _simulationMode == WorkloadSimulationType.uiThreadBlocking ? Colors.redAccent : Colors.grey.shade200,
                          foregroundColor: _simulationMode == WorkloadSimulationType.uiThreadBlocking ? Colors.white : Colors.black87,
                        ),
                      ),
                      ElevatedButton.icon(
                        key: const Key('btn_workload_raster_jank'),
                        onPressed: () => _applySimulation(WorkloadSimulationType.rasterOffscreenLayer),
                        icon: const Icon(Icons.layers_clear, size: 18),
                        label: const Text('Un-cached saveLayer (GPU Jank)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _simulationMode == WorkloadSimulationType.rasterOffscreenLayer ? Colors.deepOrange : Colors.grey.shade200,
                          foregroundColor: _simulationMode == WorkloadSimulationType.rasterOffscreenLayer ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    key: const Key('btn_reset_metrics'),
                    onPressed: _resetMetrics,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Reset Frame Counters'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Release Hardening Checklist Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_user_outlined, color: Color(0xFF6C5CE7)),
                      SizedBox(width: 8),
                      Text(
                        'Production Release Hardening Checklist',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Essential checkboxes before publishing to Google Play or Apple App Store:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Divider(height: 20),
                  ..._hardeningChecklist.entries.map((entry) {
                    return CheckboxListTile(
                      value: entry.value,
                      dense: true,
                      title: Text(entry.key, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      onChanged: (val) {
                        setState(() {
                          _hardeningChecklist[entry.key] = val ?? false;
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Production Recipe Code Card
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
                        'Performance & Hardening Commands',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '// 1. Listen to real-time frame timings in production:\n'
                    'WidgetsBinding.instance.addTimingsCallback((timings) {\n'
                    '  for (final timing in timings) {\n'
                    '    if (timing.totalSpan.inMilliseconds > 16) {\n'
                    '      Analytics.logJankFrame(timing.buildDuration, timing.rasterDuration);\n'
                    '    }\n'
                    '  }\n'
                    '});\n\n'
                    '// 2. Production Obfuscation & Size Analysis:\n'
                    'flutter build appbundle --release \\\n'
                    '  --obfuscate \\\n'
                    '  --split-debug-info=./build/symbols \\\n'
                    '  --analyze-size',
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

  Widget _buildThreadBar({
    required String title,
    required double timeMs,
    required double budgetMs,
    required Color color,
  }) {
    final fraction = (timeMs / budgetMs).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            Text('${timeMs.toStringAsFixed(1)} ms / 16.6ms', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: fraction,
          color: color,
          backgroundColor: Colors.grey.shade200,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ],
    );
  }
}
