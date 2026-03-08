import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';

/// Result of merging a changeset into the local database.
class MergeResult {
  const MergeResult({
    required this.inserted,
    required this.updated,
    required this.skipped,
    required this.tables,
  });

  /// Number of rows inserted (new from remote).
  final int inserted;

  /// Number of rows updated (remote HLC was newer).
  final int updated;

  /// Number of rows skipped (local HLC was newer or equal).
  final int skipped;

  /// Tables that were affected during the merge.
  final List<String> tables;

  @override
  String toString() =>
      'MergeResult(inserted: $inserted, updated: $updated, '
      'skipped: $skipped, tables: $tables)';
}

/// Engine for exporting and importing CRDT changesets.
///
/// Handles the core sync operations:
/// - **Export:** Query rows modified after a given HLC across all 7 tables.
/// - **Merge:** Import a remote changeset using HLC-based last-write-wins.
/// - **Last sync tracking:** Per-remote-node HLC tracking in sync_state.json.
///
/// Tables are processed in dependency order to satisfy FK constraints:
/// areas -> projects -> contexts -> tags -> tasks -> subtasks -> task_tags
class ChangesetEngine {
  ChangesetEngine(this._db, this._hlcService);

  final TasksDatabase _db;
  final HlcService _hlcService;

  /// Cache of known column names per table (dart camelCase keys).
  /// Populated lazily via PRAGMA table_info().
  final Map<String, Set<String>> _columnCache = {};

  /// Table names in dependency order (for FK-safe import).
  static const _tableOrder = [
    'areas',
    'projects',
    'contexts',
    'tags',
    'tasks',
    'subtasks',
    'task_tags',
    'habits',
    'habit_completions',
  ];

  /// Exports all rows modified after [sinceHlc] as a changeset.
  ///
  /// If [sinceHlc] is null, exports all rows (full export).
  /// Includes tombstoned (soft-deleted) rows so deletes propagate.
  Future<Map<String, List<Map<String, dynamic>>>> exportChangeset({
    String? sinceHlc,
  }) async {
    final changeset = <String, List<Map<String, dynamic>>>{};

    for (final tableName in _tableOrder) {
      final rows = await _queryTable(tableName, sinceHlc);
      if (rows.isNotEmpty) {
        changeset[tableName] = rows;
      }
    }

    return changeset;
  }

  /// Merges an incoming changeset into the local database.
  ///
  /// For each table (in dependency order), for each incoming row:
  /// 1. If no existing row with that ID -> insert (new from remote).
  /// 2. If existing row exists -> compare `modified` HLC values.
  ///    If incoming > existing -> update. Otherwise skip.
  /// 3. Advance local clock via `hlcService.receive()`.
  ///
  /// Runs in a single database transaction for atomicity.
  Future<MergeResult> mergeChangeset(
    Map<String, List<Map<String, dynamic>>> changeset,
  ) async {
    var inserted = 0;
    var updated = 0;
    var skipped = 0;
    final affectedTables = <String>{};

    await _db.transaction(() async {
      for (final tableName in _tableOrder) {
        final rows = changeset[tableName];
        if (rows == null || rows.isEmpty) continue;

        for (final incomingRow in rows) {
          final id = incomingRow['id'] as String;
          final incomingModified = incomingRow['modified'] as String;

          // Advance local clock
          _hlcService.receive(incomingModified);

          // Check if row exists locally
          final existing = await _findRowById(tableName, id);

          if (existing == null) {
            // New row from remote -> insert
            await _insertRow(tableName, incomingRow);
            inserted++;
            affectedTables.add(tableName);
          } else {
            final localModified = existing['modified'] as String;
            if (HlcService.compare(incomingModified, localModified) > 0) {
              // Remote is newer -> update
              await _updateRow(tableName, id, incomingRow);
              updated++;
              affectedTables.add(tableName);
            } else {
              // Local is newer or equal -> skip
              skipped++;
            }
          }
        }
      }
    });

    return MergeResult(
      inserted: inserted,
      updated: updated,
      skipped: skipped,
      tables: affectedTables.toList(),
    );
  }

  /// Returns the last sync HLC for a given remote node.
  Future<String?> getLastSyncHlc(String remoteNodeId) async {
    final state = await _readSyncState();
    return state[remoteNodeId] as String?;
  }

  /// Records the last sync HLC for a given remote node.
  Future<void> setLastSyncHlc(String remoteNodeId, String hlc) async {
    final state = await _readSyncState();
    state[remoteNodeId] = hlc;
    await _writeSyncState(state);
  }

  // ─── Private helpers ───

  /// Queries all rows from a table, optionally filtered by modified > sinceHlc.
  Future<List<Map<String, dynamic>>> _queryTable(
    String tableName,
    String? sinceHlc,
  ) async {
    String sql;
    List<Variable> variables;

    if (sinceHlc != null) {
      sql = 'SELECT * FROM $tableName WHERE modified > ?';
      variables = [Variable.withString(sinceHlc)];
    } else {
      sql = 'SELECT * FROM $tableName';
      variables = [];
    }

    final results = await _db.customSelect(sql, variables: variables).get();
    return results.map(_queryRowToMap).toList();
  }

