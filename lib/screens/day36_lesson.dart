import 'dart:math';

import 'package:flutter/foundation.dart' show shortHash;
import 'package:flutter/material.dart';

// =====================================================================
// DAY 36: KEYS, BuildContext & THE THREE TREES
// ---------------------------------------------------------------------
// Flutter keeps three trees in sync:
//
//   Widget        a cheap, immutable DESCRIPTION. Recreated on every build.
//   Element       the long-lived INSTANCE at a position in the tree. It
//                 owns State, and it is what BuildContext actually is.
//   RenderObject  does layout and painting. Expensive, so reused.
//
// On rebuild Flutter compares each new widget with the element already in
// that slot. Same runtimeType AND same key -> the element (and its State)
// is kept and just given the new widget. Otherwise it is thrown away.
//
// That one rule explains why rebuilds are cheap, why State survives
// setState in a parent, and exactly when you need keys.
//
// Tests: test/day36_keys_test.dart
// =====================================================================

class Day36LessonView extends StatelessWidget {
  const Day36LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    // This context belongs to Day36LessonView, which sits ABOVE the Scaffold
    // returned below — so it cannot see that Scaffold.
    final outerSeesScaffold = Scaffold.maybeOf(context) != null;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.account_tree_outlined, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 36: Keys & the Three Trees'),
          ],
        ),
      ),
      drawer: const Drawer(
        child: Center(child: Text('Opened with the right BuildContext')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 36 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          const _Section(
            title: '1. Three trees, three jobs',
            subtitle: 'Why Flutter can rebuild 60 times a second',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TreeRow(
                  'Widget',
                  'Blueprint',
                  'Immutable config. Thrown away and recreated on every build — '
                      'cheap, like writing a new shopping list.',
                ),
                _TreeRow(
                  'Element',
                  'The instance',
                  'Lives at one position in the tree across rebuilds. Holds '
                      'your State. BuildContext IS the Element.',
                ),
                _TreeRow(
                  'RenderObject',
                  'Layout & paint',
                  'Measures and draws pixels. Expensive, so Flutter reuses it '
                      'and only updates what changed.',
                ),
              ],
            ),
          ),

          const _Section(
            title: '2. Widgets are rebuilt, Elements survive',
            subtitle:
                'Tap the tile a few times, then rebuild the parent. Watch which '
                'numbers change.',
            child: ElementProbeDemo(),
          ),

          const _Section(
            title: '3. The bug keys fix',
            subtitle:
                'Tap Apple a few times in BOTH columns, then press "Remove first". '
                'The left column gets it wrong.',
            child: KeyComparisonDemo(),
          ),

          const _Section(
            title: '4. Which key should I use?',
            subtitle: 'Most of the time the answer is ValueKey(item.id)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KeyRow(
                  'ValueKey(item.id)',
                  'Items with a stable id from your data. The default choice '
                      'for lists that reorder, filter or delete.',
                ),
                _KeyRow(
                  'ObjectKey(item)',
                  'No single id field, but the same object instance survives '
                      'rebuilds.',
                ),
                _KeyRow(
                  'UniqueKey()',
                  'A brand-new key every build, so state is ALWAYS reset. '
                      'Useful to force a reset; a bug inside a list.',
                ),
                _KeyRow(
                  'GlobalKey',
                  'Reach a widget\'s State from outside (Form validation on '
                      'Day 5) or move a widget across the tree. Expensive; use '
                      'sparingly.',
                ),
                _KeyRow(
                  'ValueKey(index)',
                  'Looks like a fix, is not. When an item moves, its index '
                      'changes too — same bug as no key at all.',
                  warning: true,
                ),
              ],
            ),
          ),

          _Section(
            title: '5. BuildContext is your position in the tree',
            subtitle:
                'X.of(context) walks UP from where the context is. If you are '
                'above the thing you look for, you will not find it.',
            child: Builder(
              // Builder gives a new context one level BELOW the Scaffold.
              builder: (innerContext) {
                final innerSeesScaffold =
                    Scaffold.maybeOf(innerContext) != null;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Fact(
                      'build() context',
                      outerSeesScaffold
                          ? 'Scaffold found'
                          : 'no Scaffold found',
                      ok: outerSeesScaffold,
                    ),
                    _Fact(
                      'Builder context',
                      innerSeesScaffold
                          ? 'Scaffold found'
                          : 'no Scaffold found',
                      ok: innerSeesScaffold,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        final scaffold = Scaffold.maybeOf(context);
                        if (scaffold != null) {
                          scaffold.openDrawer();
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Scaffold.of(context) would throw here: this '
                              'context is above the Scaffold.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Open drawer with build() context'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () => Scaffold.of(innerContext).openDrawer(),
                      child: const Text('Open drawer with Builder context'),
                    ),
                  ],
                );
              },
            ),
          ),

          const _Section(
            title: '6. Interview questions',
            subtitle: 'Try answering out loud before you open each one',
            child: Column(
              children: [
                _QA(
                  'What is the difference between a Widget, an Element and a '
                      'RenderObject?',
                  'A Widget is an immutable description of part of the UI. An '
                      'Element is the live instance of that widget at a specific '
                      'place in the tree; it persists across rebuilds and holds '
                      'State. A RenderObject handles layout and painting. '
                      'Widgets are cheap and recreated constantly; Elements and '
                      'RenderObjects are reused, which is why rebuilding is fast.',
                ),
                _QA(
                  'What is BuildContext?',
                  'It is the Element for that widget — a handle to its '
                      'position in the tree. Methods like Theme.of(context) or '
                      'Navigator.of(context) walk up the tree from that '
                      'position to find the nearest ancestor of that type.',
                ),
                _QA(
                  'When do you need keys?',
                  'When you have a collection of stateful widgets of the same '
                      'type that can be reordered, inserted or removed. Without '
                      'keys Flutter matches by position, so State stays in the '
                      'old slot and ends up attached to the wrong item.',
                ),
                _QA(
                  'Why does State survive when the parent calls setState?',
                  'The parent creates a new child widget, but it has the same '
                      'type and key as before, so Flutter keeps the existing '
                      'Element and its State and just hands it the new widget. '
                      'didUpdateWidget is called; initState is not.',
                ),
                _QA(
                  'Why use const constructors?',
                  'A const widget is created once and reused. When Flutter '
                      'sees the identical instance in the same slot it can skip '
                      'rebuilding that whole subtree.',
                ),
                _QA(
                  'How would you reset a widget\'s state from its parent?',
                  'Give it a new key, for example ValueKey(resetCount). A '
                      'different key means Flutter discards the old Element and '
                      'State and creates fresh ones. The Reset button in section '
                      '3 does exactly this.',
                ),
              ],
            ),
          ),

          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ Common mistakes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Putting the key on a child inside the list item. It must '
                    'go on the widget that sits directly in the list.',
                  ),
                  Text(
                    '• Using ValueKey(index) for items that can move or be '
                    'deleted.',
                  ),
                  Text(
                    '• Creating UniqueKey() inside build for list items — state '
                    'is wiped on every rebuild.',
                  ),
                  Text(
                    '• Reaching for a GlobalKey when passing a callback or using '
                    'a provider would do.',
                  ),
                  Text(
                    '• Calling Scaffold.of(context) with the context of the '
                    'widget that builds the Scaffold. Use a Builder.',
                  ),
                  Text(
                    '• Using context after an await without checking '
                    'context.mounted — the Element may be gone.',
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

// ---------------------------------------------------------------------
// DEMO: widget vs element vs state identity
// ---------------------------------------------------------------------

class ElementProbeDemo extends StatefulWidget {
  const ElementProbeDemo({super.key});

  @override
  State<ElementProbeDemo> createState() => _ElementProbeDemoState();
}

class _ElementProbeDemoState extends State<ElementProbeDemo> {
  int _parentRebuilds = 0;
  int _probeKey = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElementProbe(key: ValueKey(_probeKey), parentRebuilds: _parentRebuilds),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: () => setState(() => _parentRebuilds++),
              child: const Text('setState() in parent'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _probeKey++),
              child: const Text('Give it a new key'),
            ),
          ],
        ),
      ],
    );
  }
}

