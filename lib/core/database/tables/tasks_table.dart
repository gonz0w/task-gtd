import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';

/// Tasks table with CRDT metadata columns.
///
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// All primary keys are UUIDv7 text — never auto-increment.
class Tasks extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// Task title (1-500 characters).
  TextColumn get title => text().withLength(min: 1, max: 500)();

  /// Markdown notes content.
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Notes format indicator (markdown by default).
  TextColumn get notesFormat =>
      text().withDefault(const Constant('markdown'))();

  /// Optional due date.
  DateTimeColumn get dueDate => dateTime().nullable()();

  /// Optional defer/start date — task hidden until this date.
  DateTimeColumn get deferDate => dateTime().nullable()();

  /// Sort order within a list.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Whether the task is completed.
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();

  /// Timestamp when the task was completed.
  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Timestamp when the task was created.
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
