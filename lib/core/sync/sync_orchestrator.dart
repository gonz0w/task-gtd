import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:task_gtd/core/sync/changeset_engine.dart';
import 'package:task_gtd/core/sync/changeset_serializer.dart';
import 'package:task_gtd/core/sync/file_transport.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/core/sync/sync_directory.dart';
import 'package:task_gtd/core/sync/sync_state.dart';

/// Sync status enum for UI display.
enum SyncStatus {
  /// No sync in progress.
  idle,

  /// Sync cycle is running (export or import).
  syncing,

  /// Last sync completed successfully.
  synced,

  /// Last sync encountered an error.
  error,
}

/// Events emitted by the file watcher.
enum SyncEvent {
  /// New changeset files detected from a remote device.
  remoteChangesAvailable,
}

/// Result of an import sync cycle.
class SyncResult {
  const SyncResult({
    required this.nodesProcessed,
    required this.changesetsProcessed,
    required this.rowsInserted,
    required this.rowsUpdated,
    required this.rowsSkipped,
  });

  final int nodesProcessed;
  final int changesetsProcessed;
  final int rowsInserted;
  final int rowsUpdated;
  final int rowsSkipped;

  /// True if any actual changes were applied.
  bool get hasChanges => rowsInserted > 0 || rowsUpdated > 0;

  @override
  String toString() =>
      'SyncResult(nodes: $nodesProcessed, changesets: $changesetsProcessed, '
      'inserted: $rowsInserted, updated: $rowsUpdated, skipped: $rowsSkipped)';
}

/// Coordinates the full sync lifecycle: export → watch → import.
///
/// Depends on:
/// - [ChangesetEngine] for export/merge of CRDT changesets
/// - [FileTransport] for reading/writing changeset files
/// - [SyncDirectory] for sync folder management
/// - [SyncState] for tracking per-node progress
/// - [HlcService] for HLC timestamps
///
/// Supports both file watching (for real-time detection) and periodic
/// polling (reliable fallback for iCloud Drive where watching is unreliable).
class SyncOrchestrator {
  SyncOrchestrator({
    required this.changesetEngine,
    required this.fileTransport,
    required this.syncDirectory,
    required this.syncState,
    required this.hlcService,
    required this.localNodeId,
  });

  final ChangesetEngine changesetEngine;
  final FileTransport fileTransport;
  final SyncDirectory syncDirectory;
  final SyncState syncState;
  final HlcService hlcService;
  final String localNodeId;

  /// Current sync status for UI binding.
  final ValueNotifier<SyncStatus> status = ValueNotifier(SyncStatus.idle);

  /// Concurrency guard — only one sync cycle at a time.
  Completer<void>? _syncLock;

  /// Periodic sync timer.
  Timer? _periodicTimer;

  /// File system watcher subscription.
  StreamSubscription<FileSystemEvent>? _watchSubscription;

  /// Stream controller for sync events.
  final _eventController = StreamController<SyncEvent>.broadcast();

  /// Debounce timer for file system events.
  Timer? _debounceTimer;

  // ─── Export flow ───

  /// Exports local changes as a changeset file.
  ///
  /// 1. Gets last export HLC from sync state.
  /// 2. Exports changeset from engine (rows modified since last export).
  /// 3. Serializes to JSON and writes via file transport.
  /// 4. Updates last export HLC.
  Future<void> exportChanges() async {
    await _withSyncLock(() async {
      status.value = SyncStatus.syncing;

      try {
        final lastExportHlc = await syncState.getLastExportHlc();
        final changeset = await changesetEngine.exportChangeset(
          sinceHlc: lastExportHlc,
        );

        if (changeset.isEmpty) {
          status.value = SyncStatus.synced;
          return;
        }

        final json = ChangesetSerializer.toJson(
          changeset,
          nodeId: localNodeId,
        );

        await fileTransport.writeChangeset(localNodeId, json);

        // Record the current HLC as last export point
        final currentHlc = hlcService.now();
        await syncState.setLastExportHlc(currentHlc);

        status.value = SyncStatus.synced;
      } catch (e) {
        status.value = SyncStatus.error;
        rethrow;
      }
    });
  }

  // ─── Import flow ───

