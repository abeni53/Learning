import 'dart:async';
import 'package:flutter/material.dart';

class Day65LessonView extends StatefulWidget {
  const Day65LessonView({super.key});

  @override
  State<Day65LessonView> createState() => _Day65LessonViewState();
}

class _Day65LessonViewState extends State<Day65LessonView> {
  // ── Challenge data ──────────────────────────────────────────────────
  static const _challenges = <Map<String, dynamic>>[
    {
      'title': 'Widget Tree Depth Counter',
      'difficulty': 'Easy',
      'timeLimit': 10,
      'description':
          'Given a nested widget tree, calculate its maximum depth.\n'
          'Input: a tree where each node has children.\n'
          'Output: an integer representing the deepest level.',
      'hint': 'Use DFS recursion. Base case: leaf node → depth 1.',
      'solution': '''int maxDepth(TreeNode? node) {
  if (node == null) return 0;
  int best = 0;
  for (final child in node.children) {
    best = max(best, maxDepth(child));
  }
  return best + 1;
}
// Time: O(n) · Space: O(h) call-stack''',
      'complexity': 'O(n) time · O(h) space',
    },
    {
      'title': 'LRU Cache for Image Widgets',
      'difficulty': 'Medium',
      'timeLimit': 20,
      'description':
          'Implement an LRU cache with capacity k.\n'
          'get(key) → value or -1.\n'
          'put(key, value) evicts least-recently used if full.',
      'hint': 'Combine a HashMap with a doubly-linked list for O(1) ops.',
      'solution': '''class LRUCache {
  final int capacity;
  final _map = <int, _Node>{};
  final _head = _Node(0, 0); // sentinel
  final _tail = _Node(0, 0); // sentinel

  LRUCache(this.capacity) {
    _head.next = _tail;
    _tail.prev = _head;
  }

  int get(int key) {
    final node = _map[key];
    if (node == null) return -1;
    _moveToHead(node);
    return node.value;
  }

  void put(int key, int value) {
    if (_map.containsKey(key)) {
      _map[key]!.value = value;
      _moveToHead(_map[key]!);
    } else {
      final node = _Node(key, value);
      _map[key] = node;
      _addToHead(node);
      if (_map.length > capacity) {
        final lru = _tail.prev!;
        _remove(lru);
        _map.remove(lru.key);
      }
    }
  }
}
// O(1) get & put''',
      'complexity': 'O(1) get & put',
    },
    {
      'title': 'Scroll-Position State Restore',
      'difficulty': 'Medium',
      'timeLimit': 15,
      'description':
          'Design a PageStorageBucket that persists and restores '
          'scroll offsets across route pops.\n'
          'Handle nested scrollables sharing a storage key.',
      'hint':
          'Use a Map<StorageKey, double> and attach to ScrollController.initialScrollOffset.',
      'solution': '''class OffsetBucket {
  final _store = <String, double>{};

  void save(String key, double offset) =>
      _store[key] = offset;

  double restore(String key) =>
      _store[key] ?? 0.0;

  ScrollController controllerFor(String key) =>
      ScrollController(
        initialScrollOffset: restore(key),
      )..addListener(() {
          save(key, /* controller.offset */0.0);
        });
}''',
      'complexity': 'O(1) save/restore',
    },
    {
      'title': 'Flatten Nested Sliver Groups',
      'difficulty': 'Hard',
      'timeLimit': 25,
      'description':
          'You receive a tree of section groups, each containing '
          'items or nested sub-groups.\n'
          'Flatten into a single ordered list preserving DFS order, '
          'annotating each item with its section path.',
      'hint':
          'Iterative DFS with an explicit stack avoids call-stack overflow for deep trees.',
      'solution': '''List<FlatItem> flatten(SectionGroup root) {
  final result = <FlatItem>[];
  final stack = <(SectionGroup, List<String>)>[
    (root, [root.title])
  ];

  while (stack.isNotEmpty) {
    final (group, path) = stack.removeLast();
    for (final child in group.children.reversed) {
      if (child is SectionGroup) {
        stack.add((child, [...path, child.title]));
      } else {
        result.add(FlatItem(child, path));
      }
    }
  }
  return result;
}
// O(n) time · O(n) space''',
      'complexity': 'O(n) time · O(n) space',
    },
  ];

  int _currentChallenge = 0;
  bool _showHint = false;
  bool _showSolution = false;
  bool _timerRunning = false;
  int _secondsRemaining = 0;
  Timer? _timer;
  String _selectedApproach = '';

