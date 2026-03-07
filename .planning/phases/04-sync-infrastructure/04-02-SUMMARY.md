---
phase: 04-sync-infrastructure
plan: 02
subsystem: sync
tags: [file-sync, icloud, syncthing, file-transport, orchestrator, tonsky]

# Dependency graph
requires:
  - phase: 04-sync-infrastructure
    provides: ChangesetEngine, ChangesetSerializer, HlcService, NodeIdentity
provides:
  - SyncDirectory for platform-specific sync folder detection (iCloud Drive / XDG data)
  - FileTransport for atomic file-per-device changeset I/O
  - SyncState for per-remote-node sequence tracking
  - SyncOrchestrator for full export→watch→import sync lifecycle
  - Riverpod providers for all sync components
affects: [04-sync-infrastructure, 05-settings-polish]

# Tech tracking
tech-stack:
  added: []
  patterns: [Tonsky file-per-device sync, atomic file write (temp+rename), 500ms debounce for file watching, Completer-based concurrency lock, ValueNotifier for sync status]

key-files:
  created:
    - lib/core/sync/sync_directory.dart
    - lib/core/sync/file_transport.dart
    - lib/core/sync/sync_state.dart
    - lib/core/sync/sync_orchestrator.dart
    - test/core/sync/file_transport_test.dart
    - test/core/sync/sync_orchestrator_test.dart
  modified:
    - lib/core/providers/sync_providers.dart
    - lib/core/providers/sync_providers.g.dart

key-decisions:
  - "Atomic file writes via temp file + rename to prevent partial reads by remote devices"
  - "6-digit zero-padded sequence numbers (changeset_000001.json) for reliable sorting"
  - "SyncState stored in app support dir (not sync dir) since it's device-specific progress"
  - "Periodic polling at 30s as reliable fallback for iCloud Drive where file watching is unreliable"
  - "Completer-based concurrency lock serializes sync cycles to prevent overlapping merges"

patterns-established:
  - "SyncDirectory.setForTesting() pattern for test isolation with temp directories"
  - "SyncState.setFileForTesting() for test-local state files"
  - "_DeviceFixture helper class for multi-device sync tests"

requirements-completed: [SYN-01, SYN-03]

# Metrics
duration: 6min
completed: 2026-03-07
---

# Phase 4 Plan 2: File-Based Sync Transport Summary

**File-per-device sync transport with platform-aware directory detection, atomic changeset I/O, and an orchestrator coordinating export→watch→import cycles via Riverpod**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-07T16:27:44Z
- **Completed:** 2026-03-07T16:34:42Z
- **Tasks:** 2
- **Files modified:** 8

## Accomplishments
- SyncDirectory detects platform-appropriate sync folder (iCloud Drive on macOS, XDG data dir on Linux) with fallback
- FileTransport writes numbered changeset JSON files with atomic temp+rename and reads/filters by sequence number
- SyncState tracks per-remote-node processing progress in app support dir (local-only, not synced)
- SyncOrchestrator coordinates full sync lifecycle: export local changes → detect remote changes → import and merge
- File watching with 500ms debounce for real-time detection, periodic polling as reliable fallback
- 18 new tests (12 file transport + 6 orchestrator) including full round-trip multi-device sync

## Task Commits

Each task was committed atomically:

1. **Task 1: Sync directory management and file transport** - `2725304` (feat)
2. **Task 2: Sync orchestrator with file watching and periodic sync** - `87975fa` (feat)

## Files Created/Modified
- `lib/core/sync/sync_directory.dart` - Platform-specific sync folder detection (iCloud/XDG)
- `lib/core/sync/file_transport.dart` - Atomic changeset file read/write with sequence numbering
- `lib/core/sync/sync_state.dart` - Per-remote-node sequence tracking in app support dir
- `lib/core/sync/sync_orchestrator.dart` - Full sync lifecycle coordinator with concurrency guard
- `lib/core/providers/sync_providers.dart` - Riverpod providers for all sync components
- `test/core/sync/file_transport_test.dart` - 12 tests for file transport and sync directory
- `test/core/sync/sync_orchestrator_test.dart` - 6 tests for orchestrator round-trip, concurrency, status

## Decisions Made
- **Atomic file writes:** Write to temp file, then rename — prevents other devices from reading partial JSON
- **6-digit sequence numbers:** `changeset_000001.json` format supports up to 999,999 changesets before compaction needed
- **Local sync state:** SyncState stored in app support dir, not sync dir, since per-device progress shouldn't replicate
- **Periodic polling fallback:** 30s polling interval for iCloud Drive where file watching is unreliable
- **Completer-based lock:** Serializes concurrent sync calls to prevent overlapping merge operations

## Deviations from Plan

None - plan executed exactly as written.

## Review Findings

Review skipped — autonomous plan execution.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Sync transport layer complete, ready for Plan 04-03 (UI settings and sync configuration)
- SyncOrchestrator exposes status stream for UI binding via Riverpod
- syncEnabled provider allows UI to show/hide sync features based on directory availability
- Compaction noted as TODO for Phase 5 if changeset counts grow large

---
*Phase: 04-sync-infrastructure*
*Completed: 2026-03-07*
