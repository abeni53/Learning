import 'package:flutter/material.dart';

class Day26LessonView extends StatelessWidget {
  const Day26LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Notice there is NO standard AppBar here!
      // We are using a CustomScrollView to control the entire screen's scrolling behavior.
      body: CustomScrollView(
        slivers: [
          // ------------------------------------------------------------------
          // 1. SLIVER APP BAR (The Collapsing Header)
          // ------------------------------------------------------------------
          SliverAppBar(
            expandedHeight: 250.0, // How tall it is when fully expanded
            pinned: true,          // Should it stay visible at the top when scrolling?
            floating: false,       // Should it appear instantly when scrolling up?
            stretch: true,         // Allows it to stretch when pulling down at the very top
            backgroundColor: Colors.deepPurple,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Advanced Slivers',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // A cool background image
                  Image.network(
                    'https://images.unsplash.com/photo-1550745165-9bc0b252726f?q=80&w=1000&auto=format&fit=crop',
                    fit: BoxFit.cover,
                  ),
                  // A dark gradient overlay to make the text readable
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ------------------------------------------------------------------
          // 2. SLIVER TO BOX ADAPTER (For normal widgets)
          // ------------------------------------------------------------------
          // You cannot put a normal widget (like a Container or Text) directly inside a CustomScrollView.
          // You must wrap it in a SliverToBoxAdapter!
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'What are Slivers?',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'A "Sliver" is just a portion of a scrollable area. By using Slivers, you can combine '
                    'Lists, Grids, and Collapsing Headers all into one giant, buttery-smooth scrolling view!',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

          // ------------------------------------------------------------------
          // 3. SLIVER GRID (A scrolling grid)
          // ------------------------------------------------------------------
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10.0,
                crossAxisSpacing: 10.0,
                childAspectRatio: 1.5,
              ),
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.deepPurple[(index % 9 + 1) * 100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text('Grid Item $index', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  );
                },
                childCount: 6, // Show 6 grid items
              ),
            ),
          ),

          // Just some spacing
          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // ------------------------------------------------------------------
          // 4. SLIVER LIST (A scrolling list)
          // ------------------------------------------------------------------
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (BuildContext context, int index) {
                return ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.deepPurple, child: Icon(Icons.person, color: Colors.white)),
                  title: Text('List Item $index'),
                  subtitle: const Text('Slivers make combining lists and grids easy.'),
                );
              },
              childCount: 15, // Show 15 list items below the grid!
            ),
          ),
        ],
      ),
    );
  }
}
