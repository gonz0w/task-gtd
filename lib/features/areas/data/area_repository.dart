import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/area_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/features/areas/domain/area_model.dart';
import 'package:uuid/uuid.dart';

part 'area_repository.g.dart';

/// Provides the [AreaRepository] singleton via Riverpod.
@riverpod
AreaRepository areaRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  final syncHook = ref.watch(syncHookProvider);
  return AreaRepository(db.areaDao, hlcService, onMutation: syncHook);
}

/// Repository bridging [AreaModel] domain objects and the Drift [AreaDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class AreaRepository {
  AreaRepository(this._areaDao, this._hlcService, {this.onMutation});

  final AreaDao _areaDao;
  final HlcService _hlcService;

  /// Called after every write operation to trigger sync export.
  final VoidCallback? onMutation;

  static const _uuid = Uuid();

  /// Watches all non-deleted areas, mapped to [AreaModel].
  Stream<List<AreaModel>> watchAll() {
    return _areaDao.watchAllAreas().map(
      (rows) => rows.map(_toModel).toList(),
    );
  }

  /// Creates a new area with the given [name].
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata via [HlcService].
  Future<String> create({required String name}) async {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _areaDao.insertArea(
      AreasCompanion.insert(
        id: id,
        name: name,
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
    return id;
  }

  /// Updates an area from an [AreaModel].
  Future<void> update(AreaModel area) async {
    final meta = CrdtMetadata.stamp(_hlcService);

    await _areaDao.updateArea(
      area.id,
      AreasCompanion(
        name: Value(area.name),
        sortOrder: Value(area.sortOrder),
        modified: Value(meta.modified),
      ),
    );
    onMutation?.call();
  }

  /// Soft-deletes an area (CRDT tombstone — never hard delete).
  Future<void> delete(String id) async {
    await _areaDao.softDeleteArea(id);
    onMutation?.call();
  }

  /// Watches an area with its child projects (for dashboard view).
  Stream<AreaWithProjects> watchWithProjects(String areaId) {
    return _areaDao.watchAreaWithProjects(areaId);
  }

  /// Maps a Drift [Area] row to an [AreaModel].
  AreaModel _toModel(Area row) {
    return AreaModel(
      id: row.id,
      name: row.name,
      sortOrder: row.sortOrder,
      createdAt: row.createdAt,
    );
  }
}