  // ── Lifecycle ───────────────────────────────────────────────────────
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ── Timer ───────────────────────────────────────────────────────────
  void _startTimer() {
    _timer?.cancel();
    final limit =
        _challenges[_currentChallenge]['timeLimit'] as int;
    setState(() {
      _secondsRemaining = limit * 60;
      _timerRunning = true;
      _showHint = false;
      _showSolution = false;
      _selectedApproach = '';
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsRemaining <= 1) {
        _timer?.cancel();
        setState(() {
          _timerRunning = false;
          _secondsRemaining = 0;
        });
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _timerRunning = false);
  }

  // ── Navigation ──────────────────────────────────────────────────────
  void _goToChallenge(int index) {
    _timer?.cancel();
    setState(() {
      _currentChallenge = index;
      _timerRunning = false;
      _secondsRemaining = 0;
      _showHint = false;
      _showSolution = false;
      _selectedApproach = '';
    });
  }

  // ── Build ───────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final challenge = _challenges[_currentChallenge];
    final difficulty = challenge['difficulty'] as String;
    final diffColor = switch (difficulty) {
      'Easy' => Colors.green,
      'Medium' => Colors.orange,
      'Hard' => Colors.redAccent,
      _ => Colors.grey,
    };
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 65 · Live Coding Challenges'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Concept card ──────────────────────────────────────────
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🧠 Live Coding Interview Patterns',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '1. Clarify → restate the problem in your own words\n'
                    '2. Examples → walk through 2-3 concrete inputs/outputs\n'
                    '3. Brute force → state the naive approach and its cost\n'
                    '4. Optimise → improve with better data structures\n'
                    '5. Code → write clean, testable code\n'
                    '6. Verify → dry-run with an edge case',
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

          // ── Challenge selector chips ──────────────────────────────
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_challenges.length, (i) {
              final c = _challenges[i];
              final selected = i == _currentChallenge;
              return ChoiceChip(
                label: Text(
                  'Q${i + 1}: ${c['difficulty']}',
                  style: TextStyle(
                    color: selected ? Colors.white : null,
                    fontWeight: selected ? FontWeight.bold : null,
                  ),
                ),
                selected: selected,
                selectedColor: const Color(0xFF0175C2),
                onSelected: (_) => _goToChallenge(i),
              );
            }),
          ),

          const SizedBox(height: 16),

          // ── Challenge card ────────────────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          challenge['title'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          difficulty,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                        backgroundColor: diffColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    challenge['description'] as String,
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 16),

                  // Timer row
                  Row(
                    children: [
                      Icon(
                        Icons.timer,
                        color: _timerRunning
                            ? Colors.orangeAccent
                            : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _timerRunning
                            ? '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}'
                            : '${challenge['timeLimit']} min limit',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _timerRunning && _secondsRemaining < 60
                              ? Colors.redAccent
                              : null,
                        ),
                      ),
                      const Spacer(),
                      if (!_timerRunning)
                        ElevatedButton.icon(
                          key: const Key('start_timer'),
                          onPressed: _startTimer,
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text('Start'),
                        )
                      else
                        OutlinedButton.icon(
                          key: const Key('stop_timer'),
                          onPressed: _stopTimer,
                          icon: const Icon(Icons.stop, size: 18),
                          label: const Text('Stop'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── Approach selector ─────────────────────────────────────
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Approach',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _approachChip('Brute Force'),
                      _approachChip('HashMap'),
                      _approachChip('DFS / BFS'),
                      _approachChip('Two Pointers'),
                    ],
                  ),
                  if (_selectedApproach.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: Colors.green, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Selected: $_selectedApproach',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── Hint toggle ───────────────────────────────────────────
          OutlinedButton.icon(
            key: const Key('toggle_hint'),
            onPressed: () => setState(() => _showHint = !_showHint),
            icon: Icon(_showHint ? Icons.visibility_off : Icons.lightbulb),
            label: Text(_showHint ? 'Hide Hint' : 'Show Hint'),
          ),
          if (_showHint)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Card(
                color: Colors.amber.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb,
                          color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          challenge['hint'] as String,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 8),

          // ── Solution toggle ───────────────────────────────────────
          ElevatedButton.icon(
            key: const Key('toggle_solution'),
            onPressed: () =>
                setState(() => _showSolution = !_showSolution),
            icon: Icon(_showSolution ? Icons.code_off : Icons.code),
            label:
                Text(_showSolution ? 'Hide Solution' : 'Reveal Solution'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0175C2),
              foregroundColor: Colors.white,
            ),
          ),
          if (_showSolution) ...[
            const SizedBox(height: 8),
            Card(
              color: const Color(0xFF1E1E2E),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(
                      challenge['solution'] as String,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Colors.greenAccent,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '⏱ ${challenge['complexity']}',
                        style: const TextStyle(
                          color: Colors.cyanAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // ── Production recipe ─────────────────────────────────────
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Interview Day Checklist',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '✅ Ask clarifying questions before coding\n'
                    '✅ State brute-force first, then optimise\n'
                    '✅ Talk through your thought process aloud\n'
                    '✅ Write clean code — real variable names\n'
                    '✅ Analyse time & space complexity\n'
                    '✅ Test with edge cases (empty, single, large)\n'
                    '✅ Mention Flutter-specific patterns (keys, const)\n'
                    '✅ Ask about follow-ups proactively',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.6,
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

  Widget _approachChip(String label) {
    final selected = _selectedApproach == label;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: const Color(0xFF0175C2),
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
      ),
      onSelected: (_) => setState(() => _selectedApproach = label),
    );
  }
}
