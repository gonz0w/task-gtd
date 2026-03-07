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

  /// Watches all non-deleted tags, ordered by sortOrder.
  Stream<List<Tag>> watchAllTags() {
    return (select(tags)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  /// Inserts a new tag.
  Future<void> insertTag(TagsCompanion companion) {
    return into(tags).insert(companion);
  }

  /// Updates a tag by its [id].
  Future<void> updateTag(String id, TagsCompanion companion) {
    return (update(tags)..where((t) => t.id.equals(id))).write(companion);
  }

  /// Soft-deletes a tag by setting isDeleted = true (CRDT tombstone).
  Future<void> softDeleteTag(String id) {
    return (update(tags)..where((t) => t.id.equals(id))).write(
      const TagsCompanion(isDeleted: Value(true)),
    );
  }

  /// Adds a tag to a task (creates a TaskTags join row).
  Future<void> addTagToTask({
    required String id,
    required String taskId,
    required String tagId,
    required String hlc,
    required String nodeId,
    required String modified,
  }) {
    return into(taskTags).insert(
      TaskTagsCompanion.insert(
        id: id,
        taskId: taskId,
        tagId: tagId,
        hlc: hlc,
        nodeId: nodeId,
        modified: modified,
      ),
    );
  }

  /// Removes a tag from a task (soft-deletes the TaskTags join row).
  Future<void> removeTagFromTask(String taskId, String tagId) {
    return (update(taskTags)
          ..where(
            (tt) =>
                tt.taskId.equals(taskId) &
                tt.tagId.equals(tagId) &
                tt.isDeleted.equals(false),
          ))
        .write(const TaskTagsCompanion(isDeleted: Value(true)));
  }

  /// Watches all tags for a specific task.
  Stream<List<Tag>> watchTagsForTask(String taskId) {
    final query = select(tags).join([
      innerJoin(
        taskTags,
        taskTags.tagId.equalsExp(tags.id) &
            taskTags.isDeleted.equals(false),
      ),
    ])
      ..where(taskTags.taskId.equals(taskId))
      ..where(tags.isDeleted.equals(false))
      ..orderBy([OrderingTerm.asc(tags.sortOrder)]);

    return query.watch().map((rows) {
      return rows.map((row) => row.readTable(tags)).toList();
    });
  }
}
