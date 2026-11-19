import 'package:flutter/material.dart';

// =====================================================================
// DAY 64: SENIOR FLUTTER SYSTEM DESIGN & INTERVIEW QUESTIONS
// ---------------------------------------------------------------------
// Senior Flutter technical interviews assess more than syntax:
// they test your understanding of Flutter internals (3-Tree reconciliation,
// Event Loops, Microtasks) and your ability to architect scalable mobile
// systems under battery, memory, and network constraints.
//
// Key Senior Concepts:
// 1. The 3 Trees & Element Reconciliation:
//    - Widget Tree (Immutable blueprints, recreated frequently)
//    - Element Tree (Persistent stateful graph holding BuildContext)
//    - RenderObject Tree (Computes layout geometry and draws pixels)
//    - `Widget.canUpdate`: Checks if runtimeType & key match.
// 2. Dart Event Loop Architecture:
//    - Microtask Queue runs first before the Event Queue (Futures, I/O, Timers).
// 3. System Design Framework (RADIO Method):
//    - Requirements -> Architecture -> Data Models -> Interface -> Optimizations.
// =====================================================================

class SystemDesignStep {
  final String title;
  final String description;
  final IconData icon;

  const SystemDesignStep({
    required this.title,
    required this.description,
    required this.icon,
  });
}

class InterviewQuestionItem {
  final String category;
  final String question;
  final String shortAnswer;
  final String seniorDeepDive;

  const InterviewQuestionItem({
    required this.category,
    required this.question,
    required this.shortAnswer,
    required this.seniorDeepDive,
  });
}

class Day64LessonView extends StatefulWidget {
  const Day64LessonView({super.key});

  @override
  State<Day64LessonView> createState() => _Day64LessonViewState();
}

class _Day64LessonViewState extends State<Day64LessonView> {
  // Chat Sync Engine Simulation State
  bool _isOffline = true;
  final List<Map<String, String>> _messages = [
    {'id': 'm1', 'text': 'Hey! Did you check the PR?', 'status': 'sent'},
  ];
  final TextEditingController _msgInputController = TextEditingController();

  final List<InterviewQuestionItem> _questions = const [
    InterviewQuestionItem(
      category: 'Flutter Internals',
      question: 'How does Flutter’s 3-Tree reconciliation work?',
      shortAnswer: 'Widgets are lightweight configurations. Elements manage lifecycle and hold BuildContext. RenderObjects handle layout and painting.',
      seniorDeepDive: 'When setState() is called, Flutter walks the Element Tree. For each child, it calls Widget.canUpdate(). If runtimeType and key match, the existing Element and RenderObject are retained and simply updated with the new Widget properties, avoiding expensive re-allocations.',
    ),
    InterviewQuestionItem(
      category: 'Concurrency',
      question: 'Explain Dart’s Microtask Queue vs Event Queue.',
      shortAnswer: 'Dart is single-threaded with two queues. Microtask queue has absolute priority over the Event queue.',
      seniorDeepDive: 'The event loop processes all pending microtasks (scheduleMicrotask, internal stream notifications) before touching the event queue (I/O, timers, user taps, isolate message ports). Starving the microtask queue can freeze the UI thread.',
    ),
    InterviewQuestionItem(
      category: 'System Design',
      question: 'How do you design an offline-first infinite feed (e.g. Instagram/Twitter)?',
      shortAnswer: 'Combine local SQLite/Hive cache as Single Source of Truth with bidirectional pagination and image LRU eviction.',
      seniorDeepDive: '1. UI queries local DB via reactive stream.\n2. Paging controller fetches delta from API and writes directly to local DB.\n3. Automatic LRU eviction on disk prevents exceeding 200MB image cache.\n4. Write operations are queued in a persistent Outbox table with idempotent UUID keys.',
    ),
  ];

