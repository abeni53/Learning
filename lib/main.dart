import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/progress/data/progress_repository.dart';
import 'features/progress/domain/skill.dart';
import 'features/progress/presentation/progress_provider.dart';
import 'features/progress/presentation/roadmap_view.dart';
import 'features/progress/presentation/skills_tracker_view.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'screens/lessons_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Opened before runApp so the tracker can read progress synchronously
  // instead of flashing a spinner on every launch.
  await Hive.initFlutter();
  final progressRepository = await HiveProgressRepository.open(
    seed: initialCompletedSkillIds,
  );

  runApp(
    ProviderScope(
      overrides: [
        progressRepositoryProvider.overrideWithValue(progressRepository),
      ],
      child: const FlutterLearningApp(),
    ),
  );
}

class FlutterLearningApp extends StatelessWidget {
  const FlutterLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Career Roadmap',
      debugShowCheckedModeBanner: false,
      // Includes Material's own translations (date pickers, tooltips) for
      // every locale the app's .arb files support.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF02569B),
          brightness: Brightness.dark,
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  List<Widget> get _screens => const [
    LessonsDashboard(),
    RoadmapView(),
    SkillsTrackerView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.flutter_dash),
            selectedIcon: Icon(Icons.flutter_dash),
            label: 'Lessons',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Roadmap',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'Tracker',
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// DAY 3: FLUTTER UI & WIDGET FUNDAMENTALS
// =====================================================================
class Day3LessonView extends StatefulWidget {
  const Day3LessonView({super.key});