class ElementProbe extends StatefulWidget {
  const ElementProbe({super.key, required this.parentRebuilds});

  final int parentRebuilds;

  @override
  State<ElementProbe> createState() => ElementProbeState();
}

class ElementProbeState extends State<ElementProbe> {
  int taps = 0;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.teal.withAlpha(40),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => taps++),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Fact('Parent rebuilds', '${widget.parentRebuilds}'),
              _Fact('Widget object', '#${shortHash(widget)}'),
              _Fact('Element (context)', '#${shortHash(context)}'),
              _Fact('State object', '#${shortHash(this)}'),
              _Fact('Taps stored in State', '$taps'),
              const SizedBox(height: 6),
              const Text(
                'setState in the parent: only the widget # changes. '
                'New key: everything resets.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// DEMO: the same list with and without keys
// ---------------------------------------------------------------------

class DemoItem {
  const DemoItem(this.id, this.label, this.color);

  final int id;
  final String label;
  final Color color;
}

const demoItems = [
  DemoItem(1, 'Apple', Colors.red),
  DemoItem(2, 'Banana', Colors.amber),
  DemoItem(3, 'Cherry', Colors.pink),
  DemoItem(4, 'Grape', Colors.purple),
];

class KeyComparisonDemo extends StatefulWidget {
  const KeyComparisonDemo({super.key});

  @override
  State<KeyComparisonDemo> createState() => _KeyComparisonDemoState();
}

class _KeyComparisonDemoState extends State<KeyComparisonDemo> {
  List<DemoItem> _items = [...demoItems];
  int _generation = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: _items.isEmpty
                  ? null
                  : () => setState(() => _items = _items.sublist(1)),
              child: const Text('Remove first'),
            ),
            FilledButton.tonal(
              onPressed: _items.length < 2
                  ? null
                  : () => setState(
                      () => _items = [_items[1], _items[0], ..._items.skip(2)],
                    ),
              child: const Text('Swap first two'),
            ),
            FilledButton.tonal(
              onPressed: () =>
                  setState(() => _items = [..._items]..shuffle(Random())),
              child: const Text('Shuffle'),
            ),
            OutlinedButton(
              // A new key on the parent throws away every tile's State.
              onPressed: () => setState(() {
                _items = [...demoItems];
                _generation++;
              }),
              child: const Text('Reset'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: ValueKey(_generation),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DemoColumn(
                  key: const Key('column-unkeyed'),
                  title: 'No keys',
                  items: _items,
                  useKeys: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DemoColumn(
                  key: const Key('column-keyed'),
                  title: 'ValueKey(item.id)',
                  items: _items,
                  useKeys: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Without keys Flutter matches tiles by POSITION. Remove Apple and the '
          'first tile keeps Apple\'s red dot and tap count, but now says Banana.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

class DemoColumn extends StatelessWidget {
  const DemoColumn({
    super.key,
    required this.title,
    required this.items,
    required this.useKeys,
  });

  final String title;
  final List<DemoItem> items;
  final bool useKeys;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: useKeys ? Colors.green : Colors.redAccent,
          ),
        ),
        const SizedBox(height: 6),
        for (final item in items)
          CounterTile(key: useKeys ? ValueKey(item.id) : null, item: item),
      ],
    );
  }
}

