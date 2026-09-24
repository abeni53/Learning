import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:learning/features/progress/data/progress_repository.dart';
import 'package:learning/features/progress/domain/skill.dart';
import 'package:learning/features/progress/presentation/progress_provider.dart';
import 'package:learning/features/progress/presentation/skills_tracker_view.dart';

// Day 35 — progress persistence.
// Run:  flutter test test/day35_progress_test.dart

class FakeProgressRepository implements ProgressRepository {
  FakeProgressRepository([Set<String> initial = const {}])
    : saved = {...initial};

  final Set<String> saved;
  bool failWrites = false;

  @override
  Set<String> loadCompleted() => {...saved};

  @override
  Future<void> setCompleted(String skillId, {required bool completed}) async {
    if (failWrites) throw const FileSystemException('disk full');
    completed ? saved.add(skillId) : saved.remove(skillId);
  }
}

void main() {
  group('skill catalog', () {
    test('every id is unique', () {
      final ids = skillCatalog.map((s) => s.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('every lesson day has at least one tracked skill', () {
      final covered = skillCatalog.map((s) => s.day).whereType<int>().toSet();
      for (var day = 1; day <= latestLessonDay; day++) {
        expect(covered, contains(day), reason: 'Day $day has no skill');
      }
    });

    test('no skill points at a lesson that does not exist', () {
      for (final skill in skillCatalog.where((s) => s.day != null)) {
        expect(skill.day, inInclusiveRange(1, latestLessonDay));
      }
    });

    test('no id collides with the reserved seeding key', () {
      expect(
        skillCatalog.map((s) => s.id),
        isNot(contains(HiveProgressRepository.seededKey)),
      );
    });

    test('first-launch seed only references real skills', () {
      final ids = skillCatalog.map((s) => s.id).toSet();
      expect(ids.containsAll(initialCompletedSkillIds), isTrue);
    });

    test('lessons you have not reviewed yet are left unticked', () {
      final newer = skillCatalog.where((s) => (s.day ?? 0) > 28);
      for (final skill in newer) {
        expect(initialCompletedSkillIds, isNot(contains(skill.id)));
      }
    });

    test('every phase has at least one skill', () {
      for (final phase in RoadmapPhase.values) {
        expect(skillsIn(phase), isNotEmpty, reason: phase.title);
      }
    });
  });

  group('describeDays', () {
    test('collapses consecutive days into ranges', () {
      expect(
        describeDays([3, 4, 5, 6, 7, 8, 26, 29, 30]),
        'Days 3–8, 26, 29–30',
      );
    });

    test('handles a single day', () {
      expect(describeDays([35]), 'Day 35');
    });

    test('ignores order and duplicates', () {
      expect(describeDays([2, 1, 2, 1]), 'Days 1–2');
    });

    test('returns empty for no days', () {
      expect(describeDays(const []), '');
    });
  });

  group('HiveProgressRepository', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('day35_hive_');
      Hive.init(dir.path);
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('seeds defaults the first time the box is created', () async {
      final repo = await HiveProgressRepository.open(seed: {'a', 'b'});
      expect(repo.loadCompleted(), {'a', 'b'});
    });

    test('never exposes the bookkeeping key as a skill', () async {
      final repo = await HiveProgressRepository.open(seed: {'a'});
      expect(
        repo.loadCompleted(),
        isNot(contains(HiveProgressRepository.seededKey)),
      );
    });

    test('survives closing and reopening — the whole point', () async {
      final first = await HiveProgressRepository.open();
      await first.setCompleted('dart_basics', completed: true);

      await Hive.close();
      final reopened = await HiveProgressRepository.open();

      expect(reopened.loadCompleted(), {'dart_basics'});
    });

    test('does not re-apply seeds after the user unticks one', () async {
      final first = await HiveProgressRepository.open(seed: {'a', 'b'});
      await first.setCompleted('a', completed: false);

      await Hive.close();
      final reopened = await HiveProgressRepository.open(seed: {'a', 'b'});

      // Regression guard: seeding on every launch would bring "a" back.
      expect(reopened.loadCompleted(), {'b'});
    });

    test('unticking removes the key instead of storing false', () async {
      final repo = await HiveProgressRepository.open();
      await repo.setCompleted('x', completed: true);
      await repo.setCompleted('x', completed: false);

      final box = Hive.box<bool>(HiveProgressRepository.boxName);
      expect(box.containsKey('x'), isFalse);
    });
  });

  group('ProgressNotifier', () {
    ProviderContainer makeContainer(FakeProgressRepository repo) {
      final container = ProviderContainer(
        overrides: [progressRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('loads what the repository has saved', () {
      final container = makeContainer(FakeProgressRepository({'dart_oop'}));
      expect(container.read(progressProvider), {'dart_oop'});
    });

    test('toggle ticks a skill and persists it', () async {
      final repo = FakeProgressRepository();
      final container = makeContainer(repo);

      final ok = await container
          .read(progressProvider.notifier)
          .toggle('dart_oop');

      expect(ok, isTrue);
      expect(container.read(progressProvider), {'dart_oop'});
      expect(repo.saved, {'dart_oop'});
    });

    test('toggle unticks a skill and persists it', () async {
      final repo = FakeProgressRepository({'dart_oop'});
      final container = makeContainer(repo);

      await container.read(progressProvider.notifier).toggle('dart_oop');

      expect(container.read(progressProvider), isEmpty);
      expect(repo.saved, isEmpty);
    });

    test('rolls back and reports failure when the write fails', () async {
      final repo = FakeProgressRepository({'dart_oop'})..failWrites = true;
      final container = makeContainer(repo);

      final ok = await container
          .read(progressProvider.notifier)
          .toggle('dart_async');

      expect(ok, isFalse);
      // The screen must not claim something is saved when it is not.
      expect(container.read(progressProvider), {'dart_oop'});
    });

    test('assigns a new Set rather than mutating in place', () async {
      final container = makeContainer(FakeProgressRepository());
      final before = container.read(progressProvider);

      await container.read(progressProvider.notifier).toggle('dart_oop');

      expect(identical(before, container.read(progressProvider)), isFalse);
      expect(before, isEmpty);
    });

    test('phase progress counts only that phase', () {
      final container = makeContainer(
        FakeProgressRepository({'dart_basics', 'dart_oop', 'ui_layouts'}),
      );

      final dart = container.read(phaseProgressProvider(RoadmapPhase.dart));
      expect(dart.done, 2);
      expect(dart.total, skillsIn(RoadmapPhase.dart).length);
    });

    test('a completed phase reports isComplete', () {
      final all = skillsIn(RoadmapPhase.dart).map((s) => s.id).toSet();
      final container = makeContainer(FakeProgressRepository(all));

      expect(
        container.read(phaseProgressProvider(RoadmapPhase.dart)).isComplete,
        isTrue,
      );
    });

    test('overall progress ignores stale ids left by removed skills', () {
      final container = makeContainer(
        FakeProgressRepository({'dart_basics', 'a_skill_that_was_deleted'}),
      );

      final overall = container.read(overallProgressProvider);
      expect(overall.done, 1);
      expect(overall.total, skillCatalog.length);
    });
  });

  group('SkillsTrackerView', () {
    Future<void> pumpTracker(WidgetTester tester, FakeProgressRepository repo) {
      return tester.pumpWidget(
        ProviderScope(
          overrides: [progressRepositoryProvider.overrideWithValue(repo)],
          child: const MaterialApp(home: SkillsTrackerView()),
        ),
      );
    }

    testWidgets('tapping a skill saves it', (tester) async {
      final repo = FakeProgressRepository();
      await pumpTracker(tester, repo);

      await tester.tap(find.text(skillCatalog.first.title));
      await tester.pump();

      expect(repo.saved, {skillCatalog.first.id});
      expect(
        find.text('Progress: ${(100 / skillCatalog.length).round()}%'),
        findsOneWidget,
      );
    });

    testWidgets('shows a snackbar and keeps the box unticked if saving fails', (
      tester,
    ) async {
      final repo = FakeProgressRepository()..failWrites = true;
      await pumpTracker(tester, repo);

      await tester.tap(find.text(skillCatalog.first.title));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not save. Please try again.'), findsOneWidget);
      final tile = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, skillCatalog.first.title),
      );
      expect(tile.value, isFalse);
    });
  });
}
