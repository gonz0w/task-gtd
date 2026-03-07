import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/areas_table.dart';
import 'package:task_gtd/core/database/tables/projects_table.dart';

part 'area_dao.g.dart';

/// Data access object for area CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Areas, Projects])
class AreaDao extends DatabaseAccessor<TasksDatabase> with _$AreaDaoMixin {
  AreaDao(super.db);
}
