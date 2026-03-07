import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Manages a persistent device node ID for CRDT conflict resolution.
///
/// Generates a UUIDv4 on first run and persists it to `node_id.txt`
/// in the application support `databases/` directory (same dir as tasks.db).
/// All subsequent reads return the same ID.
class NodeIdentity {
  static const _uuid = Uuid();
  static const _fileName = 'node_id.txt';

  /// Cached node ID after first resolution.
  static String? _cachedNodeId;

  /// Returns the persistent device node ID.
  ///
  /// Reads from `node_id.txt` if it exists; otherwise generates a new
  /// UUIDv4, writes it to disk, and returns it.
  ///
  /// Call this once during app startup (before ProviderScope) then
  /// use [cachedNodeId] for synchronous access.
  static Future<String> resolve() async {
    if (_cachedNodeId != null) return _cachedNodeId!;

    final dir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(dir.path, 'databases'));
    await dbDir.create(recursive: true);
    final file = File(p.join(dbDir.path, _fileName));

    if (await file.exists()) {
      final contents = await file.readAsString();
      final nodeId = contents.trim();
      if (nodeId.isNotEmpty) {
        _cachedNodeId = nodeId;
        return nodeId;
      }
    }

    final nodeId = _uuid.v4();
    await file.writeAsString(nodeId);
    _cachedNodeId = nodeId;
    return nodeId;
  }

  /// Returns the cached node ID (must call [resolve] first).
  ///
  /// Throws [StateError] if [resolve] has not been called.
  static String get cachedNodeId {
    if (_cachedNodeId == null) {
      throw StateError(
        'NodeIdentity.resolve() must be called before accessing cachedNodeId. '
        'Call it during app bootstrap.',
      );
    }
    return _cachedNodeId!;
  }

  /// Sets the node ID directly (for testing).
  static void setForTesting(String nodeId) {
    _cachedNodeId = nodeId;
  }

  /// Resets the cached node ID (for testing).
  static void resetForTesting() {
    _cachedNodeId = null;
  }
}
