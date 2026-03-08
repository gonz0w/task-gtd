import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';
import 'package:task_gtd/core/database/tables/contexts_table.dart';
import 'package:task_gtd/core/database/tables/projects_table.dart';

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

  /// Optional FK to parent project.
  TextColumn get projectId =>
      text().nullable().references(Projects, #id)();

  /// Optional FK to GTD context.
  TextColumn get contextId =>
      text().nullable().references(Contexts, #id)();

  /// GTD status: inbox, next_action, someday, waiting_for, reference, trash.
  TextColumn get status =>
      text().withDefault(const Constant('inbox'))();

  /// Person the task is delegated to (for waiting_for status).
  TextColumn get waitingForPerson => text().nullable()();

  /// Date the task was delegated (for waiting_for status).
  DateTimeColumn get waitingForDate => dateTime().nullable()();

  /// RRULE string (RFC 5545) for recurring tasks.
  TextColumn get recurrenceRule => text().nullable()();

  /// Recurrence type: 'fixed' or 'after_completion'.
  TextColumn get recurrenceType => text().nullable()();

  /// Eisenhower quadrant: q1 (Do First), q2 (Schedule), q3 (Delegate),
  /// q4 (Drop). Nullable so existing tasks get null (treated as Q2 via
  /// Eisenhower.fromString default). Default 'q2' for new tasks.
  TextColumn get eisenhowerQuadrant =>
      text().withDefault(const Constant('q2')).nullable()();

  /// Energy level required: 'high', 'medium', 'low'.
  /// Nullable — tasks without energy assignment pass through all
  /// energy filters in Phase 11.
  TextColumn get energyLevel => text().nullable()();

  /// Estimated time in minutes: 5, 15, 30, 60, 120.
  /// Nullable — tasks without estimates pass through all time filters.
  IntColumn get estimatedMinutes => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
