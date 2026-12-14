import 'package:flutter/material.dart';

class Day85LessonView extends StatefulWidget {
  const Day85LessonView({super.key});
  @override
  State<Day85LessonView> createState() => _Day85LessonViewState();
}

class _Day85LessonViewState extends State<Day85LessonView> {
  int _selectedBottleneck = 0;
  int _selectedSlice = 0;

  static const _bottlenecks = [
    'Serial main() awaits',
    'Heavy First Frame',
    'Eager DB Boxes',
    'Uncompressed PNGs',
  ];
  static const _bottleneckDescs = [
    '❌ Problem: Awaiting Firebase, Hive, RemoteConfig & Analytics sequentially before runApp() adds 1.5s+ cold-start lag.\n✅ Fix: Run independent inits with Future.wait() and defer non-critical SDKs until after the first frame.',
    '❌ Problem: Building a 200-widget dashboard + Shader compilation on frame 1 causes a visible stutter.\n✅ Fix: Keep the initial route lightweight and rely on Impeller pre-compiled shaders.',
    '❌ Problem: Opening all 12 Hive/SQLite boxes at startup blocks I/O.\n✅ Fix: Open only `auth` & `settings` at launch; lazy-open feature boxes on route entry.',
    '❌ Problem: Raw 4K PNGs bloat bundle size and decode slowly on the raster thread.\n✅ Fix: Convert photos to WebP (-65% size), use SVGs for illustrations, and set `cacheWidth` on Image.asset.',
  ];

  static const _slices = [
    'Native Libs (~42%)',
    'Dart AOT (~30%)',
    'Assets & Fonts (~20%)',
    'Packages (~8%)',
  ];
  static const _sliceDescs = [
    'libflutter.so + libapp.so across arm64-v8a & armeabi-v7a.\nTrim: Ship `.aab` (Play Store serves only the user\'s ABI) or pass `--split-per-abi` for direct APKs.',
    'Compiled Dart machine code.\nTrim: Tree-shake icons (`--tree-shake-icons`), remove dead features, and use deferred components on Android/Web.',
    'Images, Lottie JSONs, custom TTF fonts.\nTrim: Convert PNG → WebP, remove unused font weights, and host large media on a CDN.',
    'Third-party native SDKs & transitive dependencies.\nTrim: Audit with `flutter build apk --analyze-size` and replace heavy SDKs with lightweight Dart packages.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 85 · App Startup & Bundle Size')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '⚡ Startup & Bundle Optimization',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Measure TTID (Time To Initial Display) in DevTools & Android Vitals\n'
                    '• Never block main() with serial awaits — parallelize or defer init\n'
                    '• Inspect size breakdown via `flutter build apk --analyze-size`\n'
                    '• Shrink assets: WebP images, SVG vectors, font weight pruning\n'
                    '• Ship `.aab` or `--split-per-abi` so users download one CPU arch',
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
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🚀 Startup Bottleneck Fixer',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_bottlenecks.length, (i) {
                      final selected = i == _selectedBottleneck;
                      return ChoiceChip(
                        label: Text(_bottlenecks[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedBottleneck = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _bottleneckDescs[_selectedBottleneck],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📦 Bundle Size Breakdown',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_slices.length, (i) {
                      final selected = i == _selectedSlice;
                      return ChoiceChip(
                        label: Text(_slices[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF00B894),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedSlice = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _sliceDescs[_selectedSlice],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Non-Blocking Startup Pattern',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'Future<void> main() async {\n'
                    '  WidgetsFlutterBinding.ensureInitialized();\n'
                    '  await Future.wait([initCoreStorage(), initCrashlytics()]);\n'
                    '  runApp(const MyApp());\n\n'
                    '  WidgetsBinding.instance.addPostFrameCallback((_) {\n'
                    '    unawaited(initAnalyticsAndRemoteConfig());\n'
                    '  });\n'
                    '}',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.greenAccent,
                      height: 1.5,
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
}
