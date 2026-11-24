import 'package:flutter/material.dart';

class Day67LessonView extends StatefulWidget {
  const Day67LessonView({super.key});

  @override
  State<Day67LessonView> createState() => _Day67LessonViewState();
}

class _Day67LessonViewState extends State<Day67LessonView> {
  // ── PR Review Simulator ─────────────────────────────────────────────
  int _selectedPrIndex = 0;
  final Map<int, String> _selectedFeedbackStyle = {};

  static const _prScenarios = <Map<String, dynamic>>[
    {
      'title': 'PR #412: Add UserProfileCard with inline API call',
      'author': 'Junior Dev',
      'snippet': '''class UserProfileCard extends StatefulWidget {
  @override
  State<UserProfileCard> createState() => _UserProfileCardState();
}
// Calls http.get() directly inside build()!''',
      'issue': 'Network call inside build() triggers on every rebuild.',
      'nit': 'This is wrong. Move http.get out of build.',
      'senior':
          'Non-blocking question: Calling http.get inside build() will re-fire '
          'on every parent rebuild. What do you think about lifting this into '
          'a FutureProvider or initState + repository so the widget stays pure?',
    },
    {
      'title': 'PR #418: Massive 900-line CheckoutBloc refactor',
      'author': 'Mid-Level Dev',
      'snippet': '''// 38 files changed, +1,420 / -890 lines
// Mixes state refactor, pubspec upgrades, and typo fixes.''',
      'issue': 'Oversized PR mixes unrelated concerns, making review risky.',
      'nit': 'Too big, split it up.',
      'senior':
          'Great cleanup! Since this touches 38 files across dependencies and '
          'checkout state, could we split out the pubspec upgrade into its own '
          'small PR first? That makes the state machine diff much easier to verify.',
    },
    {
      'title': 'PR #425: CustomPainter animation without shouldRepaint',
      'author': 'Mid-Level Dev',
      'snippet': '''class PulsePainter extends CustomPainter {
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}''',
      'issue': 'Always returning true forces raster repaints even when idle.',
      'nit': 'shouldRepaint => true hurts FPS.',
      'senior':
          'Suggestion (perf): Returning true in shouldRepaint repaints even '
          'when progress is unchanged. Comparing oldDelegate.progress != progress '
          'keeps idle frames free.',
    },
  ];

  // ── Tech Debt Triage Matrix ─────────────────────────────────────────
  int _selectedDebtIndex = 0;

  static const _debtItems = <Map<String, dynamic>>[
    {
      'title': 'Legacy Provider → Riverpod migration',
      'impact': 'Medium',
      'effort': 'High',
      'quadrant': 'Strategic Project (Schedule incrementally)',
      'action': 'Migrate feature-by-feature on new screens; avoid big-bang rewrites.',
    },
    {
      'title': 'Missing mounted check after async gap',
      'impact': 'High',
      'effort': 'Low',
      'quadrant': 'Quick Win (Fix immediately)',
      'action': 'Prevents production StateError crashes. Fix in current sprint.',
    },
    {
      'title': 'Inconsistent trailing commas in 4 files',
      'impact': 'Low',
      'effort': 'Low',
      'quadrant': 'Automate (CI lint/format)',
      'action': 'Do not spend review cycles on formatting; let dart format enforce it.',
    },
    {
      'title': 'Custom router rewrite before v2 launch',
      'impact': 'Low',
      'effort': 'High',
      'quadrant': 'Defer / Avoid',
      'action': 'Current GoRouter setup works; rewriting delays user-facing value.',
    },
  ];

  // ── RFC Readiness Checklist ─────────────────────────────────────────
  final Map<String, bool> _rfcChecks = {
    'Problem statement & measurable goal': false,
    'Non-goals explicitly scoped out': false,
    'At least 2 alternatives evaluated': false,
    'Migration & rollback plan included': false,
    'Team sign-off & owner assigned': false,
  };

  @override
  Widget build(BuildContext context) {
    final pr = _prScenarios[_selectedPrIndex];
    final style = _selectedFeedbackStyle[_selectedPrIndex];
    final debt = _debtItems[_selectedDebtIndex];
    final rfcProgress =
        _rfcChecks.values.where((v) => v).length / _rfcChecks.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 67 · Engineering Leadership'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Concept Card ──────────────────────────────────────────
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🧭 Staff/Senior Engineering Habits',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Code reviews teach & unblock — never gatekeep\n'
                    '• Separate blocking bugs from optional nits\n'
                    '• Write RFCs before large architectural shifts\n'
                    '• Triage tech debt by Impact × Effort\n'
                    '• Multiply team output through docs & mentoring',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── PR Review Simulator ───────────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🔍 Code Review Simulator',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_prScenarios.length, (i) {
                      final selected = i == _selectedPrIndex;
                      return ChoiceChip(
                        label: Text('PR #${i + 1}'),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                          fontWeight: selected ? FontWeight.bold : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedPrIndex = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    pr['title'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Author: ${pr['author']} · Issue: ${pr['issue']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      pr['snippet'] as String,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Colors.amberAccent,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Choose review tone:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('tone_blunt'),
                          onPressed: () => setState(
                            () => _selectedFeedbackStyle[_selectedPrIndex] =
                                'blunt',
                          ),
                          child: const Text('Blunt / Terse'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          key: const Key('tone_senior'),
                          onPressed: () => setState(
                            () => _selectedFeedbackStyle[_selectedPrIndex] =
                                'senior',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0175C2),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Constructive'),
                        ),
                      ),
                    ],
                  ),
                  if (style != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: style == 'senior'
                            ? Colors.green.withAlpha(25)
                            : Colors.red.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: style == 'senior'
                              ? Colors.green
                              : Colors.redAccent,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            style == 'senior'
                                ? '✅ Actionable & Respectful'
                                : '⚠️ Unhelpful / Demotivating',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: style == 'senior'
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            style == 'senior'
                                ? pr['senior'] as String
                                : pr['nit'] as String,
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Tech Debt Triage Matrix ───────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '⚖️ Tech Debt Triage (Impact × Effort)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_debtItems.length, (i) {
                      final item = _debtItems[i];
                      final selected = i == _selectedDebtIndex;
                      return ChoiceChip(
                        label: Text('Debt ${i + 1}: ${item['impact']}'),
                        selected: selected,
                        selectedColor: const Color(0xFF6C5CE7),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedDebtIndex = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    debt['title'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Chip(
                        label: Text('Impact: ${debt['impact']}'),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text('Effort: ${debt['effort']}'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt['quadrant'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C5CE7),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          debt['action'] as String,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── RFC Readiness Checklist ───────────────────────────────
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📝 Architecture RFC Checklist',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._rfcChecks.entries.map((entry) {
                    return CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        entry.key,
                        style: TextStyle(
                          fontSize: 14,
                          decoration: entry.value
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      value: entry.value,
                      onChanged: (v) => setState(
                        () => _rfcChecks[entry.key] = v ?? false,
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: rfcProgress,
                    backgroundColor: Colors.grey.shade200,
                    color: const Color(0xFF00B894),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Production Recipe: Conventional Comments ──────────────
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '💬 Conventional Comments Cheat Sheet',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    'praise: Clean separation of repository and UI!\n'
                    'nitpick (non-blocking): Could rename x -> userId.\n'
                    'suggestion: Consider const constructor here.\n'
                    'question: How does this behave when offline?\n'
                    'issue (blocking): Missing dispose() leaks Stream.',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.greenAccent,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
