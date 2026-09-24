import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Day17LessonView extends StatefulWidget {
  const Day17LessonView({super.key});

  @override
  State<Day17LessonView> createState() => _Day17LessonViewState();
}

class _Day17LessonViewState extends State<Day17LessonView> {
  final _nameController = TextEditingController();
  String _savedName = "No name saved yet";

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // --- 1. READ DATA FROM LOCAL STORAGE ---
  Future<void> _loadSavedData() async {
    // Get the instance of SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    
    setState(() {
      // Read the string saved under the key 'username'
      // If it doesn't exist yet, it returns null, so we provide a fallback using ??
      _savedName = prefs.getString('username') ?? "No name saved yet";
    });
  }

  // --- 2. WRITE DATA TO LOCAL STORAGE ---
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save the text from the TextField under the key 'username'
    await prefs.setString('username', _nameController.text);
    
    // Clear the text field and reload the UI
    _nameController.clear();
    await _loadSavedData();
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Name saved to physical device memory! 💾'), backgroundColor: Colors.green),
    );
  }

  // --- 3. DELETE DATA FROM LOCAL STORAGE ---
  Future<void> _deleteData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Remove the specific key
    await prefs.remove('username');
    
    await _loadSavedData();
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Name deleted! 🗑️'), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.save, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 17: Local Storage'),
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
                colors: [Color(0xFF33691E), Color(0xFF1B5E20)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('Day 17 of 90', style: TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.white24,
                  side: BorderSide.none,
                ),
                SizedBox(height: 12),
                Text(
                  'SharedPreferences 💾',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  "Most data disappears when you completely close an app. Today, we learn how to save tiny bits of data directly to the device's physical memory so it survives app restarts!",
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
                      CircleAvatar(backgroundColor: Colors.lightGreen, child: Icon(Icons.key, color: Colors.white)),
                      SizedBox(width: 12),
                      Text('Key-Value Pairs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "SharedPreferences works like a giant dictionary. You save a piece of data (the Value) and give it a name (the Key). To read it later, you just ask for that Key!",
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
                      "// Write Data\n"
                      "prefs.setString('username', 'John');\n"
                      "prefs.setBool('isDarkMode', true);\n\n"
                      "// Read Data\n"
                      "final name = prefs.getString('username');",
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.greenAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            '💬 Live Demo: Save Your Name',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'Currently Saved Name:',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _savedName,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.lightGreen),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Enter a new name to save',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: _saveData,
                          icon: const Icon(Icons.save),
                          label: const Text('Save Data'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: _deleteData,
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          const Center(
            child: Text(
              "PRO TIP: Try saving a name, then completely refreshing the page in your browser. The name will still be there!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
