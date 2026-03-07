import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/projects_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

part 'project_dao.g.dart';

/// Data access object for project CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Projects, Tasks])
class ProjectDao extends DatabaseAccessor<TasksDatabase>
    with _$ProjectDaoMixin {
  ProjectDao(super.db);
}
