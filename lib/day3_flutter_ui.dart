/// DAY 3: Flutter UI & Widget Fundamentals
/// This file is a reference guide — the real lesson runs in the Flutter app (main.dart)
/// Run: flutter run -d chrome  (or your preferred device)
library;

// ============================================================
// KEY CONCEPTS FOR DAY 3
// ============================================================
//
// 1. EVERYTHING IN FLUTTER IS A WIDGET
//    - Text, Button, Image, Padding, even the entire App — all widgets.
//    - Widgets form a TREE (parent → children).
//
// 2. StatelessWidget vs StatefulWidget
//    ┌────────────────────┬──────────────────────┐
//    │  StatelessWidget   │   StatefulWidget      │
//    ├────────────────────┼──────────────────────┤
//    │  Immutable         │   Mutable state       │
//    │  No setState()     │   Uses setState()     │
//    │  Rebuilt by parent │   Can rebuild itself   │
//    │  Ex: Text, Icon    │   Ex: Checkbox, Form   │
//    └────────────────────┴──────────────────────┘
//
// 3. LAYOUT WIDGETS (The Big 5)
//    - Column:    Arranges children VERTICALLY (↓)
//    - Row:       Arranges children HORIZONTALLY (→)
//    - Stack:     Overlaps children on top of each other (layers)
//    - Container: A box with padding, margin, decoration, size
//    - Expanded:  Takes up remaining available space in Row/Column
//
// 4. ALIGNMENT & SPACING
//    - MainAxisAlignment:  Along the primary direction (vertical in Column)
//    - CrossAxisAlignment: Perpendicular to main axis (horizontal in Column)
//    - SizedBox:           Fixed spacing between widgets
//    - Padding:            Space INSIDE a widget's boundary
//    - Spacer:             Flexible empty space in Row/Column


void main() {
  print('========================================');
  print('📚 DAY 3: FLUTTER UI & WIDGET CONCEPTS');
  print('========================================\n');

  print('This file is a REFERENCE GUIDE.');
  print('The interactive lesson runs in the Flutter app.');
  print('Run: flutter run -d chrome\n');

  // Demonstrate the widget tree concept in text form
  print('Widget Tree Example:');
  print('  MaterialApp');
  print('  └── Scaffold');
  print('      ├── AppBar');
  print('      │   └── Text("My App")');
  print('      └── Body');
  print('          └── Column');
  print('              ├── Text("Hello")');
  print('              ├── SizedBox(height: 16)');
  print('              ├── Row');
  print('              │   ├── Icon(Icons.star)');
  print('              │   └── Text("Rating: 4.8")');
  print('              └── ElevatedButton("Click Me")');
  print('');

  // Column vs Row
  print('Column vs Row:');
  print('  Column → children stack VERTICALLY   (↓)');
  print('  Row    → children stack HORIZONTALLY  (→)');
  print('');

  // Container properties
  print('Container Properties:');
  print('  padding  → space INSIDE the box');
  print('  margin   → space OUTSIDE the box');
  print('  decoration → colors, borders, gradients, shadows');
  print('  width/height → explicit sizing');
  print('');

  print('========================================');
  print('🎉 Now run the Flutter app to see it live!');
  print('========================================');
}
