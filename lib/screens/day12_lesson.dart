import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// =====================================================================
// RIVERPOD FUTURE PROVIDER (List of Data)
// =====================================================================

// This time, instead of fetching ONE user, we fetch a LIST of posts!
final postsProvider = FutureProvider<List<dynamic>>((ref) async {
  final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    // jsonDecode will return a List because the JSON from the API is an array [ ... ]
    return jsonDecode(response.body);
  } else {
    throw Exception('Failed to load posts');
  }
});

// =====================================================================
// WIDGET
// =====================================================================

class Day12LessonView extends ConsumerWidget {
  const Day12LessonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsyncValue = ref.watch(postsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.list_alt, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 12: APIs & Lists'),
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
                colors: [Color(0xFFE65100), Color(0xFFBF360C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 12 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Rendering Lists from APIs 📜',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Most apps (Twitter, Instagram, WhatsApp) are just giant lists of data fetched from an API. Today, we combine Day 4 (ListView) and Day 11 (Riverpod APIs)!",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- THE LISTVIEW.BUILDER DEMO ---
          const Text(
            '💬 Live Demo: Forum Posts',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // We put the API list inside a Card with a fixed height so it scrolls independently
          Card(
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: 400, // Fixed height for the scrolling list
              child: postsAsyncValue.when(
                loading: () => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Colors.deepOrange),
                      SizedBox(height: 16),
                      Text('Downloading posts...'),
                    ],
                  ),
                ),
                error: (error, stack) => Center(
                  child: Text('Error: $error', style: const TextStyle(color: Colors.red)),
                ),
                data: (posts) {
                  // posts is a List of Maps!
                  return ListView.separated(
                    itemCount: posts.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final post = posts[index];
                      final title = post['title'] as String;
                      final body = post['body'] as String;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepOrange.withValues(alpha: 0.2),
                          child: Text('${index + 1}', style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          // Show a mini dialog when tapped
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Tapped Post #${post['id']}")),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(postsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh Posts'),
          ),
        ],
      ),
    );
  }
}
