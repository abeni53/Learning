import 'package:flutter/material.dart';

// =====================================================================
// DAY 30: EXPLICIT ANIMATIONS
// ---------------------------------------------------------------------
// Day 7 covered IMPLICIT animations (AnimatedContainer, AnimatedOpacity).
// You set a new value, Flutter animates to it. Simple, but you cannot
// pause, reverse, loop, or run several things off one clock.
//
// EXPLICIT animations hand you the clock itself:
//
//   AnimationController  the clock. Runs 0.0 -> 1.0 over a Duration.
//   Tween                maps 0..1 onto what you actually want (a Color,
//                        an Offset, a double 50..200).
//   Curve                changes the *pacing* of 0..1 (ease, bounce...).
//   AnimatedBuilder      rebuilds ONLY the animated subtree on each tick.
//
// A controller needs a `vsync` so it stops ticking when the screen is not
// visible — that is what TickerProviderStateMixin provides.
// =====================================================================

class Day30LessonView extends StatefulWidget {
  const Day30LessonView({super.key});

  @override
  State<Day30LessonView> createState() => _Day30LessonViewState();
}

class _Day30LessonViewState extends State<Day30LessonView>
    with TickerProviderStateMixin {
  // 1. The manual controller driving section 1.
  late final AnimationController _controller;
  late final Animation<double> _sizeAnim;
  late final Animation<Color?> _colorAnim;

  // 2. A looping controller for section 3.
  late final AnimationController _loopController;

  // 3. A staggered controller for section 4.
  late final AnimationController _staggerController;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Tween.animate() wires the tween to the controller and returns an
    // Animation you can read `.value` from on every tick.
    _sizeAnim = Tween<double>(begin: 60, end: 180).animate(
      // A CurvedAnimation re-shapes the 0..1 timeline. easeOutBack overshoots
      // slightly then settles, which reads as "snappy" to users.
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _colorAnim = ColorTween(
      begin: Colors.deepPurple,
      end: Colors.amber,
    ).animate(_controller);

    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(); // runs forever until disposed

    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Interval carves a slice out of the parent's 0..1 timeline, so three
    // animations share ONE controller and fire one after another.
    _fade = CurvedAnimation(
      parent: _staggerController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
    );
    _slide = Tween<Offset>(begin: const Offset(0, 0.6), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
          ),
        );
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: const Interval(0.6, 1.0, curve: Curves.elasticOut),
      ),
    );
  }

  @override
  void dispose() {
    // Forgetting this is THE classic animation bug: the ticker keeps running
    // after the screen is gone and you leak memory / get "setState after
    // dispose" crashes.
    _controller.dispose();
    _loopController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.movie_filter, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 30: Explicit Animations'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 30 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          // ------------------------------------------------------------
          // 1. CONTROLLER + TWEEN + ANIMATEDBUILDER
          // ------------------------------------------------------------
          _Section(
            title: '1. AnimationController you drive yourself',
            subtitle: 'forward / reverse / stop — you own the timeline',
            child: Column(
              children: [
                // AnimatedBuilder rebuilds only what is inside `builder`.
                // The `child` argument is built ONCE and passed in, so
                // expensive subtrees are not rebuilt 60 times a second.
                AnimatedBuilder(
                  animation: _controller,
                  child: const Icon(
                    Icons.flutter_dash,
                    color: Colors.white,
                    size: 40,
                  ),
                  builder: (context, child) {
                    return Container(
                      width: _sizeAnim.value,
                      height: _sizeAnim.value,
                      decoration: BoxDecoration(
                        color: _colorAnim.value,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: child,
                    );
                  },
                ),
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => Column(
                    children: [
                      LinearProgressIndicator(value: _controller.value),
                      const SizedBox(height: 4),
                      Text(
                        'controller.value = ${_controller.value.toStringAsFixed(2)}'
                        '   status: ${_controller.status.name}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _controller.forward(),
                      child: const Text('forward()'),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _controller.reverse(),
                      child: const Text('reverse()'),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _controller.stop(),
                      child: const Text('stop()'),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _controller.reset(),
                      child: const Text('reset()'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ------------------------------------------------------------
          // 2. BUILT-IN TRANSITION WIDGETS
          // ------------------------------------------------------------
          _Section(
            title: '2. Transition widgets (less boilerplate)',
            subtitle:
                'FadeTransition, ScaleTransition, RotationTransition take an '
                'Animation directly — no AnimatedBuilder needed',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FadeTransition(
                  opacity: _controller,
                  child: const _Badge(Icons.opacity, 'Fade', Colors.blue),
                ),
                ScaleTransition(
                  scale: _controller,
                  child: const _Badge(Icons.zoom_in, 'Scale', Colors.green),
                ),
                RotationTransition(
                  turns: _controller,
                  child: const _Badge(Icons.refresh, 'Rotate', Colors.orange),
                ),
              ],
            ),
          ),

          // ------------------------------------------------------------
          // 3. REPEATING ANIMATION
          // ------------------------------------------------------------
          _Section(
            title: '3. repeat() for loaders and pulses',
            subtitle: 'One controller, driven continuously',
            child: Center(
              child: AnimatedBuilder(
                animation: _loopController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _loopController.value * 6.283, // 2π = one full turn
                    child: child,
                  );
                },
                child: const Icon(Icons.settings, size: 64, color: Colors.teal),
              ),
            ),
          ),

          // ------------------------------------------------------------
          // 4. STAGGERED ANIMATION
          // ------------------------------------------------------------
          _Section(
            title: '4. Staggered with Interval',
            subtitle: 'Three effects sharing one controller, offset in time',
            child: Column(
              children: [
                SizedBox(
                  height: 120,
                  child: Center(
                    child: FadeTransition(
                      opacity: _fade,
                      child: SlideTransition(
                        position: _slide,
                        child: ScaleTransition(
                          scale: _scale,
                          child: Card(
                            color: Colors.indigo,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                'Fade → Slide → Pop',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                FilledButton.tonal(
                  onPressed: () => _staggerController.forward(from: 0),
                  child: const Text('Replay stagger'),
                ),
              ],
            ),
          ),

          // ------------------------------------------------------------
          // 5. HERO
          // ------------------------------------------------------------
          _Section(
            title: '5. Hero — animate across routes',
            subtitle:
                'Same `tag` on both screens and Flutter flies the widget over',
            child: Column(
              children: [
                const Text(
                  'Tap the image. Flutter interpolates its position and size '
                  'between the two routes automatically — no controller needed.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const _HeroDetailPage()),
                  ),
                  child: Hero(
                    tag: 'day30-hero',
                    child: Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.rocket_launch,
                        color: Colors.white,
                        size: 48,
                      ),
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
                  Text('• Not calling controller.dispose() in dispose().'),
                  Text(
                    '• Calling setState() on every tick instead of using '
                    'AnimatedBuilder — rebuilds the whole screen 60x/sec.',
                  ),
                  Text(
                    '• Putting the expensive widget in `builder` instead of '
                    'the `child` parameter.',
                  ),
                  Text('• Duplicate Hero tags on one screen — that throws.'),
                  Text(
                    '• Reaching for explicit animations when an implicit one '
                    'would do. Start implicit; go explicit when you need '
                    'control.',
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

class _HeroDetailPage extends StatelessWidget {
  const _HeroDetailPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hero destination')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Same tag as the source widget — that is the entire contract.
            Hero(
              tag: 'day30-hero',
              child: Container(
                height: 240,
                width: 240,
                decoration: BoxDecoration(
                  color: Colors.pinkAccent,
                  borderRadius: BorderRadius.circular(32),
                ),
                child: const Icon(
                  Icons.rocket_launch,
                  color: Colors.white,
                  size: 120,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Press back and watch it fly home.'),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.label, this.color);

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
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
