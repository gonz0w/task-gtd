import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Tracks per-remote-node sync progress.
///
/// Stores the last processed changeset sequence number for each remote
/// device, so we don't re-process changesets we've already merged.
///
/// This file is local-only (stored in app support dir, NOT in the sync
/// directory) since it's device-specific progress tracking.
///
/// Storage: `<appSupportDir>/databases/sync_state_<localNodeId>.json`
class SyncState {
  SyncState(this._localNodeId);

  final String _localNodeId;

  /// In-memory cache of the sync state.
  Map<String, dynamic>? _cache;

  /// Returns the last processed changeset sequence for a remote node.
  ///
  /// Returns 0 if we've never synced with this node.
  Future<int> getLastProcessedSequence(String remoteNodeId) async {
    final state = await _readState();
    final sequences = state['sequences'] as Map<String, dynamic>? ?? {};
    return (sequences[remoteNodeId] as int?) ?? 0;
  }

  /// Records that we've processed up to [sequence] for a remote node.
  Future<void> setLastProcessedSequence(
    String remoteNodeId,
    int sequence,
  ) async {
    final state = await _readState();
    final sequences = (state['sequences'] as Map<String, dynamic>?) ?? {};
    sequences[remoteNodeId] = sequence;
    state['sequences'] = sequences;
    await _writeState(state);
  }

  /// Returns the last export HLC for this device.
  ///
  /// This tracks which changes we've already exported, so we only
  /// export new changes on each sync cycle.
  Future<String?> getLastExportHlc() async {
    final state = await _readState();
    return state['lastExportHlc'] as String?;
  }

  /// Records the last export HLC after a successful export.
  Future<void> setLastExportHlc(String hlc) async {
    final state = await _readState();
    state['lastExportHlc'] = hlc;
    await _writeState(state);
  }

  /// Clears the cached state (for testing or reset).
  void resetCache() {
    _cache = null;
  }

  // ─── Private I/O ───

  Future<Map<String, dynamic>> _readState() async {
    if (_cache != null) return _cache!;

    final file = await _stateFile();
    if (!await file.exists()) {
      _cache = {};
      return _cache!;
    }

    try {
      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        _cache = {};
        return _cache!;
      }
      _cache = jsonDecode(content) as Map<String, dynamic>;
      return _cache!;
    } catch (e) {
      // Corrupt state file — start fresh
      _cache = {};
      return _cache!;
    }
  }

  Future<void> _writeState(Map<String, dynamic> state) async {
    _cache = state;
    final file = await _stateFile();
    await file.writeAsString(jsonEncode(state));
  }

  File? _cachedFile;

  Future<File> _stateFile() async {
    if (_cachedFile != null) return _cachedFile!;

    final dir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(dir.path, 'databases'));
    await dbDir.create(recursive: true);
    _cachedFile = File(p.join(dbDir.path, 'sync_state_$_localNodeId.json'));
    return _cachedFile!;
  }

  /// Sets the state file path directly (for testing).
  void setFileForTesting(File file) {
    _cachedFile = file;
  }
}
