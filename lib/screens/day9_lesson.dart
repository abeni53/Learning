import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Day9LessonView extends StatelessWidget {
  const Day9LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.wifi, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 9: REST APIs & JSON'),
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
                colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 9 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Talking to the Internet 🌐',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Learn how to fetch live data from the web using the HTTP package, parse JSON, and display it beautifully using a FutureBuilder.",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- CONCEPT 1: REST API ---
          _buildConceptCard(
            title: '1. What is a REST API?',
            description: 'An API allows your app to request data from a server. We use the GET method to retrieve data. The data usually comes back formatted as JSON.',
            icon: Icons.cloud_download,
            color: Colors.blueAccent,
            code: "import 'package:http/http.dart' as http;\n\n"
                "final url = Uri.parse('https://api.example.com/users');\n"
                "final response = await http.get(url);",
          ),
          const SizedBox(height: 16),

          // --- CONCEPT 2: JSON Parsing ---
          _buildConceptCard(
            title: '2. Parsing JSON',
            description: 'JSON is a giant string of text. We use dart:convert to decode it into a Dart Map (dictionary) or List so we can easily read the values.',
            icon: Icons.data_object,
            color: Colors.deepOrange,
            code: "import 'dart:convert';\n\n"
                "if (response.statusCode == 200) {\n"
                "  final data = jsonDecode(response.body);\n"
                "  print(data['name']); // Reads a JSON field\n"
                "}",
          ),
          const SizedBox(height: 24),

          // --- LIVE DEMO ---
          const Text(
            '🎮 Interactive Demo (Live Data)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const _ApiDemoWidget(),
          const SizedBox(height: 24),

          // --- CHALLENGE ---
          Card(
            color: colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.workspace_premium, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        '🎯 Day 9 Challenge',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'The demo below fetches a random quote every time you tap the button.\n\n'
                    'Go into `lib/screens/day9_lesson.dart` and modify the code so that when the API fails (e.g. no internet connection), it shows a custom Error widget instead of crashing!',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConceptCard({
    required String title,
    required String description,
    required String code,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: color.withAlpha(40), child: Icon(icon, color: color)),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
              ],
            ),
            const SizedBox(height: 12),
            Text(description, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                code,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------------
// LIVE DEMO WIDGET (Using http & FutureBuilder)
// ----------------------------------------------------------------------
class _ApiDemoWidget extends StatefulWidget {
  const _ApiDemoWidget();

  @override
  State<_ApiDemoWidget> createState() => _ApiDemoWidgetState();
}

class _ApiDemoWidgetState extends State<_ApiDemoWidget> {
  // A Future that holds our data request
  Future<Map<String, dynamic>>? _quoteFuture;

  // The function that actually calls the API
  Future<Map<String, dynamic>> _fetchRandomQuote() async {
    // We use a free, public API for generating dummy data
    final url = Uri.parse('https://dummyjson.com/quotes/random');
    
    // Make the GET request
    final response = await http.get(url);

    if (response.statusCode == 200) {
      // If the server returns a 200 OK response, parse the JSON.
      return jsonDecode(response.body);
    } else {
      // If the server did not return a 200 OK response, throw an exception.
      throw Exception('Failed to load quote or internet lost connect');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // FutureBuilder automatically listens to a Future and rebuilds the UI
            // based on the status (waiting, error, success).
            if (_quoteFuture == null)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Tap the button to fetch a quote!'),
              )
            else
              FutureBuilder<Map<String, dynamic>>(
                future: _quoteFuture,
                builder: (context, snapshot) {
                  // State 1: WAITING
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    );
                  } 
                  // State 2: ERROR
                  else if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
                    );
                  } 
                  // State 3: SUCCESS (Data received)
                  else if (snapshot.hasData) {
                    final quote = snapshot.data!['quote'];
                    final author = snapshot.data!['author'];
                    
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(Icons.format_quote, size: 40, color: Colors.blueAccent),
                          Text(
                            '"$quote"',
                            style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '- $author',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
              
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Trigger the fetch and tell the UI to rebuild!
                  setState(() {
                    _quoteFuture = _fetchRandomQuote();
                  });
                },
                icon: const Icon(Icons.download),
                label: const Text('Fetch Random Quote'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
