import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../features/progress/data/progress_repository.dart';
import '../features/progress/presentation/progress_provider.dart';
import '../features/progress/presentation/skills_tracker_view.dart';

// =====================================================================
// DAY 35: PERSISTING APP STATE (Hive + Riverpod)
// ---------------------------------------------------------------------
// Until today the Skill Tracker kept its checkboxes in a Map inside a
// State object. Close the app and the Map is garbage-collected — every
// tick you made was gone.
//
// Day 27 showed Hive in isolation. This lesson is the production shape,
// and it is exactly how the Tracker in this app now works:
//
//   SkillsTrackerView        watches   progressProvider
//   ProgressNotifier         calls     ProgressRepository   (interface)
//   HiveProgressRepository   reads     Box<bool>            (disk)
//
// Code: lib/features/progress/
// Tests: test/day35_progress_test.dart
// =====================================================================

const _thisLessonSkillId = 'store_persisted_state';

class Day35LessonView extends ConsumerWidget {
  const Day35LessonView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(progressProvider);
    final overall = ref.watch(overallProgressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.save_as_outlined, color: Color(0xFF54C5F8)),
            SizedBox(width: 12),
            Text('Day 35: Persisting State'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Chip(
            avatar: Icon(Icons.flag, size: 18),
            label: Text(
              'Day 35 of 90',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          _Section(
            title: '1. Try it — this lesson ticks itself',
            subtitle:
                'Flip the switch, fully close the app, reopen it. The tick '
                'is still there.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mark Day 35 as complete'),
                  subtitle: Text(
                    'Overall: ${overall.done} / ${overall.total} skills',
                  ),
                  value: completed.contains(_thisLessonSkillId),
                  onChanged: (_) => ref
                      .read(progressProvider.notifier)
                      .toggle(_thisLessonSkillId),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SkillsTrackerView(),
                    ),
                  ),
                  icon: const Icon(Icons.checklist),
                  label: const Text('Open the Skill Tracker'),
                ),
              ],
            ),
          ),

          const _Section(
            title: '2. What is actually on disk',
            subtitle:
                'A live view of the raw Hive box. It updates the moment you '
                'tick anything — here or in the Tracker.',
            child: _RawBoxView(),
          ),

          const _Section(
            title: '3. Open storage BEFORE runApp',
            subtitle:
                'Async setup happens once in main(); the result is injected '
                'with a provider override.',
            child: _Code('''
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final repository = await HiveProgressRepository.open(
    seed: initialCompletedSkillIds,
  );

  runApp(
    ProviderScope(
      overrides: [
        progressRepositoryProvider.overrideWithValue(repository),
      ],
      child: const FlutterLearningApp(),
    ),
  );
}'''),
          ),

          const _Section(
            title: '4. Why not an AsyncNotifier?',
            subtitle: 'Because the box is already open',
            child: Text(
              'Opening Hive is async, but reading an open box is synchronous. '
              'Doing the async part once in main() means the notifier\'s '
              'build() returns a plain Set<String> — no loading state, no '
              'spinner flash on every launch, and no AsyncValue to unwrap in '
              'every widget.\n\n'
              'Reach for AsyncNotifier (Day 31) when the data genuinely has '
              'to be fetched, like an API call. Not when it is sitting on '
              'the device waiting for you.',
              style: TextStyle(fontSize: 13),
            ),
          ),

          const _Section(
            title: '5. Optimistic update with rollback',
            subtitle:
                'Update the UI first so it feels instant; undo if the write fails',
            child: _Code('''
Future<bool> toggle(String skillId) async {
  final previous = state;
  final completed = !previous.contains(skillId);

  // 1. Instant UI feedback.
  state = completed
      ? {...previous, skillId}
      : ({...previous}..remove(skillId));

  try {
    // 2. Persist.
    await ref.read(progressRepositoryProvider)
        .setCompleted(skillId, completed: completed);
    return true;
  } catch (_) {
    // 3. Never let the screen lie about what is saved.
    state = previous;
    return false;
  }
}'''),
          ),

          const _Section(
            title: '6. Seed once, then respect the user',
            subtitle: 'First-launch defaults without overriding later choices',
            child: Text(
              'The tracker pre-ticks the lessons you had already finished. '
              'But if that ran on every launch, unticking a seeded skill would '
              'be undone the next time you opened the app.\n\n'
              'So the repository writes a bookkeeping key, __seeded__, the '
              'first time. Its presence means "defaults already applied — '
              'never touch them again". You can see it in section 2.',
              style: TextStyle(fontSize: 13),
            ),
          ),

          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '⚠️ Common mistakes',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Calling Hive.box() before openBox() finished — it '
                    'throws. Await the open in main().',
                  ),
                  Text(
                    '• Keying storage by display text ("Riverpod basics"). '
                    'Fix a typo and the saved tick vanishes. Use stable ids.',
                  ),
                  Text(
                    '• Letting widgets talk to Hive directly. You lose the '
                    'ability to test without a real disk.',
                  ),
                  Text(
                    '• Mutating state in place (state.add(id)). Riverpod '
                    'compares by identity and nothing rebuilds.',
                  ),
                  Text(
                    '• Updating the UI optimistically and never rolling back, '
                    'so the screen shows something that was not saved.',
                  ),
                  Text(
                    '• Storing custom objects without a TypeAdapter. Stick to '
                    'primitives, or register an adapter first.',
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

class _RawBoxView extends StatelessWidget {
  const _RawBoxView();

  @override
  Widget build(BuildContext context) {
    if (!Hive.isBoxOpen(HiveProgressRepository.boxName)) {
      return const Text('The progress box is not open.');
    }

    final box = Hive.box<bool>(HiveProgressRepository.boxName);

    return ValueListenableBuilder<Box<bool>>(
      valueListenable: box.listenable(),
      builder: (context, box, _) {
        final keys = box.keys.whereType<String>().toList()..sort();

        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 220),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(120),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            child: Text(
              [
                'Box "${HiveProgressRepository.boxName}" · ${keys.length} keys',
                '',
                for (final key in keys) '$key: ${box.get(key)}',
              ].join('\n'),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                height: 1.45,
                color: Color(0xFFB9E4FF),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.source);

  final String source;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(120),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          source,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.45,
            color: Color(0xFFB9E4FF),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}
