import 'package:flutter/material.dart';

// =====================================================================
// DAY 50: ADVANCED MEMORY PROFILING & LEAK PREVENTION
// ---------------------------------------------------------------------
// Halfway mark milestone (Day 50 / 90)!
//
// Flutter apps can suffer from silent memory leaks that cause out-of-memory
// (OOM) crashes on low-end devices.
//
// Top 3 causes of Flutter memory leaks:
// 1. Uncancelled StreamSubscriptions / Timers: Still listening when widget disposes.
// 2. Unclosed Controllers (TextEditingController, AnimationController, ScrollController).
// 3. Static/Global list retention: Holding references to heavy objects/contexts.
//
// In this lesson we master:
// - Simulating memory leaks vs properly disposed resources.
// - Watching memory retention counters in real time.
// - Best practices: cancel in dispose(), using ref.onDispose, WeakReference.
// =====================================================================

class LeakyResource {
  final int id;
  final List<int> heavyPayload; // Simulating 500KB allocation
  LeakyResource(this.id) : heavyPayload = List.filled(50000, 1);
}

// Global list that accidentally retains references (Anti-pattern demonstration)
final List<LeakyResource> _leakedInstances = [];

class Day50LessonView extends StatefulWidget {
  const Day50LessonView({super.key});

  @override
  State<Day50LessonView> createState() => _Day50LessonViewState();
}

class _Day50LessonViewState extends State<Day50LessonView> {
  int _activeTimerCount = 0;
  bool _leakModeActive = false;
  int _createdCount = 0;

  void _spawnResource() {
    _createdCount++;
    if (_leakModeActive) {
      // LEAK BUG: Storing into global list retains memory forever!
      _leakedInstances.add(LeakyResource(_createdCount));
    }
    setState(() {});
  }

  void _clearLeakedMemory() {
    setState(() {
      _leakedInstances.clear();
      _createdCount = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Garbage collector freed retained instances!'),
        backgroundColor: Colors.teal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estimatedMemoryMb = (_leakedInstances.length * 0.4).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 50: Memory & Leak Profiling'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Milestone Banner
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
                      Icon(Icons.stars, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        'Day 50 Milestone: Memory Architecture',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Even with Dart garbage collection, retaining a listener or holding '
                    'a BuildContext in an async gap prevents objects from being garbage collected. '
                    'DevTools Memory view & proper dispose() lifecycle discipline is essential.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Memory Leak Simulator
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Memory Retention Inspector', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMetricBox('Allocated', '$_createdCount objects', Colors.blue),
                      _buildMetricBox('Retained (Leaked)', '${_leakedInstances.length}', _leakedInstances.isEmpty ? Colors.teal : Colors.red),
                      _buildMetricBox('Retained Memory', '~$estimatedMemoryMb MB', _leakedInstances.isEmpty ? Colors.teal : Colors.red),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Simulate Memory Leak Bug'),
                    subtitle: Text(
                      _leakModeActive
                          ? 'Anti-pattern ON: Retaining objects in global list.'
                          : 'Clean mode: Objects dereferenced immediately for GC.',
                      style: TextStyle(fontSize: 12, color: _leakModeActive ? Colors.red : Colors.teal),
                    ),
                    value: _leakModeActive,
                    activeColor: Colors.red,
                    onChanged: (val) => setState(() => _leakModeActive = val),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _spawnResource,
                          icon: const Icon(Icons.add),
                          label: const Text('Allocate Resource'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _leakModeActive ? Colors.red.shade700 : Colors.teal.shade700,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _leakedInstances.isEmpty ? null : _clearLeakedMemory,
                        icon: const Icon(Icons.cleaning_services),
                        label: const Text('Trigger GC / Clean'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Safe Lifecycle Checklist Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Senior Developer Memory Checklist', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  _buildChecklistRow(Icons.check_circle, 'Cancel StreamSubscription in dispose()', Colors.teal),
                  _buildChecklistRow(Icons.check_circle, 'Dispose AnimationControllers & TextControllers', Colors.teal),
                  _buildChecklistRow(Icons.check_circle, 'Avoid passing BuildContext into long-lived closures', Colors.teal),
                  _buildChecklistRow(Icons.check_circle, 'In Riverpod: use ref.onDispose() for cleanup', Colors.teal),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
        ],
      ),
    );
  }

  Widget _buildChecklistRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
