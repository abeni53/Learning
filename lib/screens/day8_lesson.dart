import 'package:flutter/material.dart';

class Day8LessonView extends StatelessWidget {
  const Day8LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.account_tree, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 8: State Management Basics'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- HEADER BANNER ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF009688), Color(0xFF00695C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 8 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Beyond setState() 🚀',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Welcome to Phase 3! Today we learn the limits of setState and how to use ValueNotifier to rebuild only specific parts of your UI.",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT 1: The Problem with setState ---
          _buildConceptCard(
            title: '1. Why move beyond setState?',
            description: 'When you call setState(), Flutter rebuilds the ENTIRE widget. If your widget is massive, this can cause lag. Also, passing state down through multiple widgets (Prop Drilling) gets messy.',
            icon: Icons.warning_amber,
            color: Colors.orange,
            code: '// ❌ Rebuilds the whole screen!\n'
                'setState(() {\n'
                '  _counter++;\n'
                '});',
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 2: ValueNotifier ---
          _buildConceptCard(
            title: '2. ValueNotifier & ValueListenableBuilder',
            description: 'ValueNotifier holds a single piece of data. ValueListenableBuilder listens to it and ONLY rebuilds its specific child when the data changes, not the whole screen!',
            icon: Icons.speed,
            color: Colors.green,
            code: 'final counter = ValueNotifier<int>(0);\n\n'
                'ValueListenableBuilder<int>(\n'
                '  valueListenable: counter,\n'
                '  builder: (context, value, child) {\n'
                '    // ✅ ONLY this text rebuilds!\n'
                '    return Text("\$value");\n'
                '  },\n'
                ')\n\n'
                '// Update data (no setState needed!)\n'
                'counter.value++;',
          ),
          const SizedBox(height: 24),

          // --- LIVE DEMO ---
          const Text(
            '🎮 Interactive Demo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const _ValueNotifierDemo(),
          const SizedBox(height: 24),

          // --- CHALLENGE ---
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.workspace_premium, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        '🎯 Day 8 Challenge',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Look at the code for the Interactive Demo in lib/screens/day8_lesson.dart.\n\n'
                    'Notice how we update `_score.value += 10;` without ever calling setState()? '
                    'Try adding a "Reset" button to the demo that sets `_score.value = 0;` and watch it automatically update the UI!',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConceptCard({
    required String title,
    required String description,
    required String code,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: color.withAlpha(40), child: Icon(icon, color: color)),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
              ],
            ),
            const SizedBox(height: 12),
            Text(description, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                code,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------
// LIVE DEMO WIDGET (Using ValueNotifier)
// ----------------------------------------------------------------------
class _ValueNotifierDemo extends StatefulWidget {
  const _ValueNotifierDemo();

  @override
  State<_ValueNotifierDemo> createState() => _ValueNotifierDemoState();
}

class _ValueNotifierDemoState extends State<_ValueNotifierDemo> {
  // 1. Create the Notifier
  final ValueNotifier<int> _score = ValueNotifier<int>(0);

  @override
  void dispose() {
    // 2. ALWAYS dispose it to prevent memory leaks!
    _score.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Notice how this whole Card does NOT rebuild when the score changes!
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Player Score', style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 16),
            
            // 3. Listen to the Notifier
            ValueListenableBuilder<int>(
              valueListenable: _score,
              builder: (context, currentScore, child) {
                // ONLY this specific text widget rebuilds!
                return Text(
                  currentScore.toString(),
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.tealAccent),
                );
              },
            ),
            
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    // 4. Update the value (No setState needed!)
                    _score.value += 10;
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add 10 Points'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
