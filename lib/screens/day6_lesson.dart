import 'package:flutter/material.dart';

class Day6LessonView extends StatelessWidget {
  const Day6LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.route, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 6: Navigation & Routing'),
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
                colors: [Color(0xFF673AB7), Color(0xFF9C27B0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 6 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Moving Between Screens',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  'Learn how to use Navigator.push and Navigator.pop to move users through your app.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CORE CONCEPTS ---
          const Text(
            '🧭 The Navigator Stack',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Flutter uses a "Stack" (like a stack of plates) to manage screens. '
            'When you move to a new screen, you PUSH it onto the stack. '
            'When you go back, you POP it off the stack.',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 20),

          // Demo 1: PUSH
          _buildActionCard(
            context,
            icon: Icons.upload,
            title: '1. Navigator.push()',
            description: 'Moves the user forward to a completely new screen.',
            code: "Navigator.push(\n"
                "  context,\n"
                "  MaterialPageRoute(builder: (context) => NextScreen()),\n"
                ");",
            buttonText: 'Try Push (Go to Demo Screen)',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const _DemoScreen1()),
              );
            },
          ),
          const SizedBox(height: 16),

          // Demo 2: POP
          _buildActionCard(
            context,
            icon: Icons.download,
            title: '2. Navigator.pop()',
            description: 'Removes the current screen and goes back to the previous one (like pressing the Android back button).',
            code: "Navigator.pop(context);",
            buttonText: 'Try Pop (Go back to Dashboard)',
            onPressed: () {
              // This will pop Day6 completely, taking us back to the Dashboard
              Navigator.pop(context); 
            },
          ),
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
                        '🎯 Day 6 Challenge',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Did you notice our BottomNavigationBar in main.dart was getting too crowded with 7 tabs? \n\n'
                    'As a challenge, I have ALREADY restructured our app to use Navigation!\n\n'
                    'Now, main.dart only has 3 main tabs (Lessons, Roadmap, Tracker), and tapping a lesson PUSHES this screen onto the stack. When you tap the Back arrow in the AppBar, it POPS it!\n\n'
                    'Review the code in main.dart and lessons_dashboard.dart to see it in action.',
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

  Widget _buildActionCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required String code,
    required String buttonText,
    required VoidCallback onPressed,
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
                Icon(icon, color: Colors.blueAccent),
                const SizedBox(width: 12),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 8),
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
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onPressed,
              child: Text(buttonText),
            ),
          ],
        ),
      ),
    );
  }
}

// A simple dummy screen to push to
class _DemoScreen1 extends StatelessWidget {
  const _DemoScreen1();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo Screen')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
            const SizedBox(height: 16),
            const Text('You successfully PUSHED a new screen!', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.arrow_back),
              label: const Text('Now POP to go back'),
              onPressed: () {
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}
