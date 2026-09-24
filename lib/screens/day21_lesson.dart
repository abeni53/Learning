import 'package:flutter/material.dart';

// --- 1. THE CLASS WE WILL UNIT TEST ---
class SimpleCalculator {
  int add(int a, int b) => a + b;
  int subtract(int a, int b) => a - b;
  bool isEven(int a) => a % 2 == 0;
}

// --- 2. THE WIDGET WE WILL WIDGET TEST ---
class Day21LessonView extends StatefulWidget {
  const Day21LessonView({super.key});

  @override
  State<Day21LessonView> createState() => _Day21LessonViewState();
}

class _Day21LessonViewState extends State<Day21LessonView> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.bug_report, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 21: Software Testing'),
          ],
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'You have pushed the button this many times:',
            ),
            Text(
              '$_counter',
              // We add a Key here so our Widget Test can easily find this Text widget
              key: const Key('counterText'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 32),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Today, instead of writing code for users, we wrote code that TESTS this very code! Check the "test" folder in your project to see the Unit Tests and Widget Tests in action.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // We add a Key here so our Widget Test can easily tap this specific button
        key: const Key('incrementButton'),
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
