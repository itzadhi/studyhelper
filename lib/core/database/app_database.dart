import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Formats a [DateTime] as local `YYYY-MM-DD` day key.
String formatDayKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

@DataClassName('StudyGoal')
class StudyGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 160)();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get dayKey => text().withLength(min: 8, max: 16)();
  IntColumn get createdAtMs => integer()();
  IntColumn get completedAtMs => integer().nullable()();
}

@DataClassName('FocusReflection')
class FocusReflections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionKind => text().withLength(min: 1, max: 32)();
  IntColumn get durationMinutes => integer().withDefault(const Constant(0))();
  TextColumn get moodTag => text().withLength(min: 1, max: 32)();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get dayKey => text().withLength(min: 8, max: 16)();
  IntColumn get createdAtMs => integer()();
}

@DataClassName('DetoxHistoryEntry')
class DetoxHistoryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get dayKey => text().withLength(min: 8, max: 16).unique()();
  IntColumn get focusScore => integer()();
  IntColumn get screenTimeMinutes => integer()();
  IntColumn get distractingMinutes => integer()();
  IntColumn get nightStreak => integer()();
  IntColumn get recordedAtMs => integer()();
}

@DriftDatabase(tables: [StudyGoals, FocusReflections, DetoxHistoryEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'studyhelper_ui_v2'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  // --- Study Goals ---

  Future<StudyGoal?> getGoalForDay(String dayKey) {
    return (select(studyGoals)
          ..where((t) => t.dayKey.equals(dayKey))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAtMs)])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<StudyGoal?> watchGoalForDay(String dayKey) {
    return (select(studyGoals)
          ..where((t) => t.dayKey.equals(dayKey))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAtMs)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Future<int> setGoalForDay({
    required String title,
    required String dayKey,
    int? nowMs,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Goal title cannot be empty');
    }
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      await (delete(studyGoals)..where((t) => t.dayKey.equals(dayKey))).go();
      return into(studyGoals).insert(
        StudyGoalsCompanion.insert(
          title: trimmed,
          dayKey: dayKey,
          createdAtMs: ts,
        ),
      );
    });
  }

  Future<void> setGoalCompleted({
    required int id,
    required bool completed,
    int? nowMs,
  }) async {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await (update(studyGoals)..where((t) => t.id.equals(id))).write(
      StudyGoalsCompanion(
        isCompleted: Value(completed),
        completedAtMs: Value(completed ? ts : null),
      ),
    );
  }

  Future<void> clearGoalForDay(String dayKey) {
    return (delete(studyGoals)..where((t) => t.dayKey.equals(dayKey))).go();
  }

  Future<List<StudyGoal>> getRecentCompletedGoals({int limit = 14}) {
    return (select(studyGoals)
          ..where((t) => t.isCompleted.equals(true))
          ..orderBy([
            (t) => OrderingTerm.desc(t.completedAtMs),
            (t) => OrderingTerm.desc(t.createdAtMs),
          ])
          ..limit(limit))
        .get();
  }

  // --- Focus Reflections ---

  Future<int> addReflection({
    required String sessionKind,
    required int durationMinutes,
    required String moodTag,
    String note = '',
    required String dayKey,
    int? nowMs,
  }) {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return into(focusReflections).insert(
      FocusReflectionsCompanion.insert(
        sessionKind: sessionKind.trim().isEmpty ? 'focus' : sessionKind.trim(),
        durationMinutes: Value(durationMinutes < 0 ? 0 : durationMinutes),
        moodTag: moodTag.trim().isEmpty ? 'calm' : moodTag.trim(),
        note: Value(note.trim()),
        dayKey: dayKey,
        createdAtMs: ts,
      ),
    );
  }

  Future<List<FocusReflection>> getRecentReflections({int limit = 10}) {
    return (select(focusReflections)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAtMs)])
          ..limit(limit))
        .get();
  }

  Stream<List<FocusReflection>> watchRecentReflections({int limit = 10}) {
    return (select(focusReflections)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAtMs)])
          ..limit(limit))
        .watch();
  }

  Future<void> deleteReflection(int id) {
    return (delete(focusReflections)..where((t) => t.id.equals(id))).go();
  }

  // --- Detox History Entries ---

  Future<void> upsertDetoxHistory({
    required String dayKey,
    required int focusScore,
    required int screenTimeMinutes,
    required int distractingMinutes,
    required int nightStreak,
    int? nowMs,
  }) async {
    final ts = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await into(detoxHistoryEntries).insertOnConflictUpdate(
      DetoxHistoryEntriesCompanion.insert(
        dayKey: dayKey,
        focusScore: focusScore.clamp(0, 100),
        screenTimeMinutes: screenTimeMinutes < 0 ? 0 : screenTimeMinutes,
        distractingMinutes: distractingMinutes < 0 ? 0 : distractingMinutes,
        nightStreak: nightStreak < 0 ? 0 : nightStreak,
        recordedAtMs: ts,
      ),
    );
  }

  Future<List<DetoxHistoryEntry>> getRecentDetoxHistory({int limit = 14}) {
    return (select(detoxHistoryEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.dayKey)])
          ..limit(limit))
        .get();
  }

  Stream<List<DetoxHistoryEntry>> watchRecentDetoxHistory({int limit = 14}) {
    return (select(detoxHistoryEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.dayKey)])
          ..limit(limit))
        .watch();
  }
}
