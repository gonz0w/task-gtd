import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

/// Subtasks table with CRDT metadata columns.
///
/// Each subtask belongs to a parent task via [taskId] foreign key.
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// All primary keys are UUIDv7 text — never auto-increment.
class Subtasks extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// Foreign key to parent task.
  TextColumn get taskId => text().references(Tasks, #id)();

  /// Subtask title (1-500 characters).
  TextColumn get title => text().withLength(min: 1, max: 500)();

  /// Optional due date for the subtask.
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// Whether the subtask is completed.
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();

  /// Sort order within the parent task's subtask list.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Timestamp when the subtask was created.
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
