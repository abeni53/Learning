import 'package:flutter/material.dart';

// =====================================================================
// DAY 47: ACCESSIBILITY (a11y) & SEMANTICS — Inclusive App Engineering
// ---------------------------------------------------------------------
// App stores and government regulations (like the European Accessibility Act)
// require accessible apps.
//
// Screen readers (TalkBack on Android, VoiceOver on iOS) don't "see"
// pixels on the screen. Instead, they read Flutter's invisible SEMANTICS TREE.
//
// In this lesson we master:
// 1. Semantics widget: Providing custom labels, hints & values for screen readers.
// 2. ExcludeSemantics: Hiding purely decorative icons/illustrations to stop clutter.
// 3. MergeSemantics: Combining multiple related widgets (like an avatar + name + status)
//    into a single accessible focus target.
// 4. Accessible touch targets: Enforcing minimum 48x48 tap bounds.
// =====================================================================

class Day47LessonView extends StatefulWidget {
  const Day47LessonView({super.key});

  @override
  State<Day47LessonView> createState() => _Day47LessonViewState();
}

class _Day47LessonViewState extends State<Day47LessonView> {
  bool _screenReaderSimEnabled = false;
  String _screenReaderSpokenText = 'Welcome. Double-tap items to explore semantics.';
  double _volume = 65.0;
  bool _isItemBookmarked = false;

  void _announce(String text) {
    setState(() {
      _screenReaderSpokenText = text;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.accessibility_new, color: Color(0xFF00B894)),
            SizedBox(width: 12),
            Text('Day 47: Accessibility & Semantics'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Section 1: Screen Reader / TalkBack Simulation Box
          Card(
            color: const Color(0xFF2D3436),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.record_voice_over, color: Color(0xFF55EFC4)),
                          SizedBox(width: 8),
                          Text(
                            'TalkBack / VoiceOver Simulator',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Switch(
                        value: _screenReaderSimEnabled,
                        activeColor: const Color(0xFF55EFC4),
                        onChanged: (val) => setState(() => _screenReaderSimEnabled = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF55EFC4).withOpacity(0.3)),
                    ),
                    child: Text(
                      _screenReaderSimEnabled
                          ? '🔊 "$_screenReaderSpokenText"'
                          : 'Turn switch ON to preview speech announcements as you tap.',
                      style: const TextStyle(
                        color: Color(0xFF55EFC4),
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 2: Bad vs Good Semantics Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1. Custom Semantics with Actions',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Buttons should announce what they do, current state, and action hint.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  Semantics(
                    button: true,
                    label: _isItemBookmarked ? 'Saved to bookmarks' : 'Not bookmarked',
                    hint: 'Double tap to toggle bookmark status',
                    onTap: () {
                      setState(() => _isItemBookmarked = !_isItemBookmarked);
                      _announce(_isItemBookmarked ? 'Bookmarked. Saved to reading list.' : 'Bookmark removed.');
                    },
                    child: InkWell(
                      onTap: () {
                        setState(() => _isItemBookmarked = !_isItemBookmarked);
                        _announce(_isItemBookmarked ? 'Bookmarked. Saved to reading list.' : 'Bookmark removed.');
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: _isItemBookmarked ? const Color(0xFFE8F5E9) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _isItemBookmarked ? Colors.green : Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isItemBookmarked ? Icons.bookmark : Icons.bookmark_border,
                              color: _isItemBookmarked ? Colors.green : Colors.black87,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isItemBookmarked ? 'Bookmarked' : 'Add to Wishlist',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _isItemBookmarked ? Colors.green : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 3: MergeSemantics Demo
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2. MergeSemantics (Single Target Focus)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Without MergeSemantics, TalkBack reads 3 separate confusing fragments. '
                    'MergeSemantics coalesces the row into one clear sentence.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  MergeSemantics(
                    child: InkWell(
                      onTap: () => _announce('Sara Jenkins, Lead Flutter Architect, Online now.'),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blueAccent,
                              child: Text('SJ', style: TextStyle(color: Colors.white)),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Sara Jenkins', style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text('Lead Flutter Architect', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ),
                            ExcludeSemantics(
                              child: Chip(
                                label: Text('Active', style: TextStyle(fontSize: 10, color: Colors.teal)),
                                backgroundColor: Color(0xFFE8F5E9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Section 4: Accessible Slider
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '3. Semantics on Range Sliders',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    value: '${_volume.round()} percent volume',
                    increasedValue: '${(_volume + 5).clamp(0, 100).round()} percent',
                    decreasedValue: '${(_volume - 5).clamp(0, 100).round()} percent',
                    onIncrease: () {
                      setState(() => _volume = (_volume + 5).clamp(0, 100));
                      _announce('Volume increased to ${_volume.round()} percent');
                    },
                    onDecrease: () {
                      setState(() => _volume = (_volume - 5).clamp(0, 100));
                      _announce('Volume decreased to ${_volume.round()} percent');
                    },
                    child: Slider(
                      value: _volume,
                      min: 0,
                      max: 100,
                      activeColor: const Color(0xFF00B894),
                      onChanged: (val) {
                        setState(() => _volume = val);
                        _announce('Volume set to ${_volume.round()} percent');
                      },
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
