import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/tags/data/tag_repository.dart';
import 'package:task_gtd/features/tags/domain/tag_model.dart';

part 'tag_providers.g.dart';

/// Provides a reactive stream of all tags.
///
/// Watches the tag repository stream and automatically updates
/// the UI when tags change in the database.
@riverpod
Stream<List<TagModel>> tagList(Ref ref) {
  final repo = ref.watch(tagRepositoryProvider);
  return repo.watchAll();
}

/// Notifier for tag mutations (create, update, delete, task association).
///
/// Named [TagMutations] to avoid Riverpod codegen name collision
/// with the [tagList] stream provider.
@riverpod
class TagMutations extends _$TagMutations {
  @override
  FutureOr<void> build() {
    // No state to maintain — mutations are fire-and-forget.
    // The tagList stream provider handles reactive updates.
  }

  /// Creates a new tag with the given [name] and optional [color].
  Future<void> addTag(String name, {String? color}) async {
    final repo = ref.read(tagRepositoryProvider);
    await repo.create(name: name, color: color);
  }

  /// Updates a tag from a [TagModel].
  Future<void> updateTag(TagModel tag) async {
    final repo = ref.read(tagRepositoryProvider);
    await repo.update(tag);
  }

  /// Soft-deletes a tag.
  Future<void> deleteTag(String id) async {
    final repo = ref.read(tagRepositoryProvider);
    await repo.delete(id);
  }

  /// Adds a tag to a task.
  Future<void> addToTask({
    required String taskId,
    required String tagId,
  }) async {
    final repo = ref.read(tagRepositoryProvider);
    await repo.addToTask(taskId: taskId, tagId: tagId);
  }

  /// Removes a tag from a task.
  Future<void> removeFromTask({
    required String taskId,
    required String tagId,
  }) async {
    final repo = ref.read(tagRepositoryProvider);
    await repo.removeFromTask(taskId: taskId, tagId: tagId);
  }
}
