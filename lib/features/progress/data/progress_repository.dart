import 'package:hive/hive.dart';

/// What the app needs from storage. The notifier depends on this, never on
/// Hive directly, so tests can swap in an in-memory fake.
abstract class ProgressRepository {
  /// Synchronous because the box is opened before `runApp`.
  Set<String> loadCompleted();

  Future<void> setCompleted(String skillId, {required bool completed});
}

class HiveProgressRepository implements ProgressRepository {
  HiveProgressRepository(this._box);

  static const boxName = 'skill_progress';

  /// Bookkeeping entry, not a skill. Its presence means seeding already ran,
  /// so a skill the user deliberately unchecked is never re-checked.
  static const seededKey = '__seeded__';

  final Box<bool> _box;

  static Future<HiveProgressRepository> open({
    Set<String> seed = const {},
  }) async {
    final box = await Hive.openBox<bool>(boxName);
    if (!box.containsKey(seededKey)) {
      await box.putAll({for (final id in seed) id: true, seededKey: true});
    }
    return HiveProgressRepository(box);
  }

  @override
  Set<String> loadCompleted() => {
    for (final key in _box.keys.whereType<String>())
      if (key != seededKey && _box.get(key) == true) key,
  };

  @override
  Future<void> setCompleted(String skillId, {required bool completed}) {
    // Deleting rather than storing `false` keeps the box free of dead keys.
    return completed ? _box.put(skillId, true) : _box.delete(skillId);
  }
}
