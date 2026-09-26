import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

// =====================================================================
// DAY 39: PERFORMANCE & DEVTOOLS
// ---------------------------------------------------------------------
// At 60 fps Flutter has ~16 ms to build, lay out and paint each frame.
// Miss that budget and a frame is dropped — the user feels "jank".
//
// Almost every performance problem is one of four things:
//   1. Rebuilding more widgets than changed        -> const, split widgets
//   2. Building items nobody can see               -> lazy lists
//   3. Heavy work inside build() or on the UI thread -> move it out
//   4. Repainting more pixels than changed         -> RepaintBoundary
//
// Each demo below makes one of these visible with a counter or timer,
// because in real apps these problems are invisible until you measure.
//
// Tests: test/day39_performance_test.dart
// =====================================================================

/// Demo instrumentation only. Real apps use DevTools' "Track widget
/// rebuilds" instead of counting by hand.
class BuildStats {
  static final _counts = <String, int>{};

  static int record(String id) =>
      _counts.update(id, (count) => count + 1, ifAbsent: () => 1);

  static int of(String id) => _counts[id] ?? 0;

  static void clear(String id) => _counts.remove(id);

  static void reset() => _counts.clear();
}

class Day39LessonView extends StatelessWidget {
  const Day39LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.speed, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 39: Performance'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 39 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 16),
          _Section(
            title: '1. Rebuild less: const and small widgets',
            subtitle:
                'Tick the parent. Count how often each child\'s build() runs.',
            child: RebuildDemo(),
          ),
          _Section(
            title: '2. Build only what is on screen',
            subtitle: '1,000 rows two ways. How many rows did Flutter build?',
            child: ListBuildDemo(),
          ),
          _Section(
            title: '3. Keep build() cheap',
            subtitle:
                'Filtering 20,000 items. Tap the unrelated Like button and '
                'watch the sort counter.',
            child: ExpensiveBuildDemo(),
          ),
          _Section(
            title: '4. Heavy work off the UI thread',
            subtitle:
                'Watch the spinning gear while each button runs the same '
                'calculation.',
            child: IsolateDemo(),
          ),
          _Section(
            title: '5. Repaint less: RepaintBoundary',
            subtitle:
                'Turn on the repaint rainbow. Every region that repaints '
                'flashes a new colour border.',
            child: RepaintDemo(),
          ),
          _Section(
            title: '6. Measuring for real: DevTools',
            subtitle: 'The counters above are training wheels',
            child: _DevToolsGuide(),
          ),
          _Section(
            title: '7. Interview questions',
            subtitle: 'Try answering out loud before you open each one',
            child: _InterviewQuestions(),
          ),
          _MistakesCard(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
// DEMO 1: const and rebuild scope
// ---------------------------------------------------------------------

class RebuildDemo extends StatefulWidget {
  const RebuildDemo({super.key});

  @override
  State<RebuildDemo> createState() => _RebuildDemoState();
}

class _RebuildDemoState extends State<RebuildDemo> {
  int _ticks = 0;
  Timer? _autoTick;

  @override
  void dispose() {
    _autoTick?.cancel();
    super.dispose();
  }

  void _toggleAuto(bool on) {
    _autoTick?.cancel();
    _autoTick = on
        ? Timer.periodic(
            const Duration(milliseconds: 50),
            (_) => setState(() => _ticks++),
          )
        : null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final parentBuilds = BuildStats.record('parent');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CountTile(
          label: 'Parent (calls setState)',
          detail: 'Rebuilds on every tick — expected',
          count: parentBuilds,
        ),
        TickDisplay(ticks: _ticks),
        // Deliberately NOT const, to show the cost that this lint prevents.
        // ignore: prefer_const_constructors
        NonConstChild(),
        const ConstChild(),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton.tonal(
              onPressed: () => setState(() => _ticks++),
              child: const Text('Tick'),
            ),
            const SizedBox(width: 12),
            const Text('Auto (20/s)'),
            Switch(value: _autoTick != null, onChanged: _toggleAuto),
          ],
        ),
      ],
    );
  }
}

class TickDisplay extends StatelessWidget {
  const TickDisplay({super.key, required this.ticks});

  final int ticks;

  @override
  Widget build(BuildContext context) {
    return _CountTile(
      label: 'Shows the tick value ($ticks)',
      detail: 'Its input changed, so rebuilding is necessary',
      count: BuildStats.record('tick-display'),
    );
  }
}

class NonConstChild extends StatelessWidget {
  const NonConstChild({super.key});

  @override
  Widget build(BuildContext context) {
    return _CountTile(
      label: 'Created WITHOUT const',
      detail: 'Nothing changed, but it is a new object every time',
      count: BuildStats.record('non-const'),
      bad: true,
    );
  }
}

