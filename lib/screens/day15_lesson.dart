import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

// =====================================================================
// THE DIO CLIENT (Industry Standard)
// =====================================================================
// Instead of using 'http' everywhere, professional apps use a single Dio instance.
// We configure it once with a Base URL and Timeouts, and use it everywhere!

final dioClient = Dio(
  BaseOptions(
    baseUrl: 'https://jsonplaceholder.typicode.com', // Base URL for all requests
    connectTimeout: const Duration(seconds: 5),      // Fails if it takes too long
    receiveTimeout: const Duration(seconds: 3),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ),
);

// =====================================================================
// WIDGET
// =====================================================================

class Day15LessonView extends StatefulWidget {
  const Day15LessonView({super.key});

  @override
  State<Day15LessonView> createState() => _Day15LessonViewState();
}

class _Day15LessonViewState extends State<Day15LessonView> {
  bool _isLoading = false;
  String _result = 'Press the button to fetch data using Dio!';

  // --- THE DIO REQUEST ---
  Future<void> _fetchDataWithDio() async {
    setState(() {
      _isLoading = true;
      _result = 'Fetching data securely...';
    });

    try {
      // Notice how clean this is! 
      // 1. We don't need Uri.parse()
      // 2. We don't need to type the full URL because of our BaseOptions
      final response = await dioClient.get('/users/1');

      setState(() {
        // 3. We don't need jsonDecode()! Dio automatically parses JSON into a Dart Map!
        final userName = response.data['name'];
        final userEmail = response.data['email'];
        _result = 'Success!\nName: $userName\nEmail: $userEmail';
      });
    } on DioException catch (e) {
      // Dio gives us extremely detailed error messages
      setState(() {
        if (e.type == DioExceptionType.connectionTimeout) {
          _result = 'Error: The server took too long to respond!';
        } else {
          _result = 'Dio Error: ${e.message}';
        }
      });
    } catch (e) {
      setState(() {
        _result = 'Unknown Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.rocket_launch, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 15: The Dio Package'),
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
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 15 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'The Professional HTTP Client 🚀',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "The standard 'http' package is great for beginners, but industry apps use 'dio'. It automatically decodes JSON, handles timeouts, and supports global configurations!",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- COMPARISON CARD ---
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.compare_arrows, color: Colors.white)),
                      SizedBox(width: 12),
                      Text('http vs dio', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  const Text('❌ The old way (http)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: Colors.red.withValues(alpha: 0.1),
                    child: const Text(
                      "final url = Uri.parse('https://api.com/users/1');\n"
                      "final response = await http.get(url);\n"
                      "final data = jsonDecode(response.body);",
                      style: TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  const Text('✅ The new way (dio)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: Colors.green.withValues(alpha: 0.1),
                    child: const Text(
                      "// Assuming Dio is configured with 'https://api.com'\n"
                      "final response = await dio.get('/users/1');\n"
                      "final data = response.data; // Already parsed!",
                      style: TextStyle(fontFamily: 'monospace', fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            '💬 Live Demo: Dio in Action',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _isLoading 
                      ? const Center(child: CircularProgressIndicator())
                      : Text(
                          _result, 
                          style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                      onPressed: _isLoading ? null : _fetchDataWithDio,
                      icon: const Icon(Icons.download),
                      label: const Text('Fetch Data (Dio)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
