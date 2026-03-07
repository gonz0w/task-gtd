import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/area_dao.dart';
import 'package:task_gtd/features/areas/data/area_repository.dart';
import 'package:task_gtd/features/areas/domain/area_model.dart';

part 'area_providers.g.dart';

/// Provides a reactive stream of all areas.
///
/// Watches the area repository stream and automatically updates
/// the UI when areas change in the database.
@riverpod
Stream<List<AreaModel>> areaList(Ref ref) {
  final repo = ref.watch(areaRepositoryProvider);
  return repo.watchAll();
}

/// Notifier for area mutations (create, update, delete).
///
/// Named [AreaMutations] to avoid Riverpod codegen name collision
/// with the [areaList] stream provider.
@riverpod
class AreaMutations extends _$AreaMutations {
  @override
  FutureOr<void> build() {
    // No state to maintain — mutations are fire-and-forget.
    // The areaList stream provider handles reactive updates.
  }

  /// Creates a new area with the given [name].
  Future<void> addArea(String name) async {
    final repo = ref.read(areaRepositoryProvider);
    await repo.create(name: name);
  }

  /// Updates an area from an [AreaModel].
  Future<void> updateArea(AreaModel area) async {
    final repo = ref.read(areaRepositoryProvider);
    await repo.update(area);
  }

  /// Soft-deletes an area.
  Future<void> deleteArea(String id) async {
    final repo = ref.read(areaRepositoryProvider);
    await repo.delete(id);
  }
}

/// Provides a reactive stream of an area with its child projects.
@riverpod
Stream<AreaWithProjects> areaWithProjects(Ref ref, String areaId) {
  final repo = ref.watch(areaRepositoryProvider);
  return repo.watchWithProjects(areaId);
}
