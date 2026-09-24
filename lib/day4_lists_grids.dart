/// DAY 4: ListView.builder, GridView & Scrollable Lists
/// Reference guide — the live lesson runs in the Flutter app (main.dart)
/// Run: flutter run -d chrome
library;

// ============================================================
// KEY CONCEPTS FOR DAY 4
// ============================================================
//
// 1. WHY ListView.builder?
//    - ListView(children: [...]) creates ALL widgets at once (bad for 1000+ items)
//    - ListView.builder() creates widgets ON DEMAND as user scrolls (lazy loading)
//    - Rule: If your list has more than ~20 items, ALWAYS use .builder
//
// 2. ListView.builder ANATOMY
//    ListView.builder(
//      itemCount: items.length,       // how many items total
//      itemBuilder: (context, index) { // builds ONE item at a time
//        return ListTile(
//          title: Text(items[index]),
//        );
//      },
//    )
//
// 3. GridView.builder
//    - Same lazy concept, but items are arranged in a GRID (rows & columns)
//    - Uses SliverGridDelegateWithFixedCrossAxisCount for column count
//    GridView.builder(
//      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//        crossAxisCount: 2,  // 2 columns
//      ),
//      itemCount: items.length,
//      itemBuilder: (context, index) => Card(...),
//    )
//
// 4. ListView.separated
//    - Like .builder but automatically inserts a separator between items
//    - Great for lists with dividers
//
// 5. PULL TO REFRESH
//    - Wrap ListView in a RefreshIndicator widget
//    - Provide an onRefresh async callback
//
// 6. REAL-WORLD PATTERNS
//    - ListTile: pre-built row with leading icon, title, subtitle, trailing
//    - Dismissible: swipe-to-delete
//    - Card wrapping: gives elevation & rounded corners to each item


void main() {
  print('========================================');
  print('📚 DAY 4: LISTVIEW, GRIDVIEW & SCROLLING');
  print('========================================\n');

  print('This file is a REFERENCE GUIDE.');
  print('The interactive lesson runs in the Flutter app.\n');

  // Demonstrate the builder pattern concept
  print('ListView.builder vs ListView:');
  print('');
  print('  ❌ ListView(children: [Widget1, Widget2, ..., Widget1000])');
  print('     → Creates ALL 1000 widgets immediately (wasteful!)');
  print('');
  print('  ✅ ListView.builder(itemCount: 1000, itemBuilder: ...)');
  print('     → Creates only ~10 visible widgets (lazy & fast!)');
  print('');

  // Simulate building items lazily
  final items = List.generate(5, (i) => 'Product #${i + 1}');
  print('Simulated list items:');
  for (var item in items) {
    print('  📦 $item');
  }

  print('\n========================================');
  print('🎉 Now run the Flutter app for live demos!');
  print('========================================');
}