  /// Finds a row by its primary key (id).
  Future<Map<String, dynamic>?> _findRowById(
    String tableName,
    String id,
  ) async {
    final results = await _db
        .customSelect(
          'SELECT * FROM $tableName WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .get();

    if (results.isEmpty) return null;
    return _queryRowToMap(results.first);
  }

  /// Inserts a row into the specified table.
  ///
  /// Filters incoming columns against the local schema to handle
  /// cross-version sync safely (newer schema columns are dropped).
  Future<void> _insertRow(
    String tableName,
    Map<String, dynamic> row,
  ) async {
    final filteredRow = await _filterKnownColumns(tableName, row);
    final columns = filteredRow.keys.toList();
    if (columns.isEmpty) return; // All columns unknown — nothing to insert
    final placeholders = columns.map((_) => '?').join(', ');
    final columnNames = columns.map(_dartToSqlColumn).join(', ');
    final values = columns
        .map((col) => _toVariable(filteredRow[col], col, tableName))
        .toList();

    await _db.customStatement(
      'INSERT INTO $tableName ($columnNames) VALUES ($placeholders)',
      values,
    );
  }

  /// Updates a row in the specified table by its primary key.
  ///
  /// Filters incoming columns against the local schema to handle
  /// cross-version sync safely (newer schema columns are dropped).
  Future<void> _updateRow(
    String tableName,
    String id,
    Map<String, dynamic> row,
  ) async {
    final filteredRow = await _filterKnownColumns(tableName, row);
    final columns = filteredRow.keys.where((k) => k != 'id').toList();
    if (columns.isEmpty) return; // No updatable columns after filtering
    final setClause =
        columns.map((col) => '${_dartToSqlColumn(col)} = ?').join(', ');
    final values = columns
        .map((col) => _toVariable(filteredRow[col], col, tableName))
        .toList()
      ..add(id); // for WHERE clause

    await _db.customStatement(
      'UPDATE $tableName SET $setClause WHERE id = ?',
      values,
    );
  }

  /// Converts a Drift QueryRow to a plain Map with dart-style keys.
  Map<String, dynamic> _queryRowToMap(QueryRow row) {
    return row.data.map((key, value) {
      // Convert snake_case SQL column names to camelCase Dart keys
      return MapEntry(_sqlToDartColumn(key), value);
    });
  }

  /// Converts a dart camelCase column name to SQL snake_case.
  static String _dartToSqlColumn(String dartName) {
    return dartName.replaceAllMapped(
      RegExp('[A-Z]'),
      (m) => '_${m.group(0)!.toLowerCase()}',
    );
  }

  /// Converts a SQL snake_case column name to dart camelCase.
  static String _sqlToDartColumn(String sqlName) {
    return sqlName.replaceAllMapped(
      RegExp('_([a-z])'),
      (m) => m.group(1)!.toUpperCase(),
    );
  }

  /// Converts a Dart value to a SQL-compatible value for customStatement.
  static Object? _toVariable(dynamic value, String column, String tableName) {
    if (value == null) return null;
    if (value is bool) return value ? 1 : 0;
    return value;
  }

  /// Returns the set of known dart-style column names for a table.
  ///
  /// Uses PRAGMA table_info() to query the actual database schema,
  /// then converts SQL snake_case names to dart camelCase.
  /// Results are cached per table for the lifetime of this engine.
  Future<Set<String>> _getTableColumns(String tableName) async {
    if (_columnCache.containsKey(tableName)) {
      return _columnCache[tableName]!;
    }

    // Validate table name against known whitelist to prevent SQL injection.
    if (!_tableOrder.contains(tableName)) {
      throw ArgumentError('Unknown table name: $tableName');
    }

    final results = await _db
        .customSelect('PRAGMA table_info($tableName)')
        .get();

    final columns = results
        .map((row) => _sqlToDartColumn(row.data['name'] as String))
        .toSet();

    _columnCache[tableName] = columns;
    return columns;
  }

  /// Filters a row's keys to only include columns that exist in the
  /// local database schema. Unknown columns (from newer schema versions)
  /// are silently dropped.
  Future<Map<String, dynamic>> _filterKnownColumns(
    String tableName,
    Map<String, dynamic> row,
  ) async {
    final knownColumns = await _getTableColumns(tableName);
    return Map.fromEntries(
      row.entries.where((e) => knownColumns.contains(e.key)),
    );
  }

  /// Clears the column cache. Exposed for testing cross-version scenarios
  /// where the schema changes between operations.
  @visibleForTesting
  void clearColumnCache() => _columnCache.clear();

  /// Reads sync state from disk.
  Future<Map<String, dynamic>> _readSyncState() async {
    final file = await _syncStateFile();
    if (!await file.exists()) return {};
    final content = await file.readAsString();
    if (content.isEmpty) return {};
    return jsonDecode(content) as Map<String, dynamic>;
  }

  /// Writes sync state to disk.
  Future<void> _writeSyncState(Map<String, dynamic> state) async {
    final file = await _syncStateFile();
    await file.writeAsString(jsonEncode(state));
  }

  /// Returns the path to the sync state file.
  Future<File> _syncStateFile() async {
    final dir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(dir.path, 'databases'));
    await dbDir.create(recursive: true);
    return File(p.join(dbDir.path, 'sync_state.json'));
  }
}
