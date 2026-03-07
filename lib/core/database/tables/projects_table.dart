import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';
import 'package:task_gtd/core/database/tables/areas_table.dart';

/// Projects table with CRDT metadata columns.
///
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
/// All primary keys are UUIDv7 text — never auto-increment.
class Projects extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// Project name (1-200 characters).
  TextColumn get name => text().withLength(min: 1, max: 200)();

  /// Optional notes/description for the project.
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Optional FK to parent area.
  TextColumn get areaId => text().nullable().references(Areas, #id)();

  /// Optional pinned Next Action task ID.
  ///
  /// When set and the pinned task is still incomplete, it becomes the
  /// project's Next Action. When the pinned task is completed, this
  /// field is cleared and auto-detection resumes (first incomplete by sortOrder).
  TextColumn get pinnedNextActionId => text().nullable()();

  /// Sort order within a list.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Timestamp when the project was created.
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
