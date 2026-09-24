import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// =====================================================================
// RIVERPOD FUTURE PROVIDER (API State Management)
// =====================================================================

// FutureProvider is Riverpod's magical way of handling async data (like APIs).
// It automatically handles the Loading, Success, and Error states for you!
final randomUserProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  // We use a free API that returns a random fake user profile
  final url = Uri.parse('https://randomuser.me/api/');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    // The API returns a JSON object with a "results" list. We grab the first user.
    final data = jsonDecode(response.body);
    return data['results'][0];
  } else {
    throw Exception('Failed to load user data');
  }
});

// =====================================================================
// WIDGET
// =====================================================================

class Day11LessonView extends ConsumerWidget {
  const Day11LessonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the FutureProvider!
    // Instead of giving us the raw data, it gives us an "AsyncValue"
    final userAsyncValue = ref.watch(randomUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.cloud_sync, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 11: Riverpod & APIs'),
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
                colors: [Color(0xFF673AB7), Color(0xFF4527A0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 11 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Managing API States 🌩️',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "On Day 9, we used FutureBuilder for an API. But it was messy. Today, we use Riverpod's FutureProvider to handle Loading, Data, and Errors elegantly!",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT ---
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(backgroundColor: Colors.deepPurpleAccent, child: Icon(Icons.code, color: Colors.white)),
                      SizedBox(width: 12),
                      Text('The .when() Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "When you watch a FutureProvider, Riverpod gives you an AsyncValue. You use the `.when()` method to tell the UI exactly what to draw in all 3 possible states.",
                    style: TextStyle(fontSize: 13),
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
                      "return userAsyncValue.when(\n"
                      "  data: (user) => Text(user['name']),\n"
                      "  loading: () => CircularProgressIndicator(),\n"
                      "  error: (err, stack) => Text('Failed!'),\n"
                      ");",
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            '🎮 Live API Demo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // --- THE RIVERPOD MAGIC HAPPENS HERE ---
          Card(
            elevation: 4,
            child: Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              // The magic .when() method!
              child: userAsyncValue.when(
                // 1. DATA STATE
                data: (user) {
                  final firstName = user['name']['first'] as String;
                  final lastName = user['name']['last'] as String;
                  final name = "$firstName $lastName";
                  final email = user['email'];

                  return Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.deepPurpleAccent,
                        child: Text(
                          "${firstName[0]}${lastName[0]}",
                          style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(email, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          // This triggers the FutureProvider to fetch new data!
                          ref.invalidate(randomUserProvider);
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Fetch Another User'),
                      )
                    ],
                  );
                },
                // 2. LOADING STATE
                loading: () => const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Fetching random user from internet...'),
                  ],
                ),
                // 3. ERROR STATE
                error: (error, stackTrace) => Column(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text('Error: $error', style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(randomUserProvider),
                      child: const Text('Try Again'),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