class ConstChild extends StatelessWidget {
  const ConstChild({super.key});

  @override
  Widget build(BuildContext context) {
    return _CountTile(
      label: 'Created WITH const',
      detail: 'Same instance each time, so Flutter skips it',
      count: BuildStats.record('const'),
      good: true,
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({
    required this.label,
    required this.detail,
    required this.count,
    this.good = false,
    this.bad = false,
  });

  final String label;
  final String detail;
  final int count;
  final bool good;
  final bool bad;

  @override
  Widget build(BuildContext context) {
    final color = good
        ? Colors.green
        : bad
        ? Colors.redAccent
        : Colors.grey;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: color.withAlpha(120)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Text(
              'builds: $count',
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// DEMO 2: eager vs lazy lists
// ---------------------------------------------------------------------

enum ListMode { eagerColumn, lazyBuilder }

const listDemoRows = 1000;

class ListBuildDemo extends StatefulWidget {
  const ListBuildDemo({super.key});

  @override
  State<ListBuildDemo> createState() => _ListBuildDemoState();
}

class _ListBuildDemoState extends State<ListBuildDemo> {
  ListMode _mode = ListMode.lazyBuilder;
  int _built = 0;
  late final Timer _poll;

  @override
  void initState() {
    super.initState();
    // Rows count themselves during build; setState is not allowed there, so
    // the label catches up a few times a second instead.
    _poll = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final now = BuildStats.of('row');
      if (now != _built) setState(() => _built = now);
    });
  }

  @override
  void dispose() {
    _poll.cancel();
    super.dispose();
  }

  void _setMode(ListMode mode) {
    BuildStats.clear('row');
    setState(() {
      _mode = mode;
      _built = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<ListMode>(
          segments: const [
            ButtonSegment(
              value: ListMode.eagerColumn,
              label: Text('Column in scroll view'),
            ),
            ButtonSegment(
              value: ListMode.lazyBuilder,
              label: Text('ListView.builder'),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => _setMode(s.first),
        ),
        const SizedBox(height: 8),
        Text(
          'Rows built: $_built of $listDemoRows',
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 220,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withAlpha(90)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: switch (_mode) {
              ListMode.eagerColumn => SingleChildScrollView(
                key: const ValueKey('eager'),
                child: Column(
                  children: [
                    for (var i = 0; i < listDemoRows; i++) CountedRow(index: i),
                  ],
                ),
              ),
              ListMode.lazyBuilder => ListView.builder(
                key: const ValueKey('lazy'),
                itemCount: listDemoRows,
                itemBuilder: (_, i) => CountedRow(index: i),
              ),
            },
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'A Column builds and lays out every child, visible or not. '
          'ListView.builder creates rows only as they scroll into view, plus '
          'a small buffer. (ListView(children: [...]) sits in between: rows '
          'are built lazily, but all 1,000 widget objects are still created '
          'up front on every rebuild.)',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

class CountedRow extends StatelessWidget {
  const CountedRow({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    BuildStats.record('row');
    return ListTile(dense: true, title: Text('Row $index'));
  }
}

// ---------------------------------------------------------------------
// DEMO 3: work in build() vs work in response to events
// ---------------------------------------------------------------------

/// Deterministically scrambled, so sorting has real work to do.
final List<String> demoCatalog = List.generate(
  20000,
  (i) => 'Product ${(i * 7919) % 20000}',
  growable: false,
);

List<String> filterAndSort(String query) {
  BuildStats.record('sort');
  return demoCatalog.where((p) => p.contains(query)).toList()..sort();
}

class ExpensiveBuildDemo extends StatefulWidget {
  const ExpensiveBuildDemo({super.key});

  @override
  State<ExpensiveBuildDemo> createState() => _ExpensiveBuildDemoState();
}

class _ExpensiveBuildDemoState extends State<ExpensiveBuildDemo> {
  bool _computeOnChange = false;
  String _query = '';
  int _likes = 0;
  List<String> _results = const [];
  double _lastBuildMs = 0;

  void _onQueryChanged(String query) {
    setState(() {
      _query = query;
      if (_computeOnChange) _results = filterAndSort(query);
    });
  }

  void _setComputeOnChange(bool value) {
    setState(() {
      _computeOnChange = value;
      if (value) _results = filterAndSort(_query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stopwatch = Stopwatch()..start();
    // The anti-pattern: this runs on EVERY rebuild, whatever caused it.
    final results = _computeOnChange ? _results : filterAndSort(_query);
    stopwatch.stop();
    _lastBuildMs = stopwatch.elapsedMicroseconds / 1000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Compute only when the query changes'),
          subtitle: Text(
            _computeOnChange
                ? 'Work happens in onChanged; build() just reads the result'
                : 'Filter + sort runs inside build()',
          ),
          value: _computeOnChange,
          onChanged: _setComputeOnChange,
        ),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Search products',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: _onQueryChanged,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            FilledButton.tonalIcon(
              onPressed: () => setState(() => _likes++),
              icon: const Icon(Icons.favorite_border, size: 18),
              label: Text('Like ($_likes)'),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Changes nothing about the search',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Fact('Matches', '${results.length}'),
        _Fact('Sorts performed', '${BuildStats.of('sort')}'),
        _Fact(
          'Search time in last build',
          '${_lastBuildMs.toStringAsFixed(1)} ms',
        ),
        _Fact('First match', results.isEmpty ? '—' : results.first),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// DEMO 4: isolates
// ---------------------------------------------------------------------

/// Deliberately naive so it takes long enough to feel. Top-level because
/// compute() can only send top-level or static functions to an isolate.
int countPrimes(int below) {
  var count = 0;
  for (var n = 2; n < below; n++) {
    var isPrime = true;
    for (var d = 2; d * d <= n; d++) {
      if (n % d == 0) {
        isPrime = false;
        break;
      }
    }
    if (isPrime) count++;
  }
  return count;
}

class IsolateDemo extends StatefulWidget {
  const IsolateDemo({super.key, this.workSize = 2500000});

  final int workSize;

  @override
  State<IsolateDemo> createState() => _IsolateDemoState();
}

class _IsolateDemoState extends State<IsolateDemo> {
  bool _running = false;
  String _result = 'Not run yet';

  Future<void> _run({required bool inBackground}) async {
    setState(() {
      _running = true;
      _result = 'Running…';
    });
    // Let the "Running…" frame paint before the main-thread version blocks.
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final stopwatch = Stopwatch()..start();
    final primes = inBackground
        ? await compute(countPrimes, widget.workSize)
        : countPrimes(widget.workSize);
    stopwatch.stop();

    if (!mounted) return;
    setState(() {
      _running = false;
      _result =
          '$primes primes in ${stopwatch.elapsedMilliseconds} ms '
          '(${inBackground ? 'compute()' : 'UI thread'})';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: SpinningGear()),
        const SizedBox(height: 12),
        _Fact('Result', _result),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: _running ? null : () => _run(inBackground: false),
              child: const Text('Run on UI thread'),
            ),
            FilledButton.tonal(
              onPressed: _running ? null : () => _run(inBackground: true),
              child: const Text('Run with compute()'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          kIsWeb
              ? 'You are on web, which has no isolates: compute() runs on the '
                    'same thread, so the gear freezes either way. Run the app '
                    'on Windows or Android to see compute() keep it spinning.'
              : 'On the UI thread the gear freezes: no frames can be drawn '
                    'until the loop ends. compute() runs it in a separate '
                    'isolate, so the gear keeps turning.',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

class SpinningGear extends StatefulWidget {
  const SpinningGear({super.key, this.size = 48});

  final double size;

  @override
  State<SpinningGear> createState() => _SpinningGearState();
}

class _SpinningGearState extends State<SpinningGear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) =>
          Transform.rotate(angle: _controller.value * 2 * pi, child: child),
      child: Icon(Icons.settings, size: widget.size, color: Colors.teal),
    );
  }
}

// ---------------------------------------------------------------------
// DEMO 5: RepaintBoundary
// ---------------------------------------------------------------------

class RepaintDemo extends StatefulWidget {
  const RepaintDemo({super.key});

  @override
  State<RepaintDemo> createState() => _RepaintDemoState();
}

class _RepaintDemoState extends State<RepaintDemo> {
  bool _rainbow = false;
  bool _boundary = false;

  // The rainbow advances this global colour on every repaint; restoring only
  // the on/off flag would leave it changed for the rest of the app.
  final HSVColor _originalRepaintColor = debugCurrentRepaintColor;

  void _setRainbow(bool on) {
    // A global debug flag: it affects the whole app until switched off.
    debugRepaintRainbowEnabled = on;
    if (!on) debugCurrentRepaintColor = _originalRepaintColor;
    setState(() => _rainbow = on);
  }

  @override
  void dispose() {
    debugRepaintRainbowEnabled = false;
    debugCurrentRepaintColor = _originalRepaintColor;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gear = SpinningGear(size: 36);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show repaint rainbow'),
          subtitle: Text(
            kDebugMode ? 'Debug builds only' : 'Unavailable in release builds',
          ),
          value: _rainbow,
          onChanged: kDebugMode ? _setRainbow : null,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Wrap the gear in a RepaintBoundary'),
          value: _boundary,
          onChanged: (on) => setState(() => _boundary = on),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.teal.withAlpha(25),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _boundary ? const RepaintBoundary(child: gear) : gear,
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'This text never changes. Without a boundary it is '
                  'repainted with the gear 60 times a second.',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Without the boundary, the whole card flashes: everything sharing '
          'the gear\'s layer repaints. With it, only the gear\'s box flashes. '
          'Why only the card and not the whole screen? ListView already wraps '
          'each child in a RepaintBoundary — one reason lists stay smooth.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
// Text sections
// ---------------------------------------------------------------------

class _DevToolsGuide extends StatelessWidget {
  const _DevToolsGuide();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Step(
          '1',
          'Measure in profile mode, never debug',
          'Debug mode is deliberately slow (assertions, hot reload). Run '
              '`flutter run --profile` on a real device. Numbers from debug '
              'mode are meaningless.',
        ),
        _Step(
          '2',
          'Open DevTools',
          'In VS Code: Command Palette → "Flutter: Open DevTools". Or click '
              'the DevTools link that `flutter run` prints.',
        ),
        _Step(
          '3',
          'Performance tab',
          'Each bar is a frame. Red bars missed the 16 ms budget. Click one '
              'to see where the time went: the UI thread (your build and '
              'layout code) or the raster thread (painting, often shadows, '
              'blurs, opacity or clipping).',
        ),
        _Step(
          '4',
          'Track widget rebuilds',
          'In the Flutter Inspector, turn on rebuild tracking to see live '
              'counts per widget — the real version of demo 1.',
        ),
        _Step(
          '5',
          'CPU profiler',
          'Record while reproducing the jank. The flame chart shows which of '
              'your functions was running — the real version of demo 3.',
        ),
      ],
    );
  }
}

class _InterviewQuestions extends StatelessWidget {
  const _InterviewQuestions();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _QA(
          'The app feels janky. How do you investigate?',
          'Reproduce it in profile mode on a real device, open DevTools\' '
              'Performance tab and find the red frames. Check whether the UI '
              'or raster thread is over budget. For UI: track rebuilds and '
              'use the CPU profiler to find expensive build or layout work. '
              'For raster: look for costly effects such as opacity, clips, '
              'shadows or large images. Fix, then measure again.',
        ),
        _QA(
          'Why does const improve performance?',
          'A const widget is one canonical instance. When Flutter sees the '
              'identical object in the same place it skips rebuilding that '
              'subtree entirely.',
        ),
        _QA(
          'ListView vs ListView.builder vs Column?',
          'A Column builds and lays out every child. ListView(children:) '
              'builds lazily but needs every widget object created up front. '
              'ListView.builder creates items on demand, so it is the choice '
              'for long or unbounded lists.',
        ),
        _QA(
          'How do you keep heavy work from freezing the UI?',
          'Move it out of build() so it runs only when its inputs change, and '
              'move CPU-heavy work such as parsing big JSON or image '
              'processing to another isolate with compute() or Isolate.run(). '
              'Isolates do not exist on web; there you chunk the work or do '
              'it on the server.',
        ),
        _QA(
          'What does RepaintBoundary do?',
          'It gives its subtree its own layer, so a frequently changing child '
              'like an animation repaints alone instead of dragging its '
              'neighbours with it. Boundaries cost memory, so add them where '
              'the repaint rainbow or DevTools shows a real problem.',
        ),
      ],
    );
  }
}

class _MistakesCard extends StatelessWidget {
  const _MistakesCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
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
            Text('• Judging performance in debug mode.'),
            Text(
              '• Calling setState at the top of the screen for a change that '
              'affects one small widget. Move that state down.',
            ),
            Text('• Sorting, filtering, parsing or formatting inside build().'),
            Text(
              '• A Column inside SingleChildScrollView for a long or growing '
              'list.',
            ),
            Text(
              '• Wrapping everything in RepaintBoundary "just in case". Each '
              'one costs memory.',
            ),
            Text(
              '• Using Opacity for animations. Prefer AnimatedOpacity or '
              'FadeTransition, which avoid an extra offscreen layer.',
            ),
            Text(
              '• Decoding a 4000px photo to show a 100px thumbnail. Pass '
              'cacheWidth/cacheHeight to Image.',
            ),
            Text(
              '• Optimising before measuring. Profile first; fix what the '
              'numbers show.',
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Presentational helpers
// ---------------------------------------------------------------------

class _Step extends StatelessWidget {
  const _Step(this.number, this.title, this.body);

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            child: Text(number, style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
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
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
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
