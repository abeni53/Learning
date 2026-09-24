import 'dart:async';
import 'package:flutter/material.dart';

/// Day 2 Lesson: Advanced OOP & Async Dart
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
              gradient: const LinearGradient(colors: [Color(0xFF00796B), Color(0xFF004D40)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Chip(label: Text('Day 2 of 90', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.white24, side: BorderSide.none),
                SizedBox(height: 12),
                Text('Abstract Classes, Mixins, Futures & Streams', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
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
                      const Text('💻 Console', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                      if (_isLoading)
                        const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.cyanAccent))
                      else
                        const Icon(Icons.bolt, color: Colors.cyanAccent),
                    ],
                  ),
                  const Divider(color: Colors.white24),
                  Text(_consoleOutput, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.white)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(icon: const Icon(Icons.account_tree), label: const Text('Abstract/Interface'), onPressed: () async {
                setState(() { _isLoading = true; _consoleOutput = "⏳ Authenticating..."; });
                await Future.delayed(const Duration(seconds: 1));
                setState(() { _isLoading = false; _consoleOutput = "✅ AuthService → FirebaseAuthService\nUser: firebase_usr_8899"; });
              }),
              ElevatedButton.icon(icon: const Icon(Icons.extension), label: const Text('Mixins'), onPressed: () {
                setState(() { _consoleOutput = "⚡ PaymentProcessor with LoggerMixin\nℹ️ [LOG]: Processed \$149.99 via mixin!"; });
              }),
              ElevatedButton.icon(icon: const Icon(Icons.cloud_download), label: const Text('Async Future'), onPressed: () async {
                setState(() { _isLoading = true; _consoleOutput = "⏳ Fetching API..."; });
                await Future.delayed(const Duration(seconds: 2));
                setState(() { _isLoading = false; _consoleOutput = '✅ Response (200 OK):\n{"name": "Alex", "role": "Flutter Dev"}'; });
              }),
              ElevatedButton.icon(icon: const Icon(Icons.stream), label: const Text('Stream'), onPressed: () {
                _streamSub?.cancel();
                _livePrices.clear();
                double base = 100.0;
                _streamSub = Stream<double>.periodic(const Duration(seconds: 1), (i) { base += (i + 1) * 3.5; return base; }).take(4).listen((p) {
                  setState(() { _livePrices.add(p); _consoleOutput = "📡 Prices: ${_livePrices.map((v) => "\$${v.toStringAsFixed(2)}").join(" → ")}"; });
                });
              }),
            ],
          ),
        ],
      ),
    );
  }
}
