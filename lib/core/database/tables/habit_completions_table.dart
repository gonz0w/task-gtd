import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';
import 'package:task_gtd/core/database/tables/habits_table.dart';

/// Habit completions table with CRDT metadata columns.
///
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// Records individual date-level completions or skips for a habit.
class HabitCompletions extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// FK to habits.id.
  TextColumn get habitId => text().references(Habits, #id)();

  /// The date this completion is for (normalized, date-only).
  DateTimeColumn get completedDate => dateTime()();

  /// Completion type: 'completed' or 'skipped'.
  TextColumn get type => text().withDefault(const Constant('completed'))();

  /// Optional note for this completion.
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}
