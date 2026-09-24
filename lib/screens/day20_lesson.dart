import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

// --- 1. DEFINE OUR SERVICES ---
// Imagine this service handles all our database logic
class DatabaseService {
  int _counter = 0;
  
  String getSecretData() {
    _counter++;
    return "Global Database accessed $_counter times!";
  }
}

// Imagine this service handles all our analytics
class AnalyticsService {
  void logEvent(String eventName) {
    debugPrint("Analytics log: $eventName");
  }
}

// --- 2. SETUP OUR GLOBAL LOCATOR ---
// This is the global GetIt instance. 
final getIt = GetIt.instance;

void setupLocator() {
  // We use isRegistered to prevent errors during Flutter Hot Reloads.
  // In a real app, setupLocator() is called exactly once inside main.dart!
  if (!getIt.isRegistered<DatabaseService>()) {
    getIt.registerLazySingleton<DatabaseService>(() => DatabaseService());
  }
  
  if (!getIt.isRegistered<AnalyticsService>()) {
    getIt.registerFactory<AnalyticsService>(() => AnalyticsService());
  }
}


// --- 3. THE UI SCREEN ---
class Day20LessonView extends StatefulWidget {
  const Day20LessonView({super.key});

  @override
  State<Day20LessonView> createState() => _Day20LessonViewState();
}

class _Day20LessonViewState extends State<Day20LessonView> {
  String _displayData = "No data yet";

  @override
  void initState() {
    super.initState();
    // Initialize our services (Normally done in main.dart)
    setupLocator();
  }

  void _fetchData() {
    // Look how easy this is! We just ask getIt for the DatabaseService.
    // We didn't have to pass it through constructors!
    final db = getIt<DatabaseService>();
    final analytics = getIt<AnalyticsService>();
    
    analytics.logEvent("User clicked fetch data");
    
    setState(() {
      _displayData = db.getSecretData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.hub, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 20: Dependency Injection'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- HEADER BANNER ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF006064), Color(0xFF0097A7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text('Day 20 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.white24,
                    side: BorderSide.none,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Dependency Injection 💉',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Instead of passing a Database object through 10 different UI constructors just so a single button can use it, get_it allows any widget to instantly grab the Database from thin air!",
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    const Icon(Icons.storage, size: 60, color: Colors.cyan),
                    const SizedBox(height: 16),
                    Text(
                      _displayData,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: _fetchData,
              icon: const Icon(Icons.download),
              label: const Text('Fetch from Global Service', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
