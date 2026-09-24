import 'package:flutter/material.dart';

/// Day 3 Lesson: Flutter UI & Widgets
class Day3LessonView extends StatefulWidget {
  const Day3LessonView({super.key});

  @override
  State<Day3LessonView> createState() => _Day3LessonViewState();
}

class _Day3LessonViewState extends State<Day3LessonView> {
  int _activeDemo = -1; // -1 = none selected

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.widgets, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 3: Flutter UI & Widgets'),
          ],
        ),
        backgroundColor: colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- HEADER BANNER ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE65100), Color(0xFFBF360C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Chip(
                  label: Text('Day 3 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Flutter UI & Widget Tree',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  'Master the 5 essential layout widgets: Column, Row, Stack, Container & Expanded. Build real UIs!',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT 1: COLUMN ---
          _buildConceptCard(
            index: 0,
            icon: Icons.view_column_outlined,
            title: '1. Column — Vertical Layout (↓)',
            subtitle: 'Children stack top to bottom',
            color: Colors.blue,
            explanation: 'Column arranges its children in a VERTICAL line. Use mainAxisAlignment to control vertical spacing and crossAxisAlignment to control horizontal alignment.',
            codeSnippet: 'Column(\n  mainAxisAlignment:\n      MainAxisAlignment.center,\n  children: [\n    Text("First"),\n    SizedBox(height: 8),\n    Text("Second"),\n  ],\n)',
            demo: _buildColumnDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 2: ROW ---
          _buildConceptCard(
            index: 1,
            icon: Icons.table_rows_outlined,
            title: '2. Row — Horizontal Layout (→)',
            subtitle: 'Children sit side by side',
            color: Colors.teal,
            explanation: 'Row arranges children HORIZONTALLY. Use mainAxisAlignment.spaceBetween to spread items evenly, or .center to group them in the middle.',
            codeSnippet: 'Row(\n  mainAxisAlignment:\n      MainAxisAlignment.spaceBetween,\n  children: [\n    Icon(Icons.home),\n    Icon(Icons.search),\n  ],\n)',
            demo: _buildRowDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 3: CONTAINER ---
          _buildConceptCard(
            index: 2,
            icon: Icons.check_box_outline_blank,
            title: '3. Container — The Styled Box',
            subtitle: 'Padding, margin, decoration, size',
            color: Colors.purple,
            explanation: 'Container is the most versatile single-child widget. Use it to add padding, margin, background colors, gradients, borders, rounded corners, and shadows around any child widget.',
            codeSnippet: 'Container(\n  padding: EdgeInsets.all(16),\n  decoration: BoxDecoration(\n    color: Colors.blue,\n    borderRadius: BorderRadius.circular(12),\n  ),\n  child: Text("Styled!"),\n)',
            demo: _buildContainerDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 4: STACK ---
          _buildConceptCard(
            index: 3,
            icon: Icons.layers,
            title: '4. Stack — Overlapping Layers',
            subtitle: 'Widgets on top of each other',
            color: Colors.orange,
            explanation: 'Stack places widgets ON TOP of each other like layers. The first child is at the bottom, the last is on top. Use Positioned to place children at exact coordinates.',
            codeSnippet: 'Stack(\n  children: [\n    Container(color: Colors.blue),\n    Positioned(\n      bottom: 10, right: 10,\n      child: Text("Overlay"),\n    ),\n  ],\n)',
            demo: _buildStackDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 5: EXPANDED ---
          _buildConceptCard(
            index: 4,
            icon: Icons.expand,
            title: '5. Expanded & Flexible',
            subtitle: 'Fill remaining space proportionally',
            color: Colors.green,
            explanation: 'Expanded forces a child to fill ALL remaining space. With flex values, you can split space proportionally (e.g., 2:1 ratio).',
            codeSnippet: 'Row(\n  children: [\n    Expanded(\n      flex: 2,\n      child: Container(color: blue),\n    ),\n    Expanded(\n      flex: 1,\n      child: Container(color: green),\n    ),\n  ],\n)',
            demo: _buildExpandedDemo(),
          ),
          const SizedBox(height: 24),

          // --- MINI PROJECT: USER PROFILE CARD ---
          const Text('🏗️ Mini Project: Profile Card', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('All 5 concepts combined into a real widget:', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          _buildProfileCardProject(),
          const SizedBox(height: 24),

          // --- DAILY TASK ---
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
                      Text('🎯 Day 3 Challenge', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Try modifying the Profile Card above:\n'
                    '1. Change the gradient colors\n'
                    '2. Add a 4th stat (e.g., "Followers")\n'
                    '3. Swap Row ↔ Column and observe the difference',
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
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String explanation,
    required String codeSnippet,
    required Widget demo,
  }) {
    bool isExpanded = _activeDemo == index;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            subtitle: Text(subtitle),
            trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
            onTap: () {
              setState(() => _activeDemo = isExpanded ? -1 : index);
            },
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(8)),
                    child: Text(explanation, style: const TextStyle(fontSize: 13)),
                  ),
                  const SizedBox(height: 12),
                  const Text('Code:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(8)),
                    child: Text(codeSnippet, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent)),
                  ),
                  const SizedBox(height: 12),
                  const Text('Live Result:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(border: Border.all(color: color.withAlpha(100)), borderRadius: BorderRadius.circular(8)),
                    child: demo,
                  ),
                ],
              ),
            ),
            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildColumnDemo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(padding: const EdgeInsets.all(8), color: Colors.blue.withAlpha(80), child: const Text('Item 1 (top)')),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.all(8), color: Colors.blue.withAlpha(120), child: const Text('Item 2 (middle)')),
      ],
    );
  }

  Widget _buildRowDemo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildIconLabel(Icons.home, 'Home', Colors.teal),
        _buildIconLabel(Icons.search, 'Search', Colors.teal),
        _buildIconLabel(Icons.person, 'Profile', Colors.teal),
      ],
    );
  }

  Widget _buildIconLabel(IconData icon, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ],
    );
  }

  Widget _buildContainerDemo() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Colors.purple, Colors.deepPurple]),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Text('Styled Container ✨', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStackDemo() {
    return SizedBox(
      height: 100,
      child: Stack(
        children: [
          Container(decoration: BoxDecoration(color: Colors.orange.withAlpha(50), borderRadius: BorderRadius.circular(12))),
          const Center(child: Text('Background Layer', style: TextStyle(color: Colors.orange))),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(8)),
              child: const Text('TOP', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedDemo() {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              alignment: Alignment.center,
              color: Colors.green.withAlpha(150),
              child: const Text('flex: 2 (2/3)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: 1,
            child: Container(
              alignment: Alignment.center,
              color: Colors.lightGreen.withAlpha(150),
              child: const Text('flex: 1 (1/3)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCardProject() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 90,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 60,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    gradient: LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF1565C0)]),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 20,
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 25,
                      backgroundColor: const Color(0xFF1565C0),
                      child: const Text('AV', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Alex Vance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                SizedBox(height: 2),
                Text('Flutter Developer • Day 3', style: TextStyle(color: Colors.white60, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildStat('Projects', '3'),
                _buildStat('Skills', '8'),
                _buildStat('Days', '3/90'),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
        ],
      ),
    );
  }
}
