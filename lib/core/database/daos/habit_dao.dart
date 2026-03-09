import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/habits_table.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';

part 'habit_dao.g.dart';

/// Data access object for habit CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Habits])
class HabitDao extends DatabaseAccessor<TasksDatabase> with _$HabitDaoMixin {
  HabitDao(super.db);

  /// Watches all non-deleted, non-archived habits, ordered by sortOrder.
  Stream<List<Habit>> watchAllHabits() {
    final query = select(habits)
      ..where((h) => h.isDeleted.equals(false))
      ..where((h) => h.isArchived.equals(false))
      ..orderBy([(h) => OrderingTerm.asc(h.sortOrder)]);
    return query.watch();
  }

  /// Watches a single habit by its [id].
  Stream<Habit?> watchHabitById(String id) {
    return (select(habits)
          ..where((h) => h.id.equals(id) & h.isDeleted.equals(false)))
        .watchSingleOrNull();
  }

  /// Inserts a new habit.
  Future<void> insertHabit(HabitsCompanion habit) {
    return into(habits).insert(habit);
  }

  /// Updates a habit by its [id].
  Future<void> updateHabit(String id, HabitsCompanion companion) {
    return (update(habits)..where((h) => h.id.equals(id))).write(companion);
  }

  /// Soft-deletes a habit by setting isDeleted = true (CRDT tombstone).
  Future<void> deleteHabit(String id, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);
    return (update(habits)..where((h) => h.id.equals(id))).write(
      HabitsCompanion(
        isDeleted: const Value(true),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Archives or restores a habit.
  Future<void> archiveHabit(
      String id, {required bool archived, required HlcService hlcService}) {
    final meta = CrdtMetadata.stamp(hlcService);
    return (update(habits)..where((h) => h.id.equals(id))).write(
      HabitsCompanion(
        isArchived: Value(archived),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Updates the sort order for a habit.
  Future<void> updateSortOrder(
      String id, int order, HlcService hlcService) {
    final meta = CrdtMetadata.stamp(hlcService);
    return (update(habits)..where((h) => h.id.equals(id))).write(
      HabitsCompanion(
        sortOrder: Value(order),
        modified: Value(meta.modified),
      ),
    );
  }

  /// Finds the non-archived, non-deleted habit linked to [taskId].
  ///
  /// Returns null if no habit is linked to the given task.
  Future<Habit?> findHabitByLinkedTaskId(String taskId) {
    return (select(habits)
          ..where((h) => h.linkedTaskId.equals(taskId))
          ..where((h) => h.isDeleted.equals(false))
          ..where((h) => h.isArchived.equals(false))
          ..limit(1))
        .getSingleOrNull();
  }
}
