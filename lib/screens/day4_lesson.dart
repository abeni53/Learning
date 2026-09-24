import 'package:flutter/material.dart';

class Day4LessonView extends StatefulWidget {
  const Day4LessonView({super.key});

  @override
  State<Day4LessonView> createState() => _Day4LessonViewState();
}

class _Day4LessonViewState extends State<Day4LessonView> {
  // Our initial list of 30 products
  final List<String> _allProducts = List.generate(
    30,
    (i) => 'Product #${i + 1}',
  );

  // The list currently shown on screen (changes when searching)
  List<String> _filteredProducts = [];

  // Toggle for Challenge 2 (switching to grid view)
  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    _filteredProducts = List.from(_allProducts); // Initially show all
  }

  // CHALLENGE 1: Search / Filter Logic
  void _filterSearchResults(String query) {
    setState(() {
      _filteredProducts = _allProducts
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  // CHALLENGE 3: Swipe to Delete + Undo Logic
  void _removeItem(int index) {
    final deletedItem = _filteredProducts[index];

    setState(() {
      _filteredProducts.removeAt(index);
      _allProducts.remove(deletedItem); // Remove from master list too
    });

    // Clear any existing snackbars before showing a new one
    ScaffoldMessenger.of(context).clearSnackBars();

    // Show the SnackBar with the Undo action
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$deletedItem deleted'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.amber,
          onPressed: () {
            setState(() {
              // Put the item back if they click undo
              _filteredProducts.insert(index, deletedItem);
              _allProducts.add(deletedItem);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.checklist, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 4: Lists & Grids'),
          ],
        ),
      ),
      body: Column(
        children: [
          // The Search Bar & View Toggle Row
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: _filterSearchResults,
                    decoration: InputDecoration(
                      labelText: "Search products...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Toggle Button
                IconButton(
                  icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
                  iconSize: 32,
                  color: Colors.amber,
                  onPressed: () {
                    setState(() {
                      _isGridView = !_isGridView;
                    });
                  },
                  tooltip: 'Toggle View',
                ),
              ],
            ),
          ),

          // The Main Content (List or Grid)
          Expanded(
            child: _filteredProducts.isEmpty
                ? const Center(child: Text("No products found 😢"))
                : (_isGridView ? _buildGrid() : _buildList()),
          ),
        ],
      ),
    );
  }

  // --- LIST VIEW FORMAT ---
  Widget _buildList() {
    return ListView.builder(
      itemCount: _filteredProducts.length,
      itemBuilder: (context, index) {
        final item = _filteredProducts[index];

        return Dismissible(
          key: Key(item), // Must have a unique key for Dismissible!
          background: Container(
            color: Colors.red.shade700,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(
              Icons.delete_sweep,
              color: Colors.white,
              size: 30,
            ),
          ),
          direction: DismissDirection.endToStart, // Only swipe left
          onDismissed: (direction) => _removeItem(index),
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF02569B),
                child: Icon(Icons.inventory_2, color: Colors.white),
              ),
              title: Text(
                item,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Swipe left to delete'),
            ),
          ),
        );
      },
    );
  }

  // --- CHALLENGE 2: 3-COLUMN GRID VIEW ---
  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // <--- Here is the 3 column magic!
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85, // Adjusts height vs width of the boxes
      ),
      itemCount: _filteredProducts.length,
      itemBuilder: (context, index) {
        final item = _filteredProducts[index];
        return Card(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2, size: 36, color: Colors.blueAccent),
              const SizedBox(height: 12),
              Text(
                item,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}
