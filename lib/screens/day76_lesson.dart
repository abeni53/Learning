import 'package:flutter/material.dart';

class Day76LessonView extends StatefulWidget {
  const Day76LessonView({super.key});
  @override
  State<Day76LessonView> createState() => _Day76LessonViewState();
}

class _Day76LessonViewState extends State<Day76LessonView> {
  int _selectedComparison = 0;
  static const _comparisons = ['Over-fetching', 'Under-fetching', 'Real-time'];
  static const _compDescs = [
    'REST: GET /users/1 returns 30 fields, you need 3.\nGraphQL: query { user(id:1) { name avatar } } — only what you asked.',
    'REST: 3 round-trips: /user, /posts, /comments.\nGraphQL: 1 query nests user → posts → comments in a single request.',
    'REST: Polling every 5s or complex WebSocket setup.\nGraphQL: subscription { onMessage { text sender } } — built-in real-time.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 76 · GraphQL & Subscriptions')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFF1A1A2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('🔗 GraphQL in Flutter', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 8),
          Text('• graphql_flutter: Query, Mutation, Subscription widgets\n• Queries fetch exactly the fields you need\n• Mutations with optimistic UI updates\n• Subscriptions: WebSocket-based real-time data\n• Normalized cache: automatic entity dedup\n• Code-gen: graphql_codegen for type-safe Dart', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
        ]))),
        const SizedBox(height: 16),
        Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('⚡ REST vs GraphQL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(_comparisons.length, (i) {
            final selected = i == _selectedComparison;
            return ChoiceChip(label: Text(_comparisons[i]), selected: selected, selectedColor: const Color(0xFF0175C2), labelStyle: TextStyle(color: selected ? Colors.white : null), onSelected: (_) => setState(() => _selectedComparison = i));
          })),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.indigo.withAlpha(20), borderRadius: BorderRadius.circular(8)), child: Text(_compDescs[_selectedComparison], style: const TextStyle(fontSize: 13, height: 1.4))),
        ]))),
        const SizedBox(height: 16),
        Card(color: const Color(0xFF1E1E2E), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('📋 GraphQL Client Setup', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15)),
          SizedBox(height: 10),
          SelectableText('final httpLink = HttpLink(\n  \'https://api.example.com/graphql\',\n);\nfinal wsLink = WebSocketLink(\n  \'wss://api.example.com/graphql\',\n);\n\nfinal link = Link.split(\n  (request) => request.isSubscription,\n  wsLink, httpLink,\n);\n\nfinal client = GraphQLClient(\n  link: link,\n  cache: GraphQLCache(store: HiveStore()),\n);', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent, height: 1.5)),
        ]))),
        const SizedBox(height: 24),
      ]),
    );
  }
}
