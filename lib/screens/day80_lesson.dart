import 'package:flutter/material.dart';

class Day80LessonView extends StatefulWidget {
  const Day80LessonView({super.key});
  @override
  State<Day80LessonView> createState() => _Day80LessonViewState();
}

class _Day80LessonViewState extends State<Day80LessonView> {
  int _selectedConstraint = 0;
  int _selectedMethod = 0;

  static const _constraints = [
    'Tight (min == max)',
    'Loose (0..max)',
    'Unbounded (∞)',
  ];
  static const _constraintDescs = [
    'BoxConstraints.tight(Size(200, 100))\nChild MUST be 200×100. Even if child wants 50×50, parent forces 200×100 (e.g., SizedBox.expand or Scaffold body).',
    'BoxConstraints.loose(Size(300, 200))\nChild may choose any size from 0×0 up to 300×200 (e.g., Center or Align passing loose constraints to its child).',
    'BoxConstraints(maxWidth: double.infinity)\nUsed inside Scrollables (ListView, SingleChildScrollView). If a Column/TextField needs bounded width inside a Row, wrap in Expanded!',
  ];

  static const _methods = [
    'createRenderObject',
    'updateRenderObject',
    'performLayout',
    'paint',
  ];
  static const _methodDescs = [
    'Called ONCE when the Element is mounted. Instantiate your RenderBox subclass here.',
    'Called whenever the Widget rebuilds with new properties. Only call markNeedsLayout() or markNeedsPaint() if values actually changed!',
    'Receives incoming `constraints` and MUST set `size = constraints.constrain(...)`. Lay out children by calling `child.layout(childConstraints, parentUsesSize: true)`.',
    'Draws onto `context.canvas` at `offset`. Never mutate layout state here; call `markNeedsPaint()` to trigger repaint without re-layout.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 80 · Custom RenderObjects')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🎨 Layout Protocol & RenderObjects',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Golden Rule: Constraints go down. Sizes go up. Parent sets position.\n'
                    '• 3 Trees: Widget (config) → Element (lifecycle) → RenderObject (layout/paint)\n'
                    '• LeafRenderObjectWidget vs SingleChildRenderObjectWidget\n'
                    '• RenderBox: implement performLayout() and paint(context, offset)\n'
                    '• markNeedsPaint() skips layout for 60/120fps visual updates',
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
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📐 BoxConstraints Simulator',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_constraints.length, (i) {
                      final selected = i == _selectedConstraint;
                      return ChoiceChip(
                        label: Text(_constraints[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedConstraint = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _constraintDescs[_selectedConstraint],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '⚙️ RenderObject Lifecycle',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_methods.length, (i) {
                      final selected = i == _selectedMethod;
                      return ChoiceChip(
                        label: Text(_methods[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF6C5CE7),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedMethod = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _methodDescs[_selectedMethod],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Custom RenderBox Template',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'class RenderBadge extends RenderBox {\n'
                    '  Color _color;\n'
                    '  RenderBadge(this._color);\n\n'
                    '  set color(Color v) {\n'
                    '    if (_color == v) return;\n'
                    '    _color = v;\n'
                    '    markNeedsPaint();\n'
                    '  }\n\n'
                    '  @override\n'
                    '  void performLayout() {\n'
                    '    size = constraints.constrain(const Size(24, 24));\n'
                    '  }\n\n'
                    '  @override\n'
                    '  void paint(PaintingContext context, Offset offset) {\n'
                    '    context.canvas.drawCircle(\n'
                    '      offset + size.center(Offset.zero),\n'
                    '      size.shortestSide / 2,\n'
                    '      Paint()..color = _color,\n'
                    '    );\n'
                    '  }\n'
                    '}',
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
}