class CounterTile extends StatefulWidget {
  const CounterTile({super.key, required this.item});

  final DemoItem item;

  @override
  State<CounterTile> createState() => _CounterTileState();
}

class _CounterTileState extends State<CounterTile> {
  int _taps = 0;

  // Captured once, like any per-item state: typed text, scroll offset,
  // an animation. It does NOT follow widget.item unless the key does.
  late final Color _color = widget.item.color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: _color.withAlpha(45),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _taps++),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                CircleAvatar(radius: 6, backgroundColor: _color),
                const SizedBox(width: 8),
                Expanded(child: Text(widget.item.label)),
                Text(
                  '$_taps',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Small presentational helpers
// ---------------------------------------------------------------------

class _TreeRow extends StatelessWidget {
  const _TreeRow(this.name, this.role, this.body);

  final String name;
  final String role;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$name — $role',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(body, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class _KeyRow extends StatelessWidget {
  const _KeyRow(this.name, this.body, {this.warning = false});

  final String name;
  final String body;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warning ? Icons.warning_amber : Icons.vpn_key_outlined,
            size: 18,
            color: warning ? Colors.orange : Colors.teal,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(body, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QA extends StatelessWidget {
  const _QA(this.question, this.answer);

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 12),
      title: Text(question, style: const TextStyle(fontSize: 14)),
      children: [Text(answer, style: const TextStyle(fontSize: 13))],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.ok});

  final String label;
  final String value;
  final bool? ok;

  @override
  Widget build(BuildContext context) {
    final color = switch (ok) {
      true => Colors.green,
      false => Colors.redAccent,
      null => null,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}
