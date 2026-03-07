import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';
import 'package:task_gtd/core/database/tables/tags_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

/// Join table for task-tag many-to-many relationship.
///
/// Uses single UUIDv7 PK (not composite) because CRDT needs
/// a single primary key for conflict resolution.
/// CrdtColumns mixin adds: isDeleted, hlc, nodeId, modified.
class TaskTags extends Table with CrdtColumns {
  /// UUIDv7 primary key.
  TextColumn get id => text()();

  /// FK to the task.
  TextColumn get taskId => text().references(Tasks, #id)();

  /// FK to the tag.
  TextColumn get tagId => text().references(Tags, #id)();

  @override
  Set<Column> get primaryKey => {id};
}
