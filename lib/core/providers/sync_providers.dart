import 'dart:async';
import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/providers/database_provider.dart';
import 'package:task_gtd/core/sync/changeset_engine.dart';
import 'package:task_gtd/core/sync/file_transport.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/core/sync/node_identity.dart';
import 'package:task_gtd/core/sync/sync_directory.dart';
import 'package:task_gtd/core/sync/sync_lifecycle.dart';
import 'package:task_gtd/core/sync/sync_orchestrator.dart';
import 'package:task_gtd/core/sync/sync_state.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

part 'sync_providers.g.dart';

/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).
/// keepAlive: true — used by changeset engine and sync orchestrator.
@Riverpod(keepAlive: true)
HlcService hlcService(Ref ref) {
  return HlcService(NodeIdentity.cachedNodeId);
}

/// Provides the [SyncDirectory] for platform-specific sync folder management.
/// keepAlive: true — used by file transport and sync orchestrator.
@Riverpod(keepAlive: true)
SyncDirectory syncDirectory(Ref ref) {
  return SyncDirectory();
}

/// Provides the [FileTransport] for reading/writing changeset files.
/// keepAlive: true — used by sync orchestrator.
@Riverpod(keepAlive: true)
FileTransport fileTransport(Ref ref) {
  final syncDir = ref.watch(syncDirectoryProvider);
  return FileTransport(syncDir);
}

/// Provides the [SyncState] for tracking per-remote-node sync progress.
/// keepAlive: true — used by sync orchestrator.
@Riverpod(keepAlive: true)
SyncState syncState(Ref ref) {
  return SyncState(NodeIdentity.cachedNodeId);
}

/// Provides the [ChangesetEngine] for CRDT changeset export/merge.
/// keepAlive: true — used by sync orchestrator.
@Riverpod(keepAlive: true)
ChangesetEngine changesetEngine(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlc = ref.watch(hlcServiceProvider);
  return ChangesetEngine(db, hlc);
}

/// Provides the [SyncOrchestrator] singleton for coordinating sync.
///
/// keepAlive: true — the orchestrator owns a ValueNotifier and timers
/// that must survive for the app lifetime alongside [SyncLifecycle].
@Riverpod(keepAlive: true)
SyncOrchestrator syncOrchestrator(Ref ref) {
  final orchestrator = SyncOrchestrator(
    changesetEngine: ref.watch(changesetEngineProvider),
    fileTransport: ref.watch(fileTransportProvider),
    syncDirectory: ref.watch(syncDirectoryProvider),
    syncState: ref.watch(syncStateProvider),
    hlcService: ref.watch(hlcServiceProvider),
    localNodeId: NodeIdentity.cachedNodeId,
  );

  ref.onDispose(orchestrator.dispose);

  return orchestrator;
}

/// Exposes [SyncStatus] as a stream provider for UI binding.
@riverpod
Stream<SyncStatus> syncStatus(Ref ref) {
  final orchestrator = ref.watch(syncOrchestratorProvider);
  final controller = StreamController<SyncStatus>();

  // Emit current value immediately
  controller.add(orchestrator.status.value);

  // Listen for changes
  void listener() {
    if (!controller.isClosed) {
      controller.add(orchestrator.status.value);
    }
  }

  orchestrator.status.addListener(listener);

  ref.onDispose(() {
    orchestrator.status.removeListener(listener);
    controller.close();
  });

  return controller.stream;
}

/// Whether sync is enabled.
///
/// Uses the settings store as single source of truth. If settings say
/// enabled, also verifies the sync directory still exists. Returns false
/// if sync is not configured or directory is inaccessible.
@riverpod
Future<bool> syncEnabled(Ref ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  final settingEnabled = await repo.getSyncEnabled();
  if (!settingEnabled) return false;
  // If setting says enabled, verify directory still exists
  final syncDir = ref.watch(syncDirectoryProvider);
  try {
    return await syncDir.exists();
  } catch (e) {
    return false;
  }
}

/// Provides the [SyncLifecycle] singleton.
///
/// Manages sync initialization, debounced exports on database writes,
/// and app lifecycle integration (import on resume, export on pause).
///
/// keepAlive: true — this is a long-lived singleton that must survive
/// across the app lifetime; auto-dispose would kill the Ref before
/// async initialization completes.
@Riverpod(keepAlive: true)
SyncLifecycle syncLifecycle(Ref ref) {
  final lifecycle = SyncLifecycle(ref);
  ref.onDispose(lifecycle.dispose);
  return lifecycle;
}

/// Returns a callback that repositories call after mutations.
///
/// This avoids tight coupling — repositories don't import sync code
/// directly, they call a hook function provided via Riverpod.
///
/// Usage in repository providers:
/// ```dart
/// final hook = ref.watch(syncHookProvider);
/// // After a successful write:
/// hook();
/// ```
@riverpod
VoidCallback syncHook(Ref ref) {
  final lifecycle = ref.watch(syncLifecycleProvider);
  return lifecycle.onDatabaseChanged;
}
