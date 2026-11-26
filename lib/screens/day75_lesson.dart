import 'package:flutter/material.dart';

class Day75LessonView extends StatefulWidget {
  const Day75LessonView({super.key});
  @override
  State<Day75LessonView> createState() => _Day75LessonViewState();
}

class _Day75LessonViewState extends State<Day75LessonView> {
  int _selectedModule = 0;
  static const _modules = ['app_shell', 'feature_auth', 'feature_checkout', 'core'];
  static const _moduleDescs = [
    'Depends on: core, auth, checkout, profile\nRole: Top-level routing & scaffold — the thin orchestration layer.',
    'Depends on: core\nExports: AuthRepository, LoginPage, SignUpPage\nOwns: token storage, session lifecycle.',
    'Depends on: core, feature_auth (interface only)\nExports: CartBloc, CheckoutPage\nOwns: payment flow, order confirmation.',
    'Depends on: nothing\nExports: Theme, ApiClient, shared models, extensions\nRule: Never import feature packages.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 75 · Modular Architecture')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFF1A1A2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📦 Mono-Repo & Feature Modules', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          Text('• Melos: manage multi-package Dart/Flutter mono-repos\n• Feature modules: auth/, checkout/, profile/ as packages\n• Dependency inversion: features depend on abstractions\n• Shared kernel: models, utils, theme in a core/ package\n• Build-time benefits: only rebuild changed packages\n• melos bootstrap, melos run test, melos version', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🗺️ Module Dependency Mapper', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_modules.length, (i) {
            final selected = i == _selectedModule;
            return ChoiceChip(label: Text(_modules[i]), selected: selected, selectedColor: const Color(0xFF0175C2), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedModule = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_moduleDescs[_selectedModule], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📋 Melos melos.yaml', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 10),
          SelectableText('name: my_workspace\npackages:\n  - apps/**\n  - packages/**\n\nscripts:\n  analyze:\n    run: melos exec -- dart analyze --fatal-infos\n  test:\n    run: melos exec -- flutter test\n    select-package:\n      dir-exists: test\n  format:\n    run: melos exec -- dart format --set-exit-if-changed .', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
        ]))),
        const SizedBox(height: 24),
      ]),
    );
  }
}
