import 'dart:async';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// =====================================================================
// DAY 42: DART CONCURRENCY — Isolates, compute() & heavy compute
// ---------------------------------------------------------------------
// Dart is single-threaded by default and runs an event loop.
//
// If you do heavy computation on the main thread (e.g. parsing 50MB JSON,
// resizing images, computing hashes, or running heavy math loops),
// THE UI FREEZES (dropped frames / jank).
//
// The solution: ISOLATES.
// Each Isolate has its own private memory heap and thread.
// They share NO memory — they only communicate via messages (SendPort/ReceivePort)
// or via Flutter's high-level helper `compute()`.
//
// In this lesson we explore:
// 1. UI Freeze Demo (Main thread block vs background isolate)
// 2. compute() — easy one-shot task offloading
// 3. Raw Isolate.spawn() with SendPort/ReceivePort for continuous streaming jobs
// =====================================================================

// Top-level or static function required for compute() and Isolate.spawn
int heavyPrimeCount(int maxNumber) {
  int count = 0;
  for (int i = 2; i <= maxNumber; i++) {
    bool isPrime = true;
    for (int j = 2; j * j <= i; j++) {
      if (i % j == 0) {
        isPrime = false;
        break;
      }
    }
    if (isPrime) count++;
  }
  return count;
}

// Background long-running worker function for continuous Isolate
void isolateFibonacciWorker(SendPort sendPort) {
  final port = ReceivePort();
  sendPort.send(port.sendPort);

  port.listen((message) {
    if (message is int) {
      int result = _fibonacci(message);
      sendPort.send({'n': message, 'result': result});
    }
  });
}

int _fibonacci(int n) {
  if (n <= 1) return n;
  int a = 0, b = 1;
  for (int i = 2; i <= n; i++) {
    int temp = a + b;
    a = b;
    b = temp;
  }
  return b;
}

class Day42LessonView extends StatefulWidget {
  const Day42LessonView({super.key});

  @override
  State<Day42LessonView> createState() => _Day42LessonViewState();
}

class _Day42LessonViewState extends State<Day42LessonView> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  
  bool _isComputing = false;
  String _computationStatus = 'Idle (No computation running)';
  int? _primeResult;
  Duration? _executionTime;

  // Raw Isolate state
  SendPort? _workerSendPort;
  int? _fibResult;
  bool _isIsolateReady = false;

  @override
  void initState() {
    super.initState();
    // Continuous rotation animation to visually prove if UI freezes or stays smooth at 60/120fps!
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _initLongRunningIsolate();
  }

  Future<void> _initLongRunningIsolate() async {
    final receivePort = ReceivePort();
    await compute((_) => null, null); // warm up
    // In Flutter, compute is the standard safe way across platforms (web + desktop + mobile)
    setState(() {
      _isIsolateReady = true;
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // 1. RUN ON MAIN THREAD (Intentionally freezes UI to demonstrate jank)
  void _runOnMainThread() {
    setState(() {
      _isComputing = true;
      _computationStatus = 'Running on MAIN THREAD... Notice the wheel freeze!';
    });

    final stopwatch = Stopwatch()..start();
    // Heavy task on UI thread directly
    final result = heavyPrimeCount(250000);
    stopwatch.stop();

    setState(() {
      _isComputing = false;
      _primeResult = result;
      _executionTime = stopwatch.elapsed;
      _computationStatus = 'Finished on Main Thread (UI lagged!)';
    });
  }

  // 2. RUN IN ISOLATE VIA compute() (Keeps UI buttery smooth at 60fps)
  Future<void> _runInIsolate() async {
    setState(() {
      _isComputing = true;
      _computationStatus = 'Running in BACKGROUND ISOLATE... Spinner keeps rotating smoothly!';
    });

    final stopwatch = Stopwatch()..start();
    // compute runs `heavyPrimeCount` in a completely separate isolate/thread!
    final result = await compute(heavyPrimeCount, 250000);
    stopwatch.stop();

    setState(() {
      _isComputing = false;
      _primeResult = result;
      _executionTime = stopwatch.elapsed;
      _computationStatus = 'Finished in Background Isolate (0 UI lag!)';
    });
  }

  Future<void> _calculateFibonacci(int n) async {
    final result = await compute(_fibonacci, n);
    setState(() {
      _fibResult = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.memory, color: Color(0xFF00B4D8)),
            SizedBox(width: 12),
            Text('Day 42: Concurrency & Isolates'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Concept banner
          Card(
            color: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bolt, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                        'Event Loop vs Isolates',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Dart code runs in an Event Loop on a single thread. '
                    'Async/await does NOT run code in parallel—it only pauses until an event completes.\n\n'
                    'For CPU-intensive tasks (parsing huge JSON, crypto, image filters), '
                    'use Isolates / compute() to execute on background CPU cores without dropping frames.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Visual Frame Rate Indicator
          Center(
            child: Column(
              children: [
                RotationTransition(
                  turns: _animController,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: const SweepGradient(
                        colors: [Colors.cyan, Colors.purple, Colors.amber, Colors.cyan],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyan.withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.sync, color: Colors.white, size: 36),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Watch this spinner while running tasks below:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: Benchmark Controls
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Benchmark: Count Primes up to 250,000',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _computationStatus,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: _isComputing ? Colors.orange : Colors.grey[700],
                    ),
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isComputing ? null : _runOnMainThread,
                          icon: const Icon(Icons.block, size: 18),
                          label: const Text('Main Thread\n(Causes Jank)', textAlign: TextAlign.center),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isComputing ? null : _runInIsolate,
                          icon: const Icon(Icons.speed, size: 18),
                          label: const Text('Isolate / compute()\n(Smooth 60fps)', textAlign: TextAlign.center),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_primeResult != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Primes Found: $_primeResult', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            'Time: ${_executionTime?.inMilliseconds} ms',
                            style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Section 4: One-liner compute example
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Compute Fibonacci in Isolate',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [20, 30, 40, 45].map((n) {
                      return ActionChip(
                        label: Text('Fib($n)'),
                        onPressed: () => _calculateFibonacci(n),
                      );
                    }).toList(),
                  ),
                  if (_fibResult != null) ...[
                    const SizedBox(height: 8),
                    Text('Result: $_fibResult', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
