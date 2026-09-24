import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/progress_repository.dart';
import '../domain/skill.dart';

/// Has no default: the real repository needs an opened Hive box, which only
/// exists after the async setup in `main()`. Tests override it with a fake.
final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => throw UnimplementedError(
    'Override progressRepositoryProvider in main() after opening Hive.',
  ),
);

/// The set of completed skill ids.
class ProgressNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(progressRepositoryProvider).loadCompleted();

  /// Updates the UI immediately, then writes. Returns false and restores the
  /// previous state if the write fails.
  Future<bool> toggle(String skillId) async {
    final previous = state;
    final completed = !previous.contains(skillId);

    state = completed
        ? {...previous, skillId}
        : ({...previous}..remove(skillId));

    try {
      await ref
          .read(progressRepositoryProvider)
          .setCompleted(skillId, completed: completed);
      return true;
    } catch (_) {
      state = previous;
      return false;
    }
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, Set<String>>(
  ProgressNotifier.new,
);

class PhaseProgress {
  const PhaseProgress({required this.done, required this.total});

  final int done;
  final int total;

  double get fraction => total == 0 ? 0 : done / total;
  bool get isComplete => total > 0 && done == total;
}

PhaseProgress _progressFor(Iterable<Skill> skills, Set<String> completed) {
  final list = skills.toList();
  return PhaseProgress(
    done: list.where((s) => completed.contains(s.id)).length,
    total: list.length,
  );
}

final phaseProgressProvider = Provider.family<PhaseProgress, RoadmapPhase>(
  (ref, phase) => _progressFor(skillsIn(phase), ref.watch(progressProvider)),
);

/// Counts only ids in the catalog, so a stale id left in storage from a
/// removed skill never inflates the total.
final overallProgressProvider = Provider<PhaseProgress>(
  (ref) => _progressFor(skillCatalog, ref.watch(progressProvider)),
);
