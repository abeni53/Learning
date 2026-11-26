import 'package:flutter/material.dart';

class Day73LessonView extends StatefulWidget {
  const Day73LessonView({super.key});
  @override
  State<Day73LessonView> createState() => _Day73LessonViewState();
}

class _Day73LessonViewState extends State<Day73LessonView> {
  int _selectedCurve = 0;
  int _selectedType = 0;

  static const _curves = ['easeInOut', 'elasticOut', 'bounceOut', 'linear'];
  static const _curveDescs = [
    'Smooth acceleration & deceleration — default for most UI.',
    'Overshoots target then springs back — great for playful UIs.',
    'Bounces at the end like a dropped ball — attention grabbers.',
    'Constant speed — only for progress bars or infinite spinners.',
  ];
  static const _types = ['Implicit', 'Explicit', 'Hero'];
  static const _typeDescs = [
    'AnimatedContainer, AnimatedOpacity — just change a property and Flutter animates it. Best for simple state-driven transitions.',
    'AnimationController + Tween + CurvedAnimation — full control over timing, sequences, and staggering. Required for complex choreography.',
    'Hero widget with matching tags across routes — automatic shared-element transitions on navigation push/pop.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 73 · Advanced Animations')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFF1A1A2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('🎬 Flutter Motion Design', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          Text('• Implicit (AnimatedContainer) vs Explicit (AnimationController)\n• Staggered animations: Interval + TweenSequence\n• Hero transitions: tag matching across route pushes\n• CustomPainter + AnimationController for physics motion\n• Curves: easeInOutCubic, elasticOut, bounceOut\n• Performance: RepaintBoundary around animated subtrees', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📈 Curve Visualizer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_curves.length, (i) {
            final selected = i == _selectedCurve;
            return ChoiceChip(label: Text(_curves[i]), selected: selected, selectedColor: const Color(0xFF0175C2), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedCurve = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_curveDescs[_selectedCurve], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🎯 Animation Type Decision Tree', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_types.length, (i) {
            final selected = i == _selectedType;
            return ChoiceChip(label: Text(_types[i]), selected: selected, selectedColor: const Color(0xFF6C5CE7), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedType = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.deepPurple.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_typeDescs[_selectedType], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📋 Staggered Animation Pattern', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 10),
          SelectableText('opacity = Tween(begin: 0.0, end: 1.0).animate(\n  CurvedAnimation(\n    parent: controller,\n    curve: Interval(0.0, 0.3, curve: Curves.easeIn),\n  ),\n);\nslide = Tween(\n  begin: Offset(0, 0.3), end: Offset.zero,\n).animate(\n  CurvedAnimation(\n    parent: controller,\n    curve: Interval(0.2, 0.6, curve: Curves.easeOut),\n  ),\n);', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
        ]))),
        const SizedBox(height: 24),
      ]),
    );
  }
}
