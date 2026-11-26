import 'package:flutter/material.dart';

class Day78LessonView extends StatefulWidget {
  const Day78LessonView({super.key});
  @override
  State<Day78LessonView> createState() => _Day78LessonViewState();
}

class _Day78LessonViewState extends State<Day78LessonView> {
  double _screenWidth = 400;
  int _selectedPlatform = 0;
  static const _platforms = ['Mobile', 'Web', 'Desktop'];
  static const _platformDescs = [
    'Navigation: Bottom bar\nInput: Touch, gestures\nStorage: SQLite, SharedPreferences\nDistribution: Play Store / App Store',
    'Navigation: Side rail + breadcrumbs\nInput: Mouse, keyboard\nStorage: IndexedDB, localStorage\nDistribution: URL — no install required',
    'Navigation: Side drawer, menu bar\nInput: Mouse, keyboard shortcuts\nStorage: SQLite, file system\nDistribution: MSIX, DMG, Snap',
  ];

  String get _breakpointLabel => _screenWidth < 600 ? 'Compact (Phone)' : _screenWidth < 840 ? 'Medium (Tablet)' : 'Expanded (Desktop)';
  String get _navStyle => _screenWidth < 600 ? 'BottomNavigationBar' : _screenWidth < 840 ? 'NavigationRail' : 'NavigationRail (extended: true)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 78 · Web & Desktop Adaptation')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFF1A1A2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('🖥️ Multi-Platform Flutter', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          Text('• Responsive breakpoints: compact (<600), medium, expanded (>840)\n• LayoutBuilder + breakpoints → adaptive scaffold\n• Platform detection: kIsWeb, Platform.isWindows\n• Mouse hover, right-click, keyboard shortcuts on desktop\n• Web: SEO with --web-renderer html\n• Conditional imports for platform-specific code', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📐 Responsive Breakpoint Simulator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Slider(key: const Key('width_slider'), value: _screenWidth, min: 320, max: 1200, divisions: 44, label: '${_screenWidth.round()}px', onChanged: (v) => setState(() => _screenWidth = v)),
          const SizedBox(height: 8),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Width: ${_screenWidth.round()}px → $_breakpointLabel', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Navigation: $_navStyle', style: const TextStyle(fontSize: 13)),
          ])),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('📱 Platform Feature Matrix', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_platforms.length, (i) {
            final selected = i == _selectedPlatform;
            return ChoiceChip(label: Text(_platforms[i]), selected: selected, selectedColor: const Color(0xFF0175C2), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedPlatform = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_platformDescs[_selectedPlatform], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📋 Adaptive Scaffold Pattern', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 10),
          SelectableText('Widget build(BuildContext context) {\n  final width = MediaQuery.sizeOf(context).width;\n  if (width >= 840) {\n    return Row(children: [\n      NavigationRail(\n        extended: true,\n        selectedIndex: idx,\n        destinations: _dests,\n      ),\n      Expanded(child: body),\n    ]);\n  }\n  return Scaffold(\n    body: body,\n    bottomNavigationBar: NavigationBar(\n      selectedIndex: idx,\n      destinations: _dests,\n    ),\n  );\n}', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
        ]))),
        const SizedBox(height: 24),
      ]),
    );
  }
}
