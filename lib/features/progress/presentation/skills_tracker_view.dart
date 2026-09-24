import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/skill.dart';
import 'phase_style.dart';
import 'progress_provider.dart';

class SkillsTrackerView extends ConsumerWidget {
  const SkillsTrackerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(progressProvider);
    final overall = ref.watch(overallProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Skill Tracker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progress: ${(overall.fraction * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('${overall.done} / ${overall.total}'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: overall.fraction,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Saved on this device — survives restarts.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          for (final phase in RoadmapPhase.values) ...[
            _PhaseHeader(phase: phase),
            for (final skill in skillsIn(phase))
              CheckboxListTile(
                value: completed.contains(skill.id),
                title: Text(skill.title),
                subtitle: skill.day == null ? null : Text('Day ${skill.day}'),
                activeColor: phase.color,
                onChanged: (_) async {
                  final saved = await ref
                      .read(progressProvider.notifier)
                      .toggle(skill.id);
                  if (!saved && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not save. Please try again.'),
                      ),
                    );
                  }
                },
              ),
          ],
        ],
      ),
    );
  }
}

class _PhaseHeader extends ConsumerWidget {
  const _PhaseHeader({required this.phase});

  final RoadmapPhase phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(phaseProgressProvider(phase));

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 4),
      child: Row(
        children: [
          Icon(phase.icon, size: 18, color: phase.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              phase.title,
              style: TextStyle(fontWeight: FontWeight.bold, color: phase.color),
            ),
          ),
          Text(
            '${progress.done} / ${progress.total}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
