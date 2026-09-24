import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// =====================================================================
// 1. THE DATA MODEL (Dart Class)
// =====================================================================
// Instead of passing around messy Maps like: data['title']
// We create a strict blueprint for our data. This prevents typos and crashes!

class Todo {
  final int id;
  final String title;
  final bool completed;

  Todo({
    required this.id,
    required this.title,
    required this.completed,
  });

  // The "Factory Constructor"
  // This takes raw JSON (a Map) from the internet and converts it into a safe Dart Object.
  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as int,
      title: json['title'] as String,
      completed: json['completed'] as bool,
    );
  }
}

// =====================================================================
// 2. RIVERPOD PROVIDER (Using our Model)
// =====================================================================

// Notice this is FutureProvider<List<Todo>> instead of List<dynamic>
final todosProvider = FutureProvider<List<Todo>>((ref) async {
  final url = Uri.parse('https://jsonplaceholder.typicode.com/todos');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final List<dynamic> jsonList = jsonDecode(response.body);
    
    // The magic mapping step:
    // Convert the List of raw JSON maps into a List of strict Todo objects!
    return jsonList.map((jsonMap) => Todo.fromJson(jsonMap)).toList();
  } else {
    throw Exception('Failed to load todos');
  }
});

// =====================================================================
// 3. WIDGET UI
// =====================================================================

class Day13LessonView extends ConsumerWidget {
  const Day13LessonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsyncValue = ref.watch(todosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.data_object, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 13: JSON to Dart Models'),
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
                colors: [Color(0xFF00695C), Color(0xFF004D40)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 13 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Data Models (Safety First) 🛡️',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Relying on raw JSON like post['titel'] is dangerous because a typo will crash your app. Today, we learn how to convert raw internet JSON into safe, predictable Dart Classes.",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT CARD ---
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(backgroundColor: Colors.teal, child: Icon(Icons.security, color: Colors.white)),
                      SizedBox(width: 12),
                      Text('The fromJson Factory', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "You will write this exact pattern in almost every Flutter app you ever build. It translates messy internet data into a strict Dart object.",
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
                      "factory Todo.fromJson(Map<String, dynamic> json) {\n"
                      "  return Todo(\n"
                      "    id: json['id'],\n"
                      "    title: json['title'],\n"
                      "  );\n"
                      "}",
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            '💬 Live Demo: To-Do List (Type Safe)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Card(
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: 400,
              child: todosAsyncValue.when(
                loading: () => const Center(child: CircularProgressIndicator(color: Colors.teal)),
                error: (error, stack) => Center(child: Text('Error: $error', style: const TextStyle(color: Colors.red))),
                data: (todos) {
                  // Notice how 'todos' is a List<Todo> now! Not a List<dynamic>.
                  // We get full autocomplete when we type 'todo.'
                  return ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index]; // This is a safe Todo object!

                      return CheckboxListTile(
                        value: todo.completed, // Safe access! No brackets needed.
                        onChanged: (val) {
                          // In a real app, we would update the API here.
                          // For now, just show a snackbar!
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Todo #${todo.id} is read-only in this demo!')),
                          );
                        },
                        title: Text(
                          todo.title, // Safe access!
                          style: TextStyle(
                            decoration: todo.completed ? TextDecoration.lineThrough : null,
                            color: todo.completed ? Colors.grey : null,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
