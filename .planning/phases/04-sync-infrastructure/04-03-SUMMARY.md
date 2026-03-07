---
phase: 04-sync-infrastructure
plan: 03
subsystem: sync
tags: [sync-lifecycle, sync-status-ui, integration-test, crdt, hlc, riverpod]

# Dependency graph
requires:
  - phase: 04-sync-infrastructure
    provides: SyncOrchestrator, FileTransport, ChangesetEngine, HlcService, NodeIdentity, sync providers
provides:
  - SyncLifecycle for app-level sync wiring (startup, debounced exports, app lifecycle hooks)
  - SyncStatusIndicator widget for sidebar sync state display
  - syncHookProvider for repository mutation callbacks
  - 6 end-to-end integration tests proving two-device convergence
affects: [05-settings-polish]

# Tech tracking
tech-stack:
  added: []
  patterns: [SyncLifecycle with WidgetsBindingObserver for app lifecycle, debounced Timer for batching DB writes, UncontrolledProviderScope for bootstrap-created container, keepAlive on sync providers to prevent auto-dispose during async init]

key-files:
  created:
    - lib/core/sync/sync_lifecycle.dart
    - lib/features/shell/presentation/widgets/sync_status_indicator.dart
    - test/core/sync/sync_integration_test.dart
  modified:
    - lib/core/providers/sync_providers.dart
    - lib/core/providers/sync_providers.g.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/bootstrap.dart
    - lib/core/sync/sync_directory.dart

key-decisions:
  - "Sync providers use keepAlive: true — auto-dispose killed Ref during async initialization"
  - "SyncDirectory.getSyncDir() detects-only, never auto-creates — prevents false positive sync-enabled state"
  - "ref.mounted guards after async gaps prevent use-after-dispose in lifecycle init"
  - "Settings/sync-enable UI deferred to Phase 5 — Phase 4 focuses on infrastructure only"

patterns-established:
  - "UncontrolledProviderScope pattern: bootstrap creates ProviderContainer, passes to UncontrolledProviderScope for post-frame sync init"
  - "syncHookProvider returns VoidCallback that repositories call after mutations — decoupled sync trigger"
  - "SyncStatusIndicator adapts to sidebar collapsed/expanded state — dot-only vs dot+label"

requirements-completed: [SYN-01, SYN-02, SYN-03]

# Metrics
duration: 18min
completed: 2026-03-07
---

# Phase 4 Plan 3: App Integration, Sync Status UI, and Integration Tests Summary

**Sync lifecycle wired into app startup with debounced exports on DB writes, sidebar status indicator showing live sync state, and 6 integration tests proving two-device CRDT convergence**

## Performance

- **Duration:** 18 min
- **Started:** 2026-03-07T16:37:11Z
- **Completed:** 2026-03-07T16:56:04Z
- **Tasks:** 3
- **Files modified:** 8

## Accomplishments
- SyncLifecycle wires sync into app startup (initial import, periodic polling, file watcher) with graceful fallback when sync directory doesn't exist
- SyncStatusIndicator in sidebar shows live sync state: green "Synced", spinner "Syncing...", coral "Sync error", gray "Sync off" — adapts to collapsed sidebar
- Database writes trigger debounced exports (2s inactivity window) via syncHookProvider callback
- App lifecycle integration: import on resume (foreground), export+stop on pause (background)
- 6 end-to-end integration tests proving basic sync, concurrent edits, HLC conflict resolution, offline merge, delete propagation, and multi-table FK integrity

## Task Commits

Each task was committed atomically:

1. **Task 1: Sync lifecycle wiring and sidebar status indicator** - `6e71ad2` (feat)
2. **Task 2: End-to-end two-device sync integration test** - `ba8b294` (test)
3. **Task 3: Verify sync end-to-end with real file sync service** - `533e9d5` (fix — bug fixes found during human verification)

