import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/tag_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/features/tags/domain/tag_model.dart';
import 'package:uuid/uuid.dart';

part 'tag_repository.g.dart';

/// Provides the [TagRepository] singleton via Riverpod.
@riverpod
TagRepository tagRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  final syncHook = ref.watch(syncHookProvider);
  return TagRepository(db.tagDao, hlcService, onMutation: syncHook);
}

/// Repository bridging [TagModel] domain objects and the Drift [TagDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class TagRepository {
  TagRepository(this._tagDao, this._hlcService, {this.onMutation});

  final TagDao _tagDao;
  final HlcService _hlcService;

  /// Called after every write operation to trigger sync export.
  final VoidCallback? onMutation;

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
  /// Generates a UUIDv7 ID and fills CRDT metadata via [HlcService].
  Future<String> create({required String name, String? color}) async {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _tagDao.insertTag(
      TagsCompanion.insert(
        id: id,
        name: name,
        color: color != null ? Value(color) : const Value.absent(),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
    return id;
  }

  /// Updates a tag from a [TagModel].
  Future<void> update(TagModel tag) async {
    final meta = CrdtMetadata.stamp(_hlcService);

    await _tagDao.updateTag(
      tag.id,
      TagsCompanion(
        name: Value(tag.name),
        color: Value(tag.color),
        sortOrder: Value(tag.sortOrder),
        modified: Value(meta.modified),
      ),
    );
    onMutation?.call();
  }

  /// Soft-deletes a tag (CRDT tombstone — never hard delete).
  Future<void> delete(String id) async {
    await _tagDao.softDeleteTag(id);
    onMutation?.call();
  }

  /// Adds a tag to a task (creates a TaskTags join row).
  Future<void> addToTask({
    required String taskId,
    required String tagId,
  }) async {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _tagDao.addTagToTask(
      id: id,
      taskId: taskId,
      tagId: tagId,
      hlc: meta.hlc,
      nodeId: meta.nodeId,
      modified: meta.modified,
    );
    onMutation?.call();
  }

  /// Removes a tag from a task (soft-deletes the join row).
  Future<void> removeFromTask({
    required String taskId,
    required String tagId,
  }) async {
    await _tagDao.removeTagFromTask(taskId, tagId);
    onMutation?.call();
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
