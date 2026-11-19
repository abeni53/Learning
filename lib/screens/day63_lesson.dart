import 'package:flutter/material.dart';

// =====================================================================
// DAY 63: GITHUB PORTFOLIO POLISH, ARCHITECTURE & RECRUITER SHOWCASE
// ---------------------------------------------------------------------
// Having solid code is meaningless if engineering hiring managers and
// technical recruiters skip your repository within 15 seconds.
//
// Elite software engineers treat their public repositories as production products:
// 1. High-Impact Badges:
//    - Real-time CI/CD status, lcov coverage percentage, license, and Flutter version.
// 2. Clear Architecture Diagram:
//    - Visual representation of Clean Architecture layers (UI -> Domain -> Data).
// 3. Technical Trade-Offs & ADRs (Architecture Decision Records):
//    - Explaining *why* specific libraries were chosen over alternatives
//      (e.g. Riverpod vs BLoC, Hive vs SQLite, Dio vs http).
// 4. Visual Evidence:
//    - Framed device GIF walkthroughs of error states, offline mode, and micro-interactions.
// =====================================================================

class ArchitectureTradeoff {
  final String category;
  final String chosenTech;
  final String alternative;
  final String rationale;

  const ArchitectureTradeoff({
    required this.category,
    required this.chosenTech,
    required this.alternative,
    required this.rationale,
  });
}

class Day63LessonView extends StatefulWidget {
  const Day63LessonView({super.key});

  @override
  State<Day63LessonView> createState() => _Day63LessonViewState();
}

class _Day63LessonViewState extends State<Day63LessonView> {
  // Repo auditor checklist
  final Map<String, bool> _repoChecklist = {
    'Real-time CI/CD & Test Coverage Badges': true,
    'Clean Architecture Layered Flowchart': true,
    'Framed High-Res Animated Device Demo GIF': true,
    'Technical Decision Records (ADRs) Documented': true,
    'Offline-First & Error Boundary Explanation': true,
    'Step-by-step Local Setup & Environment Guide': true,
    'Automated Pull Request Template (.github/PULL_REQUEST_TEMPLATE)': true,
  };

  // Trade-offs list
  final List<ArchitectureTradeoff> _tradeoffs = const [
    ArchitectureTradeoff(
      category: 'State Management',
      chosenTech: 'Riverpod 2.x',
      alternative: 'Provider / Vanilla StatefulWidget',
      rationale: 'Compile-time safety, seamless auto-dispose of inactive streams, zero BuildContext dependency in business logic.',
    ),
    ArchitectureTradeoff(
      category: 'Local Persistence',
      chosenTech: 'Hive KV Box',
      alternative: 'SharedPreferences',
      rationale: 'Sub-millisecond binary serialization, supports custom TypeAdapters, works synchronously from memory cache.',
    ),
    ArchitectureTradeoff(
      category: 'Network Client',
      chosenTech: 'Dio + Interceptors',
      alternative: 'package:http',
      rationale: 'Native interceptors for automatic JWT 401 token refresh queues, request cancellation tokens, and SSL pinning.',
    ),
  ];

  late String _selectedTradeoffCategory;

  @override
  void initState() {
    super.initState();
    _selectedTradeoffCategory = _tradeoffs.first.category;
  }

  int get _score {
    final count = _repoChecklist.values.where((v) => v).length;
    return ((count / _repoChecklist.length) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final activeTradeoff = _tradeoffs.firstWhere((t) => t.category == _selectedTradeoffCategory);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Day 63: Portfolio & Architecture'),
        backgroundColor: const Color(0xFF6C5CE7),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Card(
            color: const Color(0xFF1E272E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_motion, color: Color(0xFFA29BFE)),
                      SizedBox(width: 8),
                      Text(
                        'Recruiter-Ready GitHub Polish',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Senior engineers stand out not just by writing code, but by communicating '
                    'architectural decisions clearly. An elite GitHub repository features live badges, '
                    'diagrams illustrating layer boundaries, and documented trade-off rationales.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Repository Health & Recruiter Score Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Repository Review Score',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _score >= 80 ? Colors.green : Colors.orange,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$_score / 100 PTS',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _score / 100,
                    color: _score >= 80 ? Colors.green : Colors.orange,
                    backgroundColor: Colors.grey.shade200,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Production README Audit Checklist:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  ..._repoChecklist.entries.map((entry) {
                    return CheckboxListTile(
                      dense: true,
                      value: entry.value,
                      title: Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      onChanged: (val) {
                        setState(() {
                          _repoChecklist[entry.key] = val ?? false;
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Clean Architecture Layer Diagram Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Visual Architecture Layer Flow',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Dependency flow direction always points strictly inward:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),

                  _buildArchitectureLayer(
                    name: 'Presentation Layer (Widgets & Notifiers)',
                    desc: 'Flutter UI, Riverpod Notifiers, UI state rendering, localized formats.',
                    color: const Color(0xFF6C5CE7),
                    icon: Icons.smartphone,
                  ),
                  const Center(child: Icon(Icons.arrow_downward, size: 20, color: Colors.grey)),
                  _buildArchitectureLayer(
                    name: 'Domain Layer (Pure Dart Entities & Use Cases)',
                    desc: 'Business rules, abstract repository contracts, Value Objects. ZERO Flutter dependencies.',
                    color: const Color(0xFF00B894),
                    icon: Icons.lightbulb_outline,
                  ),
                  const Center(child: Icon(Icons.arrow_downward, size: 20, color: Colors.grey)),
                  _buildArchitectureLayer(
                    name: 'Data Layer (Repositories, DTOs & Sources)',
                    desc: 'Repository implementations, Dio REST clients, Hive boxes, JSON serialization.',
                    color: const Color(0xFF0984E3),
                    icon: Icons.storage_outlined,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Architectural Trade-Offs Matrix Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Architectural Decision Records (ADRs)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select a domain to inspect the engineering trade-offs and rationale:',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: _tradeoffs.map((t) {
                      final isSelected = t.category == _selectedTradeoffCategory;
                      return ChoiceChip(
                        label: Text(t.category),
                        selected: isSelected,
                        selectedColor: const Color(0xFF6C5CE7).withValues(alpha: 0.2),
                        onSelected: (val) {
                          if (val) {
                            setState(() => _selectedTradeoffCategory = t.category);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.verified, color: Colors.green, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Chosen: ${activeTradeoff.chosenTech}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.highlight_off, color: Colors.redAccent, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Alternative Evaluated: ${activeTradeoff.alternative}',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        const Text(
                          'Engineering Rationale (The "Why"):',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          activeTradeoff.rationale,
                          style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Markdown Snippet Recipe Card
          Card(
            color: const Color(0xFF2D3436),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.code, color: Color(0xFF00CEC9)),
                      SizedBox(width: 8),
                      Text(
                        'README Markdown Header Template',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '# 📱 FluxStore · Production Flutter E-Commerce\n\n'
                    '[![CI](https://github.com/user/app/actions/workflows/ci.yml/badge.svg)](...)\n'
                    '[![Coverage](https://img.shields.io/badge/coverage-85%25-brightgreen)](...)\n'
                    '[![Flutter](https://img.shields.io/badge/Flutter-3.29.2-blue)](...)\n\n'
                    '## 🏛️ Architecture Overview\n'
                    'Built with Clean Architecture & Riverpod 2.0.\n\n'
                    '```text\n'
                    'UI (Presentation) -> UseCases (Domain) -> Repositories (Data)\n'
                    '```',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Color(0xFF55EFC4),
                      height: 1.4,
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

  Widget _buildArchitectureLayer({
    required String name,
    required String desc,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.2),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
