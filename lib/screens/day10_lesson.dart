import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 moved StateProvider here and treats it as legacy. See Day 31 for
// the modern replacement, Notifier.
import 'package:flutter_riverpod/legacy.dart';

// =====================================================================
// RIVERPOD PROVIDERS (Global State)
// =====================================================================

// 1. A simple StateProvider for a counter
final counterProvider = StateProvider<int>((ref) => 0);

// 2. A simple StateProvider for a theme toggle (true = dark, false = light)
final darkModeProvider = StateProvider<bool>((ref) => false);

// =====================================================================
// WIDGET
// =====================================================================

// Notice we use ConsumerWidget instead of StatelessWidget!
class Day10LessonView extends ConsumerWidget {
  const Day10LessonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 3. Read the state values using ref.watch()
    // Whenever these values change, this widget will automatically rebuild.
    final count = ref.watch(counterProvider);
    final isDarkMode = ref.watch(darkModeProvider);

    // We can define dynamic colors based on the provider state
    final bgColor = isDarkMode
        ? const Color(0xFF121212)
        : const Color(0xFFF5F5F5);
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDarkMode ? Colors.black : Colors.blue,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.waves, color: Colors.white),
            SizedBox(width: 12),
            Text('Day 10: Riverpod State'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- HEADER BANNER ---
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00796B), Color(0xFF004D40)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text(
                    'Day 10 of 90',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Global State Management 🌊',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "ValueNotifier is great for local state, but what if you need to share data across multiple screens? Enter Riverpod!",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT: WHAT IS RIVERPOD ---
          Card(
            color: cardColor,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blue.withAlpha(40),
                        child: const Icon(Icons.share, color: Colors.blue),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Why Riverpod?',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Normally, you have to pass data down the widget tree using constructors. Riverpod lets you define a 'Provider' anywhere, and any widget can listen to it globally using a 'WidgetRef'.",
                    style: TextStyle(fontSize: 13, color: textColor),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "final myProvider = StateProvider<int>((ref) => 0);\n\n"
                      "class MyWidget extends ConsumerWidget {\n"
                      "  Widget build(context, ref) {\n"
                      "    int value = ref.watch(myProvider);\n"
                      "  }\n"
                      "}",
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- INTERACTIVE DEMO 1: COUNTER ---
          Text(
            '🎮 Demo 1: Global Counter',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          // Update the provider value!
                          ref.read(counterProvider.notifier).state--;
                        },
                        icon: const Icon(Icons.remove),
                        label: const Text('Minus'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          // Update the provider value!
                          ref.read(counterProvider.notifier).state++;
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- INTERACTIVE DEMO 2: THEME SWITCHER ---
          Text(
            '🎨 Demo 2: Theme Switcher',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Icon(
                isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: textColor,
                size: 32,
              ),
              title: Text(
                'Toggle Dark Mode',
                style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
              ),
              subtitle: Text(
                'This switches a global boolean provider',
                style: TextStyle(color: textColor),
              ),
              trailing: Switch(
                value: isDarkMode,
                onChanged: (value) {
                  // Update the boolean provider!
                  ref.read(darkModeProvider.notifier).state = value;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
