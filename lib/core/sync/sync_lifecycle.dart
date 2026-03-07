import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/providers/sync_providers.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/core/sync/node_identity.dart';
import 'package:task_gtd/core/sync/sync_orchestrator.dart';

/// Wires the sync engine into the app lifecycle.
///
/// Handles:
/// - **Startup:** Initialize HLC, check sync directory, start periodic sync.
/// - **Database writes:** Debounced export on every repository mutation.
/// - **App lifecycle:** Import on resume, export+stop on pause.
///
/// This is a singleton managed via Riverpod ([syncLifecycleProvider]).
class SyncLifecycle with WidgetsBindingObserver {
  SyncLifecycle(this._ref);

  final Ref _ref;

  /// Debounce timer for batching rapid database writes.
  Timer? _debounceTimer;

  /// Whether sync has been initialized and is active.
  bool _isActive = false;

  /// Stream subscription for file watcher events.
  StreamSubscription<SyncEvent>? _watchSubscription;

  /// Initializes the sync lifecycle.
  ///
  /// 1. Verifies NodeIdentity is resolved and HlcService is ready.
  /// 2. Checks if sync is enabled (sync directory exists).
  /// 3. If enabled: runs initial import, starts periodic sync, starts watcher.
  /// 4. If not enabled: logs and skips. App works normally in single-device mode.
  ///
  /// This should not block app startup — errors are caught and logged.
  Future<void> initialize() async {
    try {
      // Ensure NodeIdentity is resolved (should already be from bootstrap)
      final nodeId = NodeIdentity.cachedNodeId;
      debugPrint('SyncLifecycle: nodeId=$nodeId');

      // Check if sync is enabled
      final isEnabled = await _ref.read(syncEnabledProvider.future);

      // Guard: provider may have been disposed during the await above
      if (!_ref.mounted) {
        debugPrint('SyncLifecycle: Ref disposed during init — aborting');
        return;
      }

      if (!isEnabled) {
        debugPrint('SyncLifecycle: Sync disabled — no sync directory found');
        return;
      }

      final orchestrator = _ref.read(syncOrchestratorProvider);

      // Run initial import to catch up on changes from other devices
      try {
        final result = await orchestrator.importChanges();
        debugPrint('SyncLifecycle: Initial import complete — $result');
      } catch (e) {
        debugPrint('SyncLifecycle: Initial import failed — $e');
        // Continue anyway — periodic sync will retry
      }

      // Guard: provider may have been disposed during the import await
      if (!_ref.mounted) {
        debugPrint('SyncLifecycle: Ref disposed during import — aborting');
        return;
      }

      // Start periodic sync (30-second interval)
      orchestrator.startPeriodicSync();

      // Start file watcher for real-time detection
      _watchSubscription = orchestrator.watch().listen((_) async {
        try {
          await orchestrator.importChanges();
        } catch (e) {
          debugPrint('SyncLifecycle: Watch-triggered import failed — $e');
        }
      });

      // Listen to app lifecycle events
      WidgetsBinding.instance.addObserver(this);

      _isActive = true;
      debugPrint('SyncLifecycle: Initialized — periodic sync and watcher active');
    } catch (e) {
      debugPrint('SyncLifecycle: Initialization failed — $e');
      // App must work without sync
    }
  }

  /// Called after any repository mutation (create, update, delete).
  ///
  /// Debounces for 2 seconds of inactivity, then triggers an export.
  /// This avoids exporting on every keystroke during rapid editing.
  void onDatabaseChanged() {
    if (!_isActive) return;

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 2), () async {
      try {
        final orchestrator = _ref.read(syncOrchestratorProvider);
        await orchestrator.exportChanges();
      } catch (e) {
        debugPrint('SyncLifecycle: Debounced export failed — $e');
      }
    });
  }

  /// App lifecycle callback — import on resume, export+stop on pause.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isActive) return;

    final orchestrator = _ref.read(syncOrchestratorProvider);

    switch (state) {
      case AppLifecycleState.resumed:
        // App comes to foreground — trigger immediate import
        orchestrator.importChanges().catchError((e) {
          debugPrint('SyncLifecycle: Resume import failed — $e');
          return const SyncResult(
            nodesProcessed: 0,
            changesetsProcessed: 0,
            rowsInserted: 0,
            rowsUpdated: 0,
            rowsSkipped: 0,
          );
        });
        // Restart periodic sync if it was stopped
        orchestrator.startPeriodicSync();
        break;
      case AppLifecycleState.paused:
        // App goes to background — export pending changes, stop periodic
        orchestrator.exportChanges().catchError((e) {
          debugPrint('SyncLifecycle: Pause export failed — $e');
        });
        orchestrator.stopPeriodicSync();
        break;
      default:
        break;
    }
  }

  /// Disposes all resources.
  void dispose() {
    _debounceTimer?.cancel();
    _watchSubscription?.cancel();
    if (_isActive) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _isActive = false;
  }
}
