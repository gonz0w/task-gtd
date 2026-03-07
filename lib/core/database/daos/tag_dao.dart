import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/tags_table.dart';
import 'package:task_gtd/core/database/tables/task_tags_table.dart';

part 'tag_dao.g.dart';

/// Data access object for tag CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Tags, TaskTags])
class TagDao extends DatabaseAccessor<TasksDatabase> with _$TagDaoMixin {
  TagDao(super.db);
}
