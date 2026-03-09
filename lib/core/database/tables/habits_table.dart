import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

/// Habits table with CRDT metadata columns.
///
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// All primary keys are UUIDv7 text — never auto-increment.
class Habits extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// Habit title (1-200 characters).
  TextColumn get title => text().withLength(min: 1, max: 200)();

  /// User-chosen emoji for visual differentiation.
  TextColumn get emoji => text().withDefault(const Constant(''))();

  /// Frequency: 'daily', 'weekdays', 'weekly'.
  TextColumn get frequency => text().withDefault(const Constant('daily'))();

  /// Target completions per week for weekly habits.
  IntColumn get weeklyTarget => integer().withDefault(const Constant(1))();

  /// Grace days before streak breaks (0, 1, or 2).
  IntColumn get graceDays => integer().withDefault(const Constant(1))();

  /// Maximum intentional skip days per week (1 or 2).
  IntColumn get maxSkipsPerWeek => integer().withDefault(const Constant(1))();

  /// Time of day tag: 'anytime', 'morning', 'afternoon', 'evening'.
  TextColumn get timeOfDay =>
      text().withDefault(const Constant('anytime'))();

  /// Optional FK to tasks.id for task-habit bridge.
  TextColumn get linkedTaskId =>
      text().nullable().references(Tasks, #id)();

  /// Sort order within the habit list.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Whether the habit is archived (hidden from active list).
  BoolColumn get isArchived =>
      boolean().withDefault(const Constant(false))();

  /// Timestamp when the habit was created.
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
