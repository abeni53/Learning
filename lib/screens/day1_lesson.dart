import 'package:flutter/material.dart';

/// Day 1 Lesson: Dart Core Fundamentals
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
              gradient: const LinearGradient(colors: [Color(0xFF02569B), Color(0xFF0175C2)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Chip(label: Text('Day 1 of 90', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.white24, side: BorderSide.none),
                SizedBox(height: 12),
                Text('Variables, Null Safety, Classes & OOP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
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
                  const Text('💻 Console', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                  const Divider(color: Colors.white24),
                  Text(_dartOutput, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, color: Colors.white)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(icon: const Icon(Icons.code), label: const Text('Variables'), onPressed: () {
                setState(() { _dartOutput = "🔹 Variables:\nString name = 'Flutter Dev'\nint days = 90\ndouble salary = 85.5"; });
              }),
              ElevatedButton.icon(icon: const Icon(Icons.shield_outlined), label: const Text('Null Safety'), onPressed: () {
                String? username;
                setState(() { _dartOutput = "🔹 Null Safety:\nString? username = null\nResult: ${username ?? 'Guest (default)'}"; });
              }),
              ElevatedButton.icon(icon: const Icon(Icons.add_task), label: const Text('Counter'), onPressed: () {
                setState(() { _counter++; _dartOutput = "🔹 setState Demo:\nCounter: $_counter"; });
              }),
            ],
          ),
        ],
      ),
    );
  }
}
