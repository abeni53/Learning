import 'package:flutter/material.dart';

class Day74LessonView extends StatefulWidget {
  const Day74LessonView({super.key});
  @override
  State<Day74LessonView> createState() => _Day74LessonViewState();
}

class _Day74LessonViewState extends State<Day74LessonView> {
  int _selectedPattern = 0;
  int _selectedAnti = 0;

  static const _patterns = ['Repository', 'Observer', 'Strategy', 'Factory'];
  static const _patternDescs = [
    'Problem: Widget calls http.get directly.\nFix: Abstract behind UserRepository interface — swap real/mock easily for tests.',
    'Problem: Polling server every 5s for updates.\nFix: Use StreamController + StreamBuilder for reactive push updates.',
    'Problem: Giant switch() for auth providers.\nFix: Define AuthStrategy interface, inject GoogleAuth / AppleAuth at runtime.',
    'Problem: Repeated widget config scattered across screens.\nFix: ThemeCardFactory.primary() / .danger() encapsulates consistent styling.',
  ];
  static const _antiPatterns = ['God Widget', 'setState Tsunami', 'String Typing'];
  static const _antiDescs = [
    '❌ A single 800-line StatefulWidget doing everything.\n✅ Split into focused composable widgets: HeaderBar, ContentList, ActionSheet.',
    '❌ 15 setState() calls scattered across async callbacks.\n✅ Extract state to a Notifier/Bloc — widget only reads & renders.',
    '❌ Passing route names, event types as raw strings.\n✅ Use enums (AppRoute.home) or sealed classes for type safety.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 74 · Design Patterns')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFF1A1A2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('🏗️ Flutter Design Patterns', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          Text('• Repository: abstract data source behind a clean interface\n• Singleton: use sparingly — prefer DI with Riverpod/get_it\n• Observer: Streams, ChangeNotifier, ValueNotifier\n• Strategy: swap algorithms at runtime via interfaces\n• Anti-Pattern: God Widget — split into composable pieces\n• Anti-Pattern: setState() tsunami — use Notifier/Bloc', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('✅ Pattern Matcher', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_patterns.length, (i) {
            final selected = i == _selectedPattern;
            return ChoiceChip(label: Text(_patterns[i]), selected: selected, selectedColor: const Color(0xFF00B894), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedPattern = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.green.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_patternDescs[_selectedPattern], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('⚠️ Anti-Pattern Detector', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_antiPatterns.length, (i) {
            final selected = i == _selectedAnti;
            return ChoiceChip(label: Text(_antiPatterns[i]), selected: selected, selectedColor: Colors.redAccent, labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedAnti = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_antiDescs[_selectedAnti], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📋 Repository Pattern Template', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 10),
          SelectableText('abstract class UserRepository {\n  Future<User> getById(String id);\n  Future<void> save(User user);\n}\n\nclass ApiUserRepository implements UserRepository {\n  final Dio _dio;\n  ApiUserRepository(this._dio);\n\n  @override\n  Future<User> getById(String id) async {\n    final res = await _dio.get(\'/users/\$id\');\n    return User.fromJson(res.data);\n  }\n}', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
        ]))),
        const SizedBox(height: 24),
      ]),
    );
  }
}
