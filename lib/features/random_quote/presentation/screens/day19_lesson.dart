import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/quote_provider.dart';

class Day19LessonView extends ConsumerWidget {
  const Day19LessonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We watch the FutureProvider from the Presentation layer
    final quoteAsync = ref.watch(randomQuoteProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.architecture, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 19: Clean Architecture'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- HEADER BANNER ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text('Day 19 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.white24,
                    side: BorderSide.none,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Clean Architecture 🏗️',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "This entire screen (Presentation) has absolutely no idea that Dio or DummyJSON even exist! It only knows about the Domain layer.",
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            
            const Spacer(),

            // --- THE UI ---
            quoteAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.purple)),
              error: (error, stack) => Center(
                child: Text('Error: $error', style: const TextStyle(color: Colors.red)),
              ),
              data: (quote) => Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      const Icon(Icons.format_quote, size: 60, color: Colors.purple),
                      const SizedBox(height: 16),
                      Text(
                        '"${quote.text}"',
                        style: const TextStyle(fontSize: 22, fontStyle: FontStyle.italic),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '- ${quote.author}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Refresh Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  // We invalidate the provider to force it to run the API call again
                  ref.invalidate(randomQuoteProvider);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Get Another Quote'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
