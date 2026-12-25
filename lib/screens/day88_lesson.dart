import 'package:flutter/material.dart';

class Day88LessonView extends StatefulWidget {
  const Day88LessonView({super.key});
  @override
  State<Day88LessonView> createState() => _Day88LessonViewState();
}

class _Day88LessonViewState extends State<Day88LessonView> {
  int _selectedStep = 0;
  int _selectedPerf = 0;

  static const _steps = [
    'v1 → v2 (Add Column)',
    'v2 → v3 (New Table)',
    'v3 → v4 (Add Index)',
    'Migration Test',
  ];
  static const _stepDescs = [
    'Operation: `if (from < 2) await m.addColumn(tasks, tasks.priority);`\nSQL: `ALTER TABLE tasks ADD COLUMN priority INTEGER NOT NULL DEFAULT 0;`\nRule: Always provide a `withDefault` or nullable type for existing rows.',
    'Operation: `if (from < 3) await m.createTable(syncQueue);`\nSQL: `CREATE TABLE IF NOT EXISTS sync_queue (...);`\nRule: Keep `if (from < N)` checks sequential so users jumping v1 → v4 run every step.',
    'Operation: `if (from < 4) await m.createIndex(Index(\'idx_tasks_due\', ...));`\nSQL: `CREATE INDEX idx_tasks_due ON tasks(due_at);`\nRule: Speeds up `WHERE` and `ORDER BY` queries from O(N) to O(log N).',
    'Verify with `drift_dev schema verify`!\nGenerate schema snapshots (`v1.json`, `v2.json`) and run `verifier.testWithDataIntegrity()` in CI so no user ever hits a crash on upgrade.',
  ];

  static const _perfModes = [
    'Full Table Scan',
    'Indexed Lookup',
    'Batch Insert',
    'Stream watch()',
  ];
  static const _perfDescs = [
    '❌ Query: `SELECT * FROM logs WHERE level = \'ERROR\'` without an index.\nImpact: Scans 50,000 rows on every call (~45ms).',
    '✅ Query: Same query with `CREATE INDEX idx_logs_level ON logs(level)`.\nImpact: B-tree lookup finishes in < 1ms.',
    '✅ Pattern: Wrap 1,000 inserts inside `batch((b) => b.insertAll(table, rows))`.\nImpact: Single SQLite transaction (~15ms instead of 1,000 fsyncs taking 4s!).',
    '✅ Pattern: `(select(tasks)..where((t) => t.done.equals(false))).watch()`.\nImpact: Drift only re-emits when the `tasks` table actually mutates.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Day 88 · Drift SQL & Migrations')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF1A1A2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '🗄️ Drift SQL & Schema Migrations',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Type-safe SQLite with compile-time checked queries & reactive watch()\n'
                    '• Bump `schemaVersion` on every table/column change\n'
                    '• Write sequential `if (from < N)` steps in `onUpgrade`\n'
                    '• Enable `PRAGMA foreign_keys = ON` in `beforeOpen`\n'
                    '• Add `CREATE INDEX` & `batch()` transactions for 100x faster I/O',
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
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🔄 Schema Migration Simulator',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_steps.length, (i) {
                      final selected = i == _selectedStep;
                      return ChoiceChip(
                        label: Text(_steps[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF0175C2),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedStep = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _stepDescs[_selectedStep],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '⚡ SQLite Performance Advisor',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_perfModes.length, (i) {
                      final selected = i == _selectedPerf;
                      return ChoiceChip(
                        label: Text(_perfModes[i]),
                        selected: selected,
                        selectedColor: const Color(0xFF00B894),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : null,
                        ),
                        onSelected: (_) => setState(() => _selectedPerf = i),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _perfDescs[_selectedPerf],
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xFF1E1E2E),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    '📋 Drift MigrationStrategy Template',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 10),
                  SelectableText(
                    '@override\n'
                    'MigrationStrategy get migration => MigrationStrategy(\n'
                    '  onCreate: (m) => m.createAll(),\n'
                    '  onUpgrade: (m, from, to) async {\n'
                    '    if (from < 2) await m.addColumn(tasks, tasks.priority);\n'
                    '    if (from < 3) await m.createTable(syncQueue);\n'
                    '  },\n'
                    '  beforeOpen: (details) async {\n'
                    '    await customStatement(\'PRAGMA foreign_keys = ON\');\n'
                    '  },\n'
                    ');',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.greenAccent,
                      height: 1.5,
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
