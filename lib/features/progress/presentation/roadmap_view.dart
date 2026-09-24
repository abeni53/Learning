import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/skill.dart';
import 'phase_style.dart';
import 'progress_provider.dart';

class RoadmapView extends ConsumerWidget {
  const RoadmapView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(progressProvider);
    const phases = RoadmapPhase.values;

    return Scaffold(
      appBar: AppBar(title: const Text('Roadmap')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: phases.length,
        itemBuilder: (context, index) {
          final phase = phases[index];
          final progress = ref.watch(phaseProgressProvider(phase));

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: phase.color,
                child: Icon(
                  progress.isComplete ? Icons.check : phase.icon,
                  color: Colors.white,
                ),
              ),
              title: Text(
                'Phase ${index + 1}: ${phase.title}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${phase.dayRange}  ·  ${progress.done}/${progress.total}',
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: progress.fraction,
                    color: phase.color,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ],
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    children: [
                      for (final skill in skillsIn(phase))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Icon(
                                completed.contains(skill.id)
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: 16,
                                color: phase.color,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  skill.title,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              if (skill.day != null)
                                Text(
                                  'Day ${skill.day}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