  /// Imports and merges remote changesets from all remote devices.
  ///
  /// For each remote device:
  /// 1. Gets last processed sequence from sync state.
  /// 2. Reads new changeset files.
  /// 3. Deserializes and merges each via changeset engine.
  /// 4. Updates last processed sequence.
  Future<SyncResult> importChanges() async {
    return await _withSyncLock(() async {
      status.value = SyncStatus.syncing;

      try {
        var totalNodes = 0;
        var totalChangesets = 0;
        var totalInserted = 0;
        var totalUpdated = 0;
        var totalSkipped = 0;

        final remoteNodeIds =
            await syncDirectory.listRemoteNodeIds(localNodeId);

        for (final remoteNodeId in remoteNodeIds) {
          final lastSeq =
              await syncState.getLastProcessedSequence(remoteNodeId);

          final changesetFiles = await fileTransport.readNewChangesets(
            remoteNodeId,
            afterSequence: lastSeq,
          );

          if (changesetFiles.isEmpty) continue;

          totalNodes++;
          var maxSequence = lastSeq;

          for (final file in changesetFiles) {
            try {
              final changeset = ChangesetSerializer.fromJson(file.content);
              final mergeResult =
                  await changesetEngine.mergeChangeset(changeset);

              totalChangesets++;
              totalInserted += mergeResult.inserted;
              totalUpdated += mergeResult.updated;
              totalSkipped += mergeResult.skipped;

              if (file.sequence > maxSequence) {
                maxSequence = file.sequence;
              }
            } catch (e) {
              // Log and skip corrupt changesets — don't block sync
              // TODO: Add proper logging in Phase 5
              continue;
            }
          }

          // Update last processed sequence for this remote node
          if (maxSequence > lastSeq) {
            await syncState.setLastProcessedSequence(
              remoteNodeId,
              maxSequence,
            );
          }
        }

        final result = SyncResult(
          nodesProcessed: totalNodes,
          changesetsProcessed: totalChangesets,
          rowsInserted: totalInserted,
          rowsUpdated: totalUpdated,
          rowsSkipped: totalSkipped,
        );

        status.value = SyncStatus.synced;
        return result;
      } catch (e) {
        status.value = SyncStatus.error;
        rethrow;
      }
    });
  }

  // ─── Watch mode ───

  /// Watches the sync directory for new changeset files from remote devices.
  ///
  /// Uses `Directory.watch(recursive: true)` with debouncing (500ms) to
  /// batch rapid file system changes (Syncthing may write in bursts).
  ///
  /// NOTE: iCloud Drive file watching may not work reliably on macOS.
  /// Use [startPeriodicSync] as a reliable fallback.
  Stream<SyncEvent> watch() {
    _startWatching();
    return _eventController.stream;
  }

  void _startWatching() {
    _watchSubscription?.cancel();

    // Don't await — fire and forget
    syncDirectory.getSyncDir().then((syncDir) {
      if (!syncDir.existsSync()) return;

      _watchSubscription = syncDir
          .watch(recursive: true)
          .where(_isRemoteChangesetEvent)
          .listen((_) {
        // Debounce: wait 500ms after last event before emitting
        _debounceTimer?.cancel();
        _debounceTimer = Timer(const Duration(milliseconds: 500), () {
          _eventController.add(SyncEvent.remoteChangesAvailable);
        });
      });
    });
  }

  /// Filters file system events to only react to new changeset files
  /// in subdirectories that aren't the local node.
  bool _isRemoteChangesetEvent(FileSystemEvent event) {
    if (event.type != FileSystemEvent.create &&
        event.type != FileSystemEvent.modify) {
      return false;
    }

    final fileName = p.basename(event.path);
    if (!fileName.startsWith('changeset_') || !fileName.endsWith('.json')) {
      return false;
    }

    // Check if it's from a remote node (not our own directory)
    final parentDir = p.basename(p.dirname(event.path));
    return parentDir != localNodeId;
  }

  // ─── Periodic sync ───

  /// Starts periodic import sync at the given [interval].
  ///
  /// This is the reliable fallback for platforms where file watching
  /// is unreliable (e.g., iCloud Drive on macOS).
  void startPeriodicSync({
    Duration interval = const Duration(seconds: 30),
  }) {
    stopPeriodicSync();
    _periodicTimer = Timer.periodic(interval, (_) async {
      try {
        await importChanges();
      } catch (e) {
        // Don't let periodic sync errors crash the app
        // TODO: Add proper logging in Phase 5
      }
    });
  }

  /// Stops periodic sync.
  void stopPeriodicSync() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  // ─── Concurrency guard ───

  /// Runs [action] with a concurrency lock.
  ///
  /// If a sync is already in progress, waits for it to complete before
  /// running the new action. Only one sync cycle runs at a time.
  Future<T> _withSyncLock<T>(Future<T> Function() action) async {
    // Wait for any existing sync to complete
    while (_syncLock != null && !_syncLock!.isCompleted) {
      await _syncLock!.future;
    }

    _syncLock = Completer<void>();
    try {
      final result = await action();
      return result;
    } finally {
      _syncLock!.complete();
      _syncLock = null;
    }
  }

  // ─── Lifecycle ───

  /// Disposes all resources: timers, subscriptions, controllers.
  void dispose() {
    stopPeriodicSync();
    _watchSubscription?.cancel();
    _debounceTimer?.cancel();
    _eventController.close();
    status.dispose();
  }
}
