import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/context_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/crdt_metadata.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:uuid/uuid.dart';

part 'context_repository.g.dart';

/// Provides the [ContextRepository] singleton via Riverpod.
@riverpod
ContextRepository contextRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  final syncHook = ref.watch(syncHookProvider);
  return ContextRepository(db.contextDao, hlcService, onMutation: syncHook);
}

/// Repository bridging [ContextModel] domain objects and the Drift [ContextDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class ContextRepository {
  ContextRepository(this._contextDao, this._hlcService, {this.onMutation});

  final ContextDao _contextDao;
  final HlcService _hlcService;

  /// Called after every write operation to trigger sync export.
  final VoidCallback? onMutation;

  static const _uuid = Uuid();

  /// Watches all non-deleted contexts, mapped to [ContextModel].
  Stream<List<ContextModel>> watchAll() {
    return _contextDao.watchAllContexts().map(
      (rows) =>
          rows
              .map(
                (row) => ContextModel(
                  id: row.id,
                  name: row.name,
                  icon: row.icon,
                  sortOrder: row.sortOrder,
                  createdAt: row.createdAt,
                ),
              )
              .toList(),
    );
  }

  /// Creates a new context with the given [name] and optional [icon].
  ///
  /// Generates a UUIDv7 ID and fills CRDT metadata via [HlcService].
  Future<String> create({required String name, String? icon}) async {
    final id = _uuid.v7();
    final meta = CrdtMetadata.stamp(_hlcService);

    await _contextDao.insertContext(
      ContextsCompanion.insert(
        id: id,
        name: name,
        icon: icon != null ? Value(icon) : const Value.absent(),
        hlc: meta.hlc,
        nodeId: meta.nodeId,
        modified: meta.modified,
      ),
    );
    onMutation?.call();
    return id;
  }

  /// Updates a context from a [ContextModel].
  Future<void> update(ContextModel context) async {
    final meta = CrdtMetadata.stamp(_hlcService);

    await _contextDao.updateContext(
      context.id,
      ContextsCompanion(
        name: Value(context.name),
        icon: Value(context.icon),
        sortOrder: Value(context.sortOrder),
        modified: Value(meta.modified),
      ),
    );
    onMutation?.call();
  }

  /// Soft-deletes a context (CRDT tombstone — never hard delete).
  Future<void> delete(String id) async {
    await _contextDao.softDeleteContext(id);
    onMutation?.call();
  }
}