  late String _selectedQuestionCategory;
  int _expandedQuestionIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedQuestionCategory = _questions.first.category;
  }

  @override
  void dispose() {
    _msgInputController.dispose();
    super.dispose();
  }

  void _sendSimulatedMessage() {
    final text = _msgInputController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        'id': 'm_${DateTime.now().millisecondsSinceEpoch}',
        'text': text,
        'status': _isOffline ? 'pending' : 'sent',
      });
      _msgInputController.clear();
    });
  }

  void _toggleNetwork() {
    setState(() {
      _isOffline = !_isOffline;
      if (!_isOffline) {
        // Sync pending messages
        for (var i = 0; i < _messages.length; i++) {
          if (_messages[i]['status'] == 'pending') {
            _messages[i] = {..._messages[i], 'status': 'sent'};
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 64: System Design & Interviews'),
        backgroundColor: const Color(0xFF2C3E50),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Card(
            color: const Color(0xFF1E272E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.psychology, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'Senior Interview & System Design',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Distinguish yourself from mid-level candidates. Senior interviews evaluate '
                    'your mastery of Flutter engine internals (reconciliation, event loops) and '
                    'resilient system design (offline sync queues, idempotent mutations, LRU caching).',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Interactive System Design Simulation: Offline-First Chat Sync Engine
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'System Design: Offline Outbox Queue',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _isOffline ? Colors.orange.shade100 : Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _isOffline ? 'OFFLINE (Pending Queue)' : 'ONLINE (Synced)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _isOffline ? Colors.orange.shade900 : Colors.green.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Optimistic UI: Messages are saved immediately to local storage with status "pending". '
                    'When connectivity returns, an outbox worker flushes payloads with idempotent UUIDs.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),

                  // Simulated chat messages window
                  Container(
                    height: 140,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: ListView.builder(
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isPending = msg['status'] == 'pending';

                        return Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isPending ? Colors.amber.shade200 : const Color(0xFF2C3E50),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  msg['text']!,
                                  style: TextStyle(
                                    color: isPending ? Colors.black87 : Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  isPending ? Icons.access_time : Icons.done_all,
                                  size: 14,
                                  color: isPending ? Colors.black54 : Colors.lightBlueAccent,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Input bar
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('input_chat_msg'),
                          controller: _msgInputController,
                          decoration: const InputDecoration(
                            hintText: 'Type a message to test outbox...',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        key: const Key('btn_send_chat_msg'),
                        icon: const Icon(Icons.send, color: Color(0xFF2C3E50)),
                        onPressed: _sendSimulatedMessage,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  OutlinedButton.icon(
                    key: const Key('btn_toggle_network'),
                    onPressed: _toggleNetwork,
                    icon: Icon(_isOffline ? Icons.wifi : Icons.wifi_off),
                    label: Text(_isOffline ? 'Restore Network (Flush Queue)' : 'Simulate Subway Tunnel (Offline)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Technical Interview Questions Flashcards
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Senior Technical Questions & Rubrics',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'High-frequency interview questions asked by Tier-1 engineering teams:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),

                  ..._questions.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final q = entry.value;
                    final isExpanded = idx == _expandedQuestionIndex;

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isExpanded ? const Color(0xFF2C3E50) : Colors.grey.shade300,
                        ),
                      ),
                      child: ExpansionTile(
                        key: Key('question_tile_$idx'),
                        initiallyExpanded: isExpanded,
                        onExpansionChanged: (expanded) {
                          if (expanded) {
                            setState(() => _expandedQuestionIndex = idx);
                          }
                        },
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF2C3E50).withValues(alpha: 0.1),
                          child: Text('${idx + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                        ),
                        title: Text(q.question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        subtitle: Text('Category: ${q.category}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Executive Summary Answer:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF0C2461))),
                                      const SizedBox(height: 4),
                                      Text(q.shortAnswer, style: const TextStyle(fontSize: 12, color: Color(0xFF1E272E))),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Senior Deep-Dive (What Interviewers Grade On):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.green)),
                                      const SizedBox(height: 4),
                                      Text(q.seniorDeepDive, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Senior Interview Preparation Checklist Card
          Card(
            color: const Color(0xFF2D3436),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'The 4-Pillar Senior Interview Formula',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '1. Clarify constraints: "Target DAU? Peak QPS? Offline duration?"\n'
                    '2. State trade-offs upfront: "I choose Riverpod for auto-dispose, but BLoC for event streams."\n'
                    '3. Detail failure modes: "What if the socket drops mid-upload? Let us use exponential backoff."\n'
                    '4. Address scale & battery: "Avoid wake-locks; delegate background work to WorkManager."',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Color(0xFF55EFC4),
                      height: 1.4,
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
}
