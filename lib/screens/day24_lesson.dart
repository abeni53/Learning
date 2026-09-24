import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ------------------------------------------------------------------------
// 1. STATE (What the UI shows)
// ------------------------------------------------------------------------
// In a simple Cubit, the state can just be an integer!
// For complex apps, this would be a class (like WeatherState).

// ------------------------------------------------------------------------
// 2. CUBIT (The Brain)
// ------------------------------------------------------------------------
// A Cubit manages the state. UI calls methods on the Cubit to trigger changes.
class CounterCubit extends Cubit<int> {
  // We initialize the state to 0
  CounterCubit() : super(0);

  // When UI calls increment, we emit (broadcast) a new state (current state + 1)
  void increment() => emit(state + 1);
  
  // When UI calls decrement, we emit (broadcast) a new state (current state - 1)
  void decrement() => emit(state - 1);
}

// ------------------------------------------------------------------------
// 3. UI (The View)
// ------------------------------------------------------------------------
class Day24LessonView extends StatelessWidget {
  const Day24LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 24: BLoC / Cubit'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      // BlocProvider INJECTS the Cubit into the Widget Tree, making it available to children
      body: BlocProvider(
        create: (context) => CounterCubit(),
        child: const _CounterUI(),
      ),
    );
  }
}

class _CounterUI extends StatelessWidget {
  const _CounterUI();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'flutter_bloc 🧱',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blueAccent),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              'BLoC (Business Logic Component) is the industry standard for Enterprise Flutter apps. '
              'A "Cubit" is the simplified version of BLoC. \n\nThe UI listens to the Cubit using a BlocBuilder, '
              'and updates automatically whenever the Cubit emits a new state.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 48),
          
          // BlocBuilder LISTENS to the Cubit and rebuilds ONLY this text when the state changes!
          BlocBuilder<CounterCubit, int>(
            builder: (context, state) {
              return Text(
                '$state',
                style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
              );
            },
          ),
          
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FloatingActionButton(
                heroTag: 'dec', // Avoid hero tag conflicts
                backgroundColor: Colors.redAccent,
                onPressed: () {
                  // context.read<T>() gets the Cubit so we can call methods on it!
                  context.read<CounterCubit>().decrement();
                },
                child: const Icon(Icons.remove, color: Colors.white),
              ),
              const SizedBox(width: 32),
              FloatingActionButton(
                heroTag: 'inc',
                backgroundColor: Colors.green,
                onPressed: () {
                  context.read<CounterCubit>().increment();
                },
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
