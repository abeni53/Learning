import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Day14LessonView extends StatelessWidget {
  const Day14LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.upload, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 14: POST Requests'),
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
                colors: [Color(0xFFC2185B), Color(0xFF880E4F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 14 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'Sending Data to the API 🚀',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Until now, we have only ASKED for data (GET requests). Today, we learn how to SEND data to a server (POST requests) to create new records!",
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
                      CircleAvatar(backgroundColor: Colors.pink, child: Icon(Icons.send, color: Colors.white)),
                      SizedBox(width: 12),
                      Text('How http.post() works', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "When sending data (like a login form or a new post), you must include a 'body'. The body is usually a Dart Map converted into a JSON string using jsonEncode().",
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
                      "final url = Uri.parse('https://api.example.com/posts');\n"
                      "final response = await http.post(\n"
                      "  url,\n"
                      "  body: jsonEncode({'title': 'Hello', 'body': 'World'}),\n"
                      "  headers: {'Content-Type': 'application/json'},\n"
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
            '💬 Live Demo: Create a Post',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          const _CreatePostForm(),
        ],
      ),
    );
  }
}

// =====================================================================
// LIVE DEMO WIDGET (Form + POST Request)
// =====================================================================

class _CreatePostForm extends StatefulWidget {
  const _CreatePostForm();

  @override
  State<_CreatePostForm> createState() => _CreatePostFormState();
}

class _CreatePostFormState extends State<_CreatePostForm> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  
  bool _isLoading = false;
  String? _successMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  // The function that executes the POST request
  Future<void> _submitPost() async {
    // 1. Validate inputs
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields!'), backgroundColor: Colors.red),
      );
      return;
    }

    // 2. Start loading
    setState(() {
      _isLoading = true;
      _successMessage = null;
    });

    try {
      // 3. Prepare the URL and Data
      final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
      
      final postData = {
        'title': _titleController.text,
        'body': _bodyController.text,
        'userId': 1,
      };

      // 4. Make the POST request
      final response = await http.post(
        url,
        // We MUST tell the server we are sending JSON data
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        // We MUST convert our Dart Map into a JSON String
        body: jsonEncode(postData),
      );

      if (response.statusCode == 201) { // 201 means "Created"
        // The server echoes back the created object, including its new ID
        final responseData = jsonDecode(response.body);
        
        setState(() {
          _successMessage = "Success! Server created post with ID: ${responseData['id']}";
          _titleController.clear();
          _bodyController.clear();
        });
      } else {
        throw Exception('Failed to create post. Status: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      // 5. Stop loading regardless of success or failure
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Post Title',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bodyController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Post Content',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            
            // Show Success Message if it exists
            if (_successMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_successMessage!, style: const TextStyle(color: Colors.green))),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                // Disable button if loading
                onPressed: _isLoading ? null : _submitPost,
                child: _isLoading
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white))
                    : const Text('Send POST Request', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
