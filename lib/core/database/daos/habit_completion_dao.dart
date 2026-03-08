import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/habit_completions_table.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';

part 'habit_completion_dao.g.dart';

/// Data access object for habit completion CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [HabitCompletions])
class HabitCompletionDao extends DatabaseAccessor<TasksDatabase>
    with _$HabitCompletionDaoMixin {
  HabitCompletionDao(super.db);

  /// Watches completions for a specific habit, ordered by completedDate desc.
  Stream<List<HabitCompletion>> watchCompletionsForHabit(String habitId) {
    final query = select(habitCompletions)
      ..where((c) => c.habitId.equals(habitId))
      ..where((c) => c.isDeleted.equals(false))
      ..orderBy([(c) => OrderingTerm.desc(c.completedDate)]);
    return query.watch();
  }

  /// Watches all habits' completions for a specific date.
  Stream<List<HabitCompletion>> watchCompletionsForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final startOfNextDay = startOfDay.add(const Duration(days: 1));

    final query = select(habitCompletions)
      ..where((c) => c.isDeleted.equals(false))
      ..where(
          (c) => c.completedDate.isBiggerOrEqualValue(startOfDay))
      ..where(
          (c) => c.completedDate.isSmallerThanValue(startOfNextDay));
    return query.watch();
  }

  /// Inserts a new completion record.
  Future<void> insertCompletion(HabitCompletionsCompanion completion) {
    return into(habitCompletions).insert(completion);
  }

  /// Soft-deletes a completion (for undo).
  Future<void> deleteCompletion(String id, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);
    return (update(habitCompletions)..where((c) => c.id.equals(id))).write(
      HabitCompletionsCompanion(
        isDeleted: const Value(true),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Checks if a completion already exists for a habit on a given date.
  Future<HabitCompletion?> getCompletionForHabitOnDate(
    String habitId,
    DateTime date,
  ) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final startOfNextDay = startOfDay.add(const Duration(days: 1));

    final query = select(habitCompletions)
      ..where((c) => c.habitId.equals(habitId))
      ..where((c) => c.isDeleted.equals(false))
      ..where(
          (c) => c.completedDate.isBiggerOrEqualValue(startOfDay))
      ..where(
          (c) => c.completedDate.isSmallerThanValue(startOfNextDay))
      ..limit(1);
    return query.getSingleOrNull();
  }
}