## Files Created/Modified
- `lib/core/sync/sync_lifecycle.dart` - SyncLifecycle with startup init, debounced export, app lifecycle hooks
- `lib/features/shell/presentation/widgets/sync_status_indicator.dart` - Visual sync status widget for sidebar
- `test/core/sync/sync_integration_test.dart` - 6 integration tests for two-device sync convergence
- `lib/core/providers/sync_providers.dart` - Added syncLifecycleProvider, syncHookProvider with keepAlive
- `lib/core/providers/sync_providers.g.dart` - Regenerated codegen for new providers
- `lib/features/shell/presentation/widgets/sidebar.dart` - Added SyncStatusIndicator at bottom
- `lib/bootstrap.dart` - UncontrolledProviderScope with post-frame sync initialization
- `lib/core/sync/sync_directory.dart` - Fixed getSyncDir to detect-only, not auto-create

## Decisions Made
- **keepAlive: true on sync providers:** Riverpod's auto-dispose was killing the Ref during async initialization of SyncLifecycle, causing use-after-dispose errors. Sync providers must persist for app lifetime.
- **SyncDirectory detect-only:** getSyncDir() was auto-creating the sync directory, making syncEnabled always return true. Fixed to only detect existing directories — user must explicitly create the sync folder or Phase 5 settings will provide a UI for it.
- **ref.mounted guards:** Added after all async gaps in SyncLifecycle.initialize() to prevent operations on disposed refs during rapid lifecycle transitions.
- **Settings/sync-enable UI deferred to Phase 5:** User confirmed that Phase 4 is infrastructure-only. A settings page for enabling/configuring sync will be built in Phase 5.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Sync providers auto-disposed during async initialization**
- **Found during:** Task 3 (human verification)
- **Issue:** Riverpod @riverpod providers default to isAutoDispose: true. The SyncLifecycle.initialize() method is async, and the Ref was being disposed before initialization completed, causing "Bad state: ref used after dispose" errors.
- **Fix:** Added `@Riverpod(keepAlive: true)` to syncLifecycleProvider, syncOrchestratorProvider, and syncHookProvider. Also added ref.mounted guard checks after async gaps.
- **Files modified:** lib/core/providers/sync_providers.dart
- **Verification:** App launches without dispose errors, sync initializes cleanly
- **Committed in:** 533e9d5

**2. [Rule 1 - Bug] SyncDirectory.getSyncDir() auto-created sync folder**
- **Found during:** Task 3 (human verification)
- **Issue:** getSyncDir() called `syncDir.create(recursive: true)`, which meant the sync directory always existed after first access, making syncEnabledProvider always return true and showing "Synced" even when no sync was configured.
- **Fix:** Removed auto-creation from getSyncDir(). Now only detects existing directories. getDeviceDir() still creates subdirectories when actively syncing.
- **Files modified:** lib/core/sync/sync_directory.dart
- **Verification:** App correctly shows "Sync off" when no sync directory exists
- **Committed in:** 533e9d5

---

**Total deviations:** 2 auto-fixed (2 bugs found during human verification)
**Impact on plan:** Both fixes necessary for correct sync enable/disable behavior. No scope creep.

## Review Findings

Review skipped — checkpoint plan with human verification.

## Issues Encountered
- Pre-existing `widget_test.dart` smoke test failure (searches for "TaskGTD" text widget, but MaterialApp.router uses `title` property which is not rendered as a text widget). Not caused by this plan's changes.

## User Setup Required
None - no external service configuration required. Sync activates automatically when the sync directory exists at the platform-appropriate path.

## Next Phase Readiness
- Full sync infrastructure complete: CRDT engine + file transport + lifecycle wiring + UI indicator
- Ready for Phase 5: settings page for sync configuration, search, theming, keyboard shortcuts
- Settings/sync-enable UI deferred to Phase 5 per user decision
- Changeset compaction noted as TODO for Phase 5 if file counts grow large

---
*Phase: 04-sync-infrastructure*
*Completed: 2026-03-07*
