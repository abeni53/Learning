import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class Day27LessonView extends StatefulWidget {
  const Day27LessonView({super.key});

  @override
  State<Day27LessonView> createState() => _Day27LessonViewState();
}

class _Day27LessonViewState extends State<Day27LessonView> {
  bool _isHiveInitialized = false;
  late Box<String> _notesBox;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    // 1. Initialize Hive (required once per app run, usually in main.dart)
    // For this lesson, we do it safely here.
    await Hive.initFlutter();
    
    // 2. Open a "Box" (Think of a Box like a database table or a collection)
    _notesBox = await Hive.openBox<String>('my_notes');
    
    setState(() {
      _isHiveInitialized = true;
    });
  }

  void _addNote() {
    if (_controller.text.trim().isEmpty) return;
    
    // 3. Write data to the box!
    // Hive automatically gives it a unique integer key when using .add()
    _notesBox.add(_controller.text.trim());
    _controller.clear();
  }

  void _deleteNote(int index) {
    // 4. Delete data from the box by its index (or key)
    _notesBox.deleteAt(index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 27: Hive Local Database'),
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black87,
      ),
      body: !_isHiveInitialized
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Hive 🐝',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amber),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'SharedPreferences is only meant for tiny things (like a boolean for dark mode). '
                    'For storing large lists, cached JSON, or offline data, you need a high-performance NoSQL database like Hive.\n\n'
                    'Bonus: Hive provides a ValueListenableBuilder that automatically rebuilds your UI '
                    'the millisecond the database changes—no setState() required!',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            hintText: 'Write a note (survives restarts)...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                        ),
                        onPressed: _addNote,
                        child: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    // 5. ValueListenableBuilder listens to the Box!
                    // If ANY data is added, modified, or deleted in _notesBox anywhere in the app,
                    // this specific widget will instantly rebuild!
                    child: ValueListenableBuilder(
                      valueListenable: _notesBox.listenable(),
                      builder: (context, Box<String> box, _) {
                        if (box.isEmpty) {
                          return const Center(child: Text('No notes yet!'));
                        }

                        return ListView.builder(
                          itemCount: box.length,
                          itemBuilder: (context, index) {
                            final note = box.getAt(index);
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.note, color: Colors.amber),
                                title: Text(note ?? ''),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _deleteNote(index),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
