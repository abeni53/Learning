import 'package:flutter/material.dart';

// =====================================================================
// DAY 29: RESPONSIVE & ADAPTIVE LAYOUTS
// ---------------------------------------------------------------------
// Until now every screen assumed a phone-sized window. Real apps run on
// phones, foldables, tablets, the web and desktop. Two tools do 90% of
// the work:
//
//   MediaQuery    -> asks "how big is the WINDOW?"    (whole screen)
//   LayoutBuilder -> asks "how big is MY BOX?"        (parent constraints)
//
// Rule of thumb: prefer LayoutBuilder. A widget that only reacts to its
// own constraints stays reusable inside dialogs, side panels and splits.
// =====================================================================

/// Breakpoints. Real projects keep these in one place instead of
/// sprinkling magic numbers through the widget tree.
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 1000;
}

enum ScreenType { mobile, tablet, desktop }

ScreenType screenTypeFor(double width) {
  if (width < Breakpoints.mobile) return ScreenType.mobile;
  if (width < Breakpoints.tablet) return ScreenType.tablet;
  return ScreenType.desktop;
}

class Day29LessonView extends StatefulWidget {
  const Day29LessonView({super.key});

  @override
  State<Day29LessonView> createState() => _Day29LessonViewState();
}

class _Day29LessonViewState extends State<Day29LessonView> {
  // Lets you simulate a narrower device without resizing the real window.
  double _simulatedWidth = 0;
  int _railIndex = 0;

