import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/database/daos/context_dao.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';
import 'package:uuid/uuid.dart';

part 'context_repository.g.dart';

/// Provides the [ContextRepository] singleton via Riverpod.
@riverpod
ContextRepository contextRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  return ContextRepository(db.contextDao);
}

/// Repository bridging [ContextModel] domain objects and the Drift [ContextDao].
///
/// All mutations use UUIDv7 for IDs and CRDT-safe operations.
class ContextRepository {
  ContextRepository(this._contextDao);

  final ContextDao _contextDao;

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
  /// Generates a UUIDv7 ID and fills CRDT metadata.
  Future<String> create({required String name, String? icon}) {
    final id = _uuid.v7();
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _contextDao
        .insertContext(
          ContextsCompanion.insert(
            id: id,
            name: name,
            icon: icon != null ? Value(icon) : const Value.absent(),
            hlc: hlcValue,
            nodeId: 'local',
            modified: hlcValue,
          ),
        )
        .then((_) => id);
  }

  /// Updates a context from a [ContextModel].
  Future<void> update(ContextModel context) {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return _contextDao.updateContext(
      context.id,
      ContextsCompanion(
        name: Value(context.name),
        icon: Value(context.icon),
        sortOrder: Value(context.sortOrder),
        modified: Value(hlcValue),
      ),
    );
  }

  /// Soft-deletes a context (CRDT tombstone — never hard delete).
  Future<void> delete(String id) => _contextDao.softDeleteContext(id);
}
