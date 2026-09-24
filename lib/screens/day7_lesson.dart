import 'package:flutter/material.dart';

class Day7LessonView extends StatefulWidget {
  const Day7LessonView({super.key});

  @override
  State<Day7LessonView> createState() => _Day7LessonViewState();
}

class _Day7LessonViewState extends State<Day7LessonView> {
  // State for AnimatedContainer
  bool _isExpanded = false;

  // State for AnimatedOpacity
  bool _isVisible = true;

  // State for AnimatedCrossFade
  bool _showFirst = true;

  // State for Challenge
  bool _challengeTriggered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.animation, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 7: Implicit Animations'),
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
                colors: [Color(0xFFE91E63), Color(0xFFF06292)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 7 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Magic in Motion ✨',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Learn how to bring your UI to life effortlessly using Flutter's built-in Implicit Animations.",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT 1: AnimatedContainer ---
          _buildConceptCard(
            title: '1. AnimatedContainer',
            description: 'The easiest way to animate! Just change any property (color, size, radius) inside setState(), and it smoothly transitions to the new value automatically.',
            code: 'AnimatedContainer(\n'
                '  duration: Duration(seconds: 1),\n'
                '  width: _isExpanded ? 200 : 100,\n'
                '  color: _isExpanded ? Colors.blue : Colors.red,\n'
                ')',
            demo: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  width: _isExpanded ? 250 : 120,
                  height: _isExpanded ? 150 : 80,
                  decoration: BoxDecoration(
                    color: _isExpanded ? Colors.purple : Colors.indigo,
                    borderRadius: BorderRadius.circular(_isExpanded ? 30 : 10),
                    boxShadow: _isExpanded 
                      ? [BoxShadow(color: Colors.purple.withAlpha(100), blurRadius: 15, spreadRadius: 5)]
                      : [],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _isExpanded ? 'WOW! 🤩' : 'Tap Button',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _isExpanded = !_isExpanded),
                  icon: const Icon(Icons.transform),
                  label: const Text('Animate Container'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 2: AnimatedOpacity ---
          _buildConceptCard(
            title: '2. AnimatedOpacity',
            description: 'Smoothly fade widgets in and out. The widget remains in the layout tree even when invisible (unlike when using an if statement).',
            code: 'AnimatedOpacity(\n'
                '  duration: Duration(milliseconds: 500),\n'
                '  opacity: _isVisible ? 1.0 : 0.0,\n'
                '  child: Text("Ghost Widget"),\n'
                ')',
            demo: Column(
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 600),
                  opacity: _isVisible ? 1.0 : 0.0,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: Colors.teal,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.visibility, color: Colors.white, size: 40),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _isVisible = !_isVisible),
                  icon: Icon(_isVisible ? Icons.visibility_off : Icons.visibility),
                  label: Text(_isVisible ? 'Fade Out' : 'Fade In'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 3: AnimatedCrossFade ---
          _buildConceptCard(
            title: '3. AnimatedCrossFade',
            description: 'Fades between two completely different widgets while resizing automatically if they have different sizes.',
            code: 'AnimatedCrossFade(\n'
                '  duration: Duration(milliseconds: 300),\n'
                '  firstChild: WidgetA(),\n'
                '  secondChild: WidgetB(),\n'
                '  crossFadeState: _showFirst \n'
                '      ? CrossFadeState.showFirst \n'
                '      : CrossFadeState.showSecond,\n'
                ')',
            demo: Column(
              children: [
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 400),
                  firstChild: _buildCrossFadeBox(Colors.orange, Icons.sunny, 'Sunny Day', 120),
                  secondChild: _buildCrossFadeBox(Colors.blueGrey, Icons.nightlight_round, 'Night Time', 180),
                  crossFadeState: _showFirst ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _showFirst = !_showFirst),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Cross Fade'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CHALLENGE SOLUTION ---
          Card(
            color: colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.workspace_premium, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        '🎯 Day 7 Challenge Solution',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'This combines AnimatedContainer and AnimatedOpacity! Tap the Floating Action Button below.',
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      width: _challengeTriggered ? 250 : 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: _challengeTriggered ? Colors.teal : Colors.blueGrey,
                        borderRadius: BorderRadius.circular(_challengeTriggered ? 12 : 30),
                      ),
                      alignment: Alignment.center,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 400),
                        opacity: _challengeTriggered ? 1.0 : 0.0,
                        child: const Text(
                          'Challenge Completed! 🚀',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.clip,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FloatingActionButton(
                      onPressed: () {
                        setState(() {
                          _challengeTriggered = !_challengeTriggered;
                        });
                      },
                      child: Icon(_challengeTriggered ? Icons.close : Icons.play_arrow),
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

  Widget _buildCrossFadeBox(Color color, IconData icon, String text, double width) {
    return Container(
      width: width,
      height: 120,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildConceptCard({
    required String title,
    required String description,
    required String code,
    required Widget demo,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
            const Divider(),
            const SizedBox(height: 8),
            const Text('Live Demo:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 16),
            Center(child: demo),
          ],
        ),
      ),
    );
  }
}