  @override
  Widget build(BuildContext context) {
    // ------------------------------------------------------------------
    // 1. MEDIA QUERY — properties of the whole window.
    // ------------------------------------------------------------------
    // Use the `.of` accessors (sizeOf / orientationOf), NOT
    // MediaQuery.of(context).size. The old form rebuilds this widget when
    // ANY media property changes; sizeOf only rebuilds on size changes.
    final Size windowSize = MediaQuery.sizeOf(context);
    final Orientation orientation = MediaQuery.orientationOf(context);
    final EdgeInsets safeArea = MediaQuery.paddingOf(context);
    final TextScaler textScaler = MediaQuery.textScalerOf(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.devices, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 29: Responsive Layouts'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 29 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          _Section(
            title: '1. MediaQuery — the window',
            subtitle: 'Size, orientation, notch insets and user text scale',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Fact(
                  'Window size',
                  '${windowSize.width.toStringAsFixed(0)} × '
                      '${windowSize.height.toStringAsFixed(0)} dp',
                ),
                _Fact('Orientation', orientation.name),
                _Fact(
                  'Safe area',
                  'top ${safeArea.top.toStringAsFixed(0)}  '
                      'bottom ${safeArea.bottom.toStringAsFixed(0)}',
                ),
                // Accessibility users can scale text up to ~2x. If you hard-code
                // heights, their text gets clipped. Always test this.
                _Fact(
                  '16dp text scales to',
                  '${textScaler.scale(16).toStringAsFixed(1)}dp',
                ),
              ],
            ),
          ),

          _Section(
            title: '2. LayoutBuilder — my own box',
            subtitle: 'Drag the slider to shrink the box and watch it adapt',
            child: Column(
              children: [
                Slider(
                  value: _simulatedWidth == 0
                      ? windowSize.width.clamp(320, 1200)
                      : _simulatedWidth,
                  min: 320,
                  max: 1200,
                  divisions: 22,
                  label:
                      '${(_simulatedWidth == 0 ? windowSize.width : _simulatedWidth).toStringAsFixed(0)} dp',
                  onChanged: (v) => setState(() => _simulatedWidth = v),
                ),
                // SizedBox constrains the child, so LayoutBuilder below reports
                // OUR simulated width instead of the real screen width.
                SizedBox(
                  width: _simulatedWidth == 0 ? null : _simulatedWidth,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final type = screenTypeFor(constraints.maxWidth);
                      return _AdaptiveCardBar(
                        type: type,
                        width: constraints.maxWidth,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          _Section(
            title: '3. Responsive grid',
            subtitle:
                'Column count derived from available width, not a constant',
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Pick however many 180dp columns fit, minimum 2.
                final columns = (constraints.maxWidth / 180).floor().clamp(
                  2,
                  6,
                );
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 6,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.4,
                  ),
                  itemBuilder: (context, i) => Container(
                    decoration: BoxDecoration(
                      color: Colors.teal[((i % 7) + 2) * 100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$columns cols',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          _Section(
            title: '4. Adaptive navigation',
            subtitle: 'NavigationBar on phones, NavigationRail on wide screens',
            child: SizedBox(
              height: 220,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= Breakpoints.mobile;
                  // Same destinations, different shell. This is the single most
                  // common adaptive pattern in production Flutter apps.
                  if (wide) {
                    return Row(
                      children: [
                        NavigationRail(
                          selectedIndex: _railIndex,
                          labelType: NavigationRailLabelType.all,
                          onDestinationSelected: (i) =>
                              setState(() => _railIndex = i),
                          destinations: const [
                            NavigationRailDestination(
                              icon: Icon(Icons.home_outlined),
                              selectedIcon: Icon(Icons.home),
                              label: Text('Home'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.search),
                              selectedIcon: Icon(Icons.search),
                              label: Text('Search'),
                            ),
                          ],
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: Center(child: Text('Rail tab $_railIndex')),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      Expanded(
                        child: Center(child: Text('Bar tab $_railIndex')),
                      ),
                      NavigationBar(
                        selectedIndex: _railIndex,
                        onDestinationSelected: (i) =>
                            setState(() => _railIndex = i),
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home),
                            label: 'Home',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.search),
                            label: 'Search',
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          _Section(
            title: '5. Overflow safety valves',
            subtitle: 'Three widgets that stop the yellow-and-black stripes',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // FittedBox shrinks its child until it fits.
                SizedBox(
                  height: 48,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'FittedBox scales this long headline down instead of overflowing',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Wrap flows onto a new line instead of overflowing a Row.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(
                    8,
                    (i) => Chip(label: Text('Wrap chip $i')),
                  ),
                ),
                const SizedBox(height: 12),
                // AspectRatio keeps media proportional at any width.
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.indigo,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'AspectRatio 16:9',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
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
                    '• Hard-coded width/height instead of Expanded or Flexible.',
                  ),
                  Text(
                    '• MediaQuery.of(context).size inside a small widget — '
                    'it measures the window, not the widget.',
                  ),
                  Text(
                    '• Fixed-height rows that clip when the user enlarges text.',
                  ),
                  Text(
                    '• Forgetting SafeArea, so content hides under the notch.',
                  ),
                  Text(
                    '• Testing only on one emulator. Rotate it and resize the '
                    'desktop window before you call a screen done.',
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

/// Renders a different arrangement per breakpoint to make the switch obvious.
class _AdaptiveCardBar extends StatelessWidget {
  const _AdaptiveCardBar({required this.type, required this.width});

  final ScreenType type;
  final double width;

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      ScreenType.mobile => 'MOBILE (< 600dp) — stacked column',
      ScreenType.tablet => 'TABLET (600–1000dp) — two across',
      ScreenType.desktop => 'DESKTOP (> 1000dp) — three across',
    };
    final color = switch (type) {
      ScreenType.mobile => Colors.orange,
      ScreenType.tablet => Colors.blue,
      ScreenType.desktop => Colors.green,
    };

    final blocks = List.generate(
      3,
      (i) => Container(
        height: 56,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color.withAlpha(60),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text('Block ${i + 1}'),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${width.toStringAsFixed(0)}dp → $label',
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 8),
        if (type == ScreenType.mobile)
          Column(children: blocks)
        else
          Row(
            children: [
              for (final b in blocks.take(type == ScreenType.tablet ? 2 : 3))
                Expanded(child: b),
            ],
          ),
      ],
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

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
