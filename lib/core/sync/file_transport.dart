import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:task_gtd/core/sync/sync_directory.dart';

/// Represents a changeset file read from disk.
class ChangesetFile {
  const ChangesetFile({
    required this.sequence,
    required this.content,
    required this.nodeId,
  });

  /// The sequence number extracted from the filename.
  final int sequence;

  /// The raw JSON content of the changeset file.
  final String content;

  /// The node ID (subdirectory name) this changeset belongs to.
  final String nodeId;

  @override
  String toString() =>
      'ChangesetFile(sequence: $sequence, nodeId: $nodeId, '
      'content: ${content.length} chars)';
}

/// Handles reading and writing changeset JSON files to the sync directory.
///
/// Follows the Tonsky file-per-device pattern: each device writes to its
/// own subdirectory as `changeset_<sequence>.json`. Other devices read
/// from remote subdirectories.
///
/// Uses atomic writes (temp file + rename) to prevent partial reads by
/// other devices watching the sync folder.
class FileTransport {
  FileTransport(this._syncDirectory);

  final SyncDirectory _syncDirectory;

  /// Filename pattern: `changeset_001.json`, `changeset_002.json`, etc.
  static final _changesetPattern = RegExp(r'^changeset_(\d+)\.json$');

  /// Writes a changeset JSON string to `syncDir/<nodeId>/changeset_<seq>.json`.
  ///
  /// Auto-increments the sequence number by scanning existing files.
  /// Uses atomic write: write to temp file first, then rename.
  Future<File> writeChangeset(String nodeId, String changesetJson) async {
    final deviceDir = await _syncDirectory.getDeviceDir(nodeId);
    final nextSeq = await _getNextSequence(deviceDir);
    final seqStr = nextSeq.toString().padLeft(6, '0');
    final fileName = 'changeset_$seqStr.json';
    final targetFile = File(p.join(deviceDir.path, fileName));

    // Atomic write: write to temp file, then rename
    final tempFile = File(p.join(deviceDir.path, '.tmp_$fileName'));
    try {
      await tempFile.writeAsString(changesetJson);
      await tempFile.rename(targetFile.path);
    } catch (e) {
      // Clean up temp file on failure
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      rethrow;
    }

    return targetFile;
  }

  /// Reads changeset files from a remote device's subdirectory.
  ///
  /// Returns files sorted by sequence number. If [afterSequence] is
  /// provided, only returns files with sequence > afterSequence.
  Future<List<ChangesetFile>> readNewChangesets(
    String remoteNodeId, {
    int? afterSequence,
  }) async {
    final deviceDir = await _syncDirectory.getDeviceDir(remoteNodeId);
    if (!await deviceDir.exists()) return [];

    final files = await deviceDir.list().toList();
    final changesets = <ChangesetFile>[];

    for (final entity in files) {
      if (entity is! File) continue;

      final fileName = p.basename(entity.path);
      final match = _changesetPattern.firstMatch(fileName);
      if (match == null) continue;

      final sequence = int.parse(match.group(1)!);

      // Filter by afterSequence if provided
      if (afterSequence != null && sequence <= afterSequence) continue;

      try {
        final content = await entity.readAsString();
        // Skip empty or clearly invalid files
        if (content.trim().isEmpty) continue;

        changesets.add(ChangesetFile(
          sequence: sequence,
          content: content,
          nodeId: remoteNodeId,
        ));
      } catch (e) {
        // Log and skip corrupt/unreadable files
        // TODO: Add proper logging in Phase 5
        continue;
      }
    }

    // Sort by sequence number (ascending)
    changesets.sort((a, b) => a.sequence.compareTo(b.sequence));

    return changesets;
  }

  /// Gets the highest existing sequence number in a device directory.
  ///
  /// Returns 0 if the directory is empty (next will be 1).
  Future<int> _getNextSequence(Directory deviceDir) async {
    if (!await deviceDir.exists()) return 1;

    var maxSeq = 0;
    final files = await deviceDir.list().toList();

    for (final entity in files) {
      if (entity is! File) continue;
      final fileName = p.basename(entity.path);
      final match = _changesetPattern.firstMatch(fileName);
      if (match != null) {
        final seq = int.parse(match.group(1)!);
        if (seq > maxSeq) maxSeq = seq;
      }
    }

    return maxSeq + 1;
  }

  // TODO(phase5): Compaction — after N changesets, merge old ones into a
  // single snapshot file to reduce disk usage and speed up initial sync.
}