  @override
  State<Day3LessonView> createState() => _Day3LessonViewState();
}

class _Day3LessonViewState extends State<Day3LessonView> {
  int _activeDemo = -1; // -1 = none selected

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.widgets, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 3: Flutter UI & Widgets'),
          ],
        ),
        backgroundColor: colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- HEADER BANNER ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE65100), Color(0xFFBF360C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Chip(
                  label: Text(
                    'Day 3 of 90',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Flutter UI & Widget Tree',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Master the 5 essential layout widgets: Column, Row, Stack, Container & Expanded. Build real UIs!',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT 1: COLUMN ---
          _buildConceptCard(
            index: 0,
            icon: Icons.view_column_outlined,
            title: '1. Column — Vertical Layout (↓)',
            subtitle: 'Children stack top to bottom',
            color: Colors.blue,
            explanation:
                'Column arranges its children in a VERTICAL line. '
                'Use mainAxisAlignment to control vertical spacing and '
                'crossAxisAlignment to control horizontal alignment.',
            codeSnippet:
                'Column(\n'
                '  mainAxisAlignment:\n'
                '      MainAxisAlignment.center,\n'
                '  children: [\n'
                '    Text("First"),\n'
                '    SizedBox(height: 8),\n'
                '    Text("Second"),\n'
                '    SizedBox(height: 8),\n'
                '    Text("Third"),\n'
                '  ],\n'
                ')',
            demo: _buildColumnDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 2: ROW ---
          _buildConceptCard(
            index: 1,
            icon: Icons.table_rows_outlined,
            title: '2. Row — Horizontal Layout (→)',
            subtitle: 'Children sit side by side',
            color: Colors.teal,
            explanation:
                'Row arranges children HORIZONTALLY. '
                'Use mainAxisAlignment.spaceBetween to spread items evenly, '
                'or .center to group them in the middle.',
            codeSnippet:
                'Row(\n'
                '  mainAxisAlignment:\n'
                '      MainAxisAlignment.spaceBetween,\n'
                '  children: [\n'
                '    Icon(Icons.home),\n'
                '    Icon(Icons.search),\n'
                '    Icon(Icons.person),\n'
                '  ],\n'
                ')',
            demo: _buildRowDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 3: CONTAINER ---
          _buildConceptCard(
            index: 2,
            icon: Icons.check_box_outline_blank,
            title: '3. Container — The Styled Box',
            subtitle: 'Padding, margin, decoration, size',
            color: Colors.purple,
            explanation:
                'Container is the most versatile single-child widget. '
                'Use it to add padding, margin, background colors, gradients, '
                'borders, rounded corners, and shadows around any child widget.',
            codeSnippet:
                'Container(\n'
                '  padding: EdgeInsets.all(16),\n'
                '  margin: EdgeInsets.all(8),\n'
                '  decoration: BoxDecoration(\n'
                '    color: Colors.blue,\n'
                '    borderRadius:\n'
                '        BorderRadius.circular(12),\n'
                '    boxShadow: [...],\n'
                '  ),\n'
                '  child: Text("Styled!"),\n'
                ')',
            demo: _buildContainerDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 4: STACK ---
          _buildConceptCard(
            index: 3,
            icon: Icons.layers,
            title: '4. Stack — Overlapping Layers',
            subtitle: 'Widgets on top of each other',
            color: Colors.orange,
            explanation:
                'Stack places widgets ON TOP of each other like layers. '
                'The first child is at the bottom, the last is on top. '
                'Use Positioned to place children at exact coordinates.',
            codeSnippet:
                'Stack(\n'
                '  children: [\n'
                '    Container(color: Colors.blue),\n'
                '    Positioned(\n'
                '      bottom: 10, right: 10,\n'
                '      child: Text("Overlay"),\n'
                '    ),\n'
                '  ],\n'
                ')',
            demo: _buildStackDemo(),
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 5: EXPANDED & FLEXIBLE ---
          _buildConceptCard(
            index: 4,
            icon: Icons.expand,
            title: '5. Expanded & Flexible',
            subtitle: 'Fill remaining space proportionally',
            color: Colors.green,
            explanation:
                'Expanded forces a child to fill ALL remaining space. '
                'With flex values, you can split space proportionally '
                '(e.g., 2:1 ratio). Flexible lets a child take space '
                'but won\'t force it beyond its natural size.',
            codeSnippet:
                'Row(\n'
                '  children: [\n'
                '    Expanded(\n'
                '      flex: 2,  // takes 2/3\n'
                '      child: Container(color: blue),\n'
                '    ),\n'
                '    Expanded(\n'
                '      flex: 1,  // takes 1/3\n'
                '      child: Container(color: green),\n'
                '    ),\n'
                '  ],\n'
                ')',
            demo: _buildExpandedDemo(),
          ),
          const SizedBox(height: 24),

          // --- MINI PROJECT: USER PROFILE CARD ---
          const Text(
            '🏗️ Mini Project: Profile Card',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'All 5 concepts combined into a real widget:',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          _buildProfileCardProject(),
          const SizedBox(height: 24),

          // --- DAILY TASK ---
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.workspace_premium, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        '🎯 Day 3 Challenge',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Try modifying the Profile Card above:\n'
                    '1. Change the gradient colors\n'
                    '2. Add a 4th stat (e.g., "Followers")\n'
                    '3. Swap Row ↔ Column and observe the difference',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- CONCEPT CARD BUILDER ----
  Widget _buildConceptCard({
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String explanation,
    required String codeSnippet,
    required Widget demo,
  }) {
    bool isExpanded = _activeDemo == index;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: color,
              child: Icon(icon, color: Colors.white),
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Text(subtitle),
            trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
            onTap: () {
              setState(() => _activeDemo = isExpanded ? -1 : index);
            },
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      explanation,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Code:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      codeSnippet,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Live Result:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: color.withAlpha(100)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: demo,
                  ),
                ],
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  // ---- LIVE DEMOS ----

  Widget _buildColumnDemo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.blue.withAlpha(80),
          child: const Text('Item 1 (top)'),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.blue.withAlpha(120),
          child: const Text('Item 2 (middle)'),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.blue.withAlpha(160),
          child: const Text('Item 3 (bottom)'),
        ),
      ],
    );
  }

  Widget _buildRowDemo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildIconLabel(Icons.home, 'Home', Colors.teal),
        _buildIconLabel(Icons.search, 'Search', Colors.teal),
        _buildIconLabel(Icons.favorite, 'Likes', Colors.teal),
        _buildIconLabel(Icons.person, 'Profile', Colors.teal),
      ],
    );
  }

  Widget _buildIconLabel(IconData icon, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ],
    );
  }

  Widget _buildContainerDemo() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.purple, Colors.deepPurple],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withAlpha(100),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Text(
          'Styled Container ✨',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildStackDemo() {
    return SizedBox(
      height: 120,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(50),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const Center(
            child: Text(
              'Background Layer',
              style: TextStyle(color: Colors.orange),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'TOP',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.deepOrange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Positioned',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedDemo() {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              alignment: Alignment.center,
              color: Colors.green.withAlpha(150),
              child: const Text(
                'flex: 2 (2/3)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: 1,
            child: Container(
              alignment: Alignment.center,
              color: Colors.lightGreen.withAlpha(150),
              child: const Text(
                'flex: 1 (1/3)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- MINI PROJECT: PROFILE CARD ----
  Widget _buildProfileCardProject() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 49, 126, 26),
            Color.fromARGB(255, 49, 126, 26),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withAlpha(80),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 100,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 70,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    gradient: LinearGradient(
                      colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 20,
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 29,
                      backgroundColor: const Color(0xFF1565C0),
                      child: const Text(
                        'AV',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  left: 72,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF1A237E),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Alex Vance',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Flutter Developer • Day 3',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildStat('Projects', '3'),
                _buildStat('Skills', '8'),
                _buildStat('Days', '3/90'),
                _buildStat('Followers', '120'),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// DAY 2 LESSON VIEW (Preserved)
// =====================================================================
class Day2LessonView extends StatefulWidget {
  const Day2LessonView({super.key});

  @override
  State<Day2LessonView> createState() => _Day2LessonViewState();
}

class _Day2LessonViewState extends State<Day2LessonView> {
  String _consoleOutput = "Tap any button to run Advanced OOP & Async code!";
  bool _isLoading = false;
  StreamSubscription<double>? _streamSub;
  final List<double> _livePrices = [];

  @override
  void dispose() {
    _streamSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 2: Advanced OOP & Async')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00796B), Color(0xFF004D40)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Chip(
                  label: Text(
                    'Day 2 of 90',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Abstract Classes, Mixins, Futures & Streams',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: const Color(0xFF1E1E1E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '💻 Console',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.cyanAccent,
                        ),
                      ),
                      if (_isLoading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.cyanAccent,
                          ),
                        )
                      else
                        const Icon(Icons.bolt, color: Colors.cyanAccent),
                    ],
                  ),
                  const Divider(color: Colors.white24),
                  Text(
                    _consoleOutput,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.account_tree),
                label: const Text('Abstract/Interface'),
                onPressed: () async {
                  setState(() {
                    _isLoading = true;
                    _consoleOutput = "⏳ Authenticating...";
                  });
                  await Future.delayed(const Duration(seconds: 1));
                  setState(() {
                    _isLoading = false;
                    _consoleOutput =
                        "✅ AuthService → FirebaseAuthService\nUser: firebase_usr_8899";
                  });
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.extension),
                label: const Text('Mixins'),
                onPressed: () {
                  setState(() {
                    _consoleOutput =
                        "⚡ PaymentProcessor with LoggerMixin\nℹ️ [LOG]: Processed \$149.99 via mixin!";
                  });
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.cloud_download),
                label: const Text('Async Future'),
                onPressed: () async {
                  setState(() {
                    _isLoading = true;
                    _consoleOutput = "⏳ Fetching API...";
                  });
                  await Future.delayed(const Duration(seconds: 2));
                  setState(() {
                    _isLoading = false;
                    _consoleOutput =
                        '✅ Response (200 OK):\n{"name": "Alex", "role": "Flutter Dev"}';
                  });
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.stream),
                label: const Text('Stream'),
                onPressed: () {
                  _streamSub?.cancel();
                  _livePrices.clear();
                  double base = 100.0;
                  _streamSub =
                      Stream<double>.periodic(const Duration(seconds: 1), (i) {
                        base += (i + 1) * 3.5;
                        return base;
                      }).take(4).listen((p) {
                        setState(() {
                          _livePrices.add(p);
                          _consoleOutput =
                              "📡 Prices: ${_livePrices.map((v) => "\$${v.toStringAsFixed(2)}").join(" → ")}";
                        });
                      });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// DAY 1 LESSON VIEW (Preserved)
// =====================================================================
class Day1LessonView extends StatefulWidget {
  const Day1LessonView({super.key});

  @override
  State<Day1LessonView> createState() => _Day1LessonViewState();
}

class _Day1LessonViewState extends State<Day1LessonView> {
  int _counter = 0;
  String _dartOutput = "Tap any button to run Dart basics!";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 1: Dart Core Fundamentals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF02569B), Color(0xFF0175C2)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Chip(
                  label: Text(
                    'Day 1 of 90',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Variables, Null Safety, Classes & OOP',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: const Color(0xFF1E1E1E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '💻 Console',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.greenAccent,
                    ),
                  ),
                  const Divider(color: Colors.white24),
                  Text(
                    _dartOutput,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.code),
                label: const Text('Variables'),
                onPressed: () {
                  setState(() {
                    _dartOutput =
                        "🔹 Variables:\nString name = 'Flutter Dev'\nint days = 90\ndouble salary = 85.5";
                  });
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.shield_outlined),
                label: const Text('Null Safety'),
                onPressed: () {
                  String? username;
                  setState(() {
                    _dartOutput =
                        "🔹 Null Safety:\nString? username = null\nResult: ${username ?? 'Guest (default)'}";
                  });
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_task),
                label: const Text('Counter'),
                onPressed: () {
                  setState(() {
                    _counter++;
                    _dartOutput = "🔹 setState Demo:\nCounter: $_counter";
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
