import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/tag_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/features/tags/domain/tag_model.dart';
import 'package:uuid/uuid.dart';

part 'tag_repository.g.dart';

/// Provides the [TagRepository] singleton via Riverpod.
@riverpod
TagRepository tagRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  return TagRepository(db.tagDao);
}

/// Repository bridging [TagModel] domain objects and the Drift [TagDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class TagRepository {
  TagRepository(this._tagDao);

  final TagDao _tagDao;

  static const _uuid = Uuid();

  /// Watches all non-deleted tags, mapped to [TagModel].
  Stream<List<TagModel>> watchAll() {
    return _tagDao.watchAllTags().map(
      (rows) =>
          rows
              .map(
                (row) => TagModel(
                  id: row.id,
                  name: row.name,
                  color: row.color,
                  sortOrder: row.sortOrder,
                  createdAt: row.createdAt,
                ),
              )
              .toList(),
    );
  }

  /// Creates a new tag with the given [name] and optional [color].
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata.
  Future<String> create({required String name, String? color}) {
    final id = _uuid.v7();
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _tagDao
        .insertTag(
          TagsCompanion.insert(
            id: id,
            name: name,
            color: color != null ? Value(color) : const Value.absent(),
            hlc: hlcValue,
            nodeId: 'local',
            modified: hlcValue,
          ),
        )
        .then((_) => id);
  }

  /// Updates a tag from a [TagModel].
  Future<void> update(TagModel tag) {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _tagDao.updateTag(
      tag.id,
      TagsCompanion(
        name: Value(tag.name),
        color: Value(tag.color),
        sortOrder: Value(tag.sortOrder),
        modified: Value(hlcValue),
      ),
    );
  }

  /// Soft-deletes a tag (CRDT tombstone — never hard delete).
  Future<void> delete(String id) => _tagDao.softDeleteTag(id);

  /// Adds a tag to a task (creates a TaskTags join row).
  Future<void> addToTask({
    required String taskId,
    required String tagId,
  }) {
    final id = _uuid.v7();
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _tagDao.addTagToTask(
      id: id,
      taskId: taskId,
      tagId: tagId,
      hlc: hlcValue,
      nodeId: 'local',
      modified: hlcValue,
    );
  }

  /// Removes a tag from a task (soft-deletes the join row).
  Future<void> removeFromTask({
    required String taskId,
    required String tagId,
  }) {
    return _tagDao.removeTagFromTask(taskId, tagId);
  }

  /// Watches all tags for a specific task.
  Stream<List<TagModel>> watchForTask(String taskId) {
    return _tagDao.watchTagsForTask(taskId).map(
      (rows) =>
          rows
              .map(
                (row) => TagModel(
                  id: row.id,
                  name: row.name,
                  color: row.color,
                  sortOrder: row.sortOrder,
                  createdAt: row.createdAt,
                ),
              )
              .toList(),
    );
  }
}
