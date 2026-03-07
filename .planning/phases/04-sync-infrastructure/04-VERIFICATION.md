---
phase: 04-sync-infrastructure
verified: 2026-03-07T17:15:00Z
status: gaps_found
score: 9/11 must-haves verified
gaps:
  - truth: "App automatically exports changes after every database write"
    status: failed
    reason: "syncHookProvider is defined in sync_providers.dart but no repository calls it — database mutations never trigger debounced exports"
    artifacts:
      - path: "lib/features/tasks/data/task_repository.dart"
        issue: "No call to syncHookProvider or onDatabaseChanged after mutations"
      - path: "lib/features/projects/data/project_repository.dart"
        issue: "No call to syncHookProvider after mutations"
      - path: "lib/features/areas/data/area_repository.dart"
        issue: "No call to syncHookProvider after mutations"
      - path: "lib/features/contexts/data/context_repository.dart"
        issue: "No call to syncHookProvider after mutations"
      - path: "lib/features/tags/data/tag_repository.dart"
        issue: "No call to syncHookProvider after mutations"
      - path: "lib/features/tasks/data/subtask_repository.dart"
        issue: "No call to syncHookProvider after mutations"
    missing:
      - "Each repository provider must read syncHookProvider and call it after every successful create/update/delete"
      - "OR: pass VoidCallback onChanged to repository constructor from the provider factory"
human_verification:
  - test: "Launch app and verify sync status indicator in sidebar"
    expected: "Bottom of sidebar shows gray dot with 'Sync off' when no sync directory exists; shows green dot with 'Synced' when sync directory is present"
    why_human: "Visual appearance and correct positioning in sidebar layout"
  - test: "Create sync directory and restart app, create tasks, check for changeset files"
    expected: "Changeset JSON files appear in sync_dir/<nodeId>/ subdirectory"
    why_human: "Requires real filesystem interaction with platform-specific paths"
  - test: "Two-device sync with real file sync service (iCloud/Syncthing)"
    expected: "Tasks created on device A appear on device B after sync cycle"
    why_human: "Requires two physical devices with shared filesystem"
---

# Phase 4: Sync Infrastructure Verification Report

**Phase Goal:** Two devices can edit tasks independently (including offline) and converge to a consistent state via file-level sync without any backend server
**Verified:** 2026-03-07T17:15:00Z
**Status:** gaps_found
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Every database write stamps a proper HLC timestamp with a unique device nodeId (not 'local') | ✓ VERIFIED | 21 calls to `CrdtMetadata.stamp()` across all 6 repositories + TaskDao. Zero `nodeId: 'local'` in lib/ (only in a comment in crdt_metadata.dart). |
| 2 | Changes since a given HLC can be exported as a JSON changeset covering all 7 synced tables | ✓ VERIFIED | `ChangesetEngine.exportChangeset(sinceHlc:)` queries all 7 tables in `_tableOrder` via `SELECT * FROM $tableName WHERE modified > ?`. ChangesetSerializer wraps in versioned JSON envelope. |
| 3 | An imported changeset merges correctly — later HLC wins for same-row conflicts | ✓ VERIFIED | `ChangesetEngine.mergeChangeset()` compares `modified` HLC values: insert if new, update if incoming > local, skip if local >= incoming. Uses `HlcService.compare()` (lexicographic). |
| 4 | Tombstoned (soft-deleted) rows are included in changesets so deletes propagate | ✓ VERIFIED | Export query has no `WHERE is_deleted = 0` filter — all rows with modified > sinceHlc are included. Integration test 5 explicitly verifies delete propagation. |
| 5 | Each device writes its changesets to its own subdirectory within the sync folder | ✓ VERIFIED | `FileTransport.writeChangeset()` writes to `syncDir/<nodeId>/changeset_<seq>.json`. Atomic write via temp+rename. 6-digit zero-padded sequence numbers. |
| 6 | The app detects new changeset files from other devices and merges them automatically | ✓ VERIFIED | `SyncOrchestrator.watch()` uses `Directory.watch(recursive: true)` with 500ms debounce. `startPeriodicSync()` polls every 30s as fallback. Both trigger `importChanges()`. |
| 7 | Sync works via any file-based sync service (iCloud Drive on macOS, Syncthing/manual folder on Linux) | ✓ VERIFIED | `SyncDirectory` detects platform: macOS → iCloud Drive path (`~/Library/Mobile Documents/com~apple~CloudDocs/TaskGTD/`), Linux → `~/.local/share/task-gtd/sync/`. No service-specific code. |
| 8 | A device that was offline merges all accumulated remote changes on reconnect | ✓ VERIFIED | `SyncLifecycle.initialize()` runs initial import on startup. `didChangeAppLifecycleState(resumed)` triggers import on foreground. Integration test 4 verifies offline→merge scenario. |
| 9 | App automatically exports changes after every database write | ✗ FAILED | `syncHookProvider` is defined and returns `SyncLifecycle.onDatabaseChanged`, but NO repository calls it. The hook is orphaned — never invoked by any feature code. |
| 10 | Two devices editing tasks independently converge to the same state after sync | ✓ VERIFIED | 6 integration tests prove: basic sync, concurrent edits, HLC conflict resolution, offline merge, delete propagation, multi-table FK integrity. All use real DB + filesystem. |
| 11 | User can see sync status in the sidebar (syncing, synced, error, disabled) | ✓ VERIFIED | `SyncStatusIndicator` widget in sidebar at line 215. Watches `syncEnabledProvider` and `syncStatusProvider`. Shows 4 states: green/Synced, spinner/Syncing, coral/Sync error, gray/Sync off. Adapts to collapsed sidebar. |

**Score:** 9/11 truths verified

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `lib/core/sync/hlc_service.dart` | HLC timestamp service | ✓ VERIFIED | 124 lines. `now()`, `receive()`, `compare()`. Proper HLC algorithm. |
| `lib/core/sync/node_identity.dart` | Persistent device node ID | ✓ VERIFIED | 71 lines. UUIDv4 with file persistence + cached synchronous access. |
| `lib/core/sync/crdt_metadata.dart` | CrdtMetadata.stamp() helper | ✓ VERIFIED | 18 lines. Returns `(hlc, nodeId, modified)` record. Used 21x across codebase. |
| `lib/core/sync/changeset_engine.dart` | Changeset export/merge | ✓ VERIFIED | 283 lines. Raw SQL queries for table-agnostic export. FK-ordered merge in transaction. |
| `lib/core/sync/changeset_serializer.dart` | JSON serialization | ✓ VERIFIED | 60 lines. Versioned JSON envelope with toJson/fromJson. |
| `lib/core/sync/sync_directory.dart` | Platform sync dir detection | ✓ VERIFIED | 149 lines. macOS iCloud + Linux XDG. Detect-only (no auto-create). |
| `lib/core/sync/file_transport.dart` | File I/O for changesets | ✓ VERIFIED | 145 lines. Atomic write, sequence numbering, filtered reads. |
| `lib/core/sync/sync_orchestrator.dart` | Sync cycle coordination | ✓ VERIFIED | 341 lines. Export/import flows, file watching, periodic polling, concurrency lock. |
| `lib/core/sync/sync_state.dart` | Per-node sync progress | ✓ VERIFIED | 114 lines. Sequence tracking + last export HLC. Local-only storage. |
| `lib/core/sync/sync_lifecycle.dart` | App lifecycle wiring | ✓ VERIFIED | 162 lines. Startup init, debounced export, app lifecycle hooks. |
| `lib/features/shell/presentation/widgets/sync_status_indicator.dart` | Sidebar sync status | ✓ VERIFIED | 173 lines. 4 visual states, adapts to collapsed sidebar, manual sync tap. |
| `test/core/sync/sync_integration_test.dart` | End-to-end tests | ✓ VERIFIED | 533 lines. 6 test scenarios with _DeviceFixture helper. |
| `test/core/sync/hlc_service_test.dart` | HLC unit tests | ✓ VERIFIED | 168 lines. |
| `test/core/sync/changeset_engine_test.dart` | Changeset unit tests | ✓ VERIFIED | 400 lines. |
| `test/core/sync/file_transport_test.dart` | File transport tests | ✓ VERIFIED | 215 lines. |
| `test/core/sync/sync_orchestrator_test.dart` | Orchestrator tests | ✓ VERIFIED | 354 lines. |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `*_repository.dart` (all 6) | `crdt_metadata.dart` | `CrdtMetadata.stamp()` | ✓ WIRED | 21 calls found across all repositories + TaskDao |
| `changeset_engine.dart` | `database.dart` | SQL queries with `WHERE modified > ?` | ✓ WIRED | Line 167: `SELECT * FROM $tableName WHERE modified > ?` |
| `sync_orchestrator.dart` | `changeset_engine.dart` | `exportChangeset()` + `mergeChangeset()` | ✓ WIRED | Lines 119, 188 |
| `sync_orchestrator.dart` | `file_transport.dart` | `writeChangeset()` + `readNewChangesets()` | ✓ WIRED | Lines 133, 174 |
| `bootstrap.dart` | `sync_lifecycle.dart` | `syncLifecycleProvider` + `initialize()` | ✓ WIRED | Lines 24-25: reads provider, calls initialize() post-frame |
| `sync_lifecycle.dart` | `sync_orchestrator.dart` | `exportChanges()`, `importChanges()`, `startPeriodicSync()` | ✓ WIRED | 7 calls found across startup, debounce, and lifecycle handlers |
| `sync_status_indicator.dart` | `sync_providers.dart` | `ref.watch(syncStatusProvider)` | ✓ WIRED | Line 45 |
| `sync_status_indicator.dart` | `sidebar.dart` | Instantiated in sidebar widget tree | ✓ WIRED | sidebar.dart line 215 |
| Repository mutations | `syncHookProvider` | Repositories call hook after writes | ✗ NOT_WIRED | syncHookProvider exists but no repository calls it |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|------------|-------------|--------|----------|
| SYN-01 | 04-02, 04-03 | App data syncs between devices via file-level sync | ✓ SATISFIED | SyncDirectory (iCloud/XDG), FileTransport (file I/O), SyncOrchestrator (full cycle), integration tests verify round-trip |
| SYN-02 | 04-01, 04-03 | Data model uses CRDT-based conflict resolution | ✓ SATISFIED | HLC timestamps on all writes, ChangesetEngine with last-write-wins merge, integration test 3 verifies conflict resolution |
| SYN-03 | 04-01, 04-02, 04-03 | Sync operates without backend server | ✓ SATISFIED | Entire design is file-based — no server, no accounts, no authentication. Sync via filesystem only. |

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `sync_orchestrator.dart` | 200 | `TODO: Add proper logging in Phase 5` | ℹ️ Info | Error handling present, just uses continue instead of logging |
| `sync_orchestrator.dart` | 298 | `TODO: Add proper logging in Phase 5` | ℹ️ Info | Periodic sync errors caught, just not logged |
| `file_transport.dart` | 110 | `TODO: Add proper logging in Phase 5` | ℹ️ Info | Corrupt files skipped with continue |
| `file_transport.dart` | 143 | `TODO(phase5): Compaction` | ℹ️ Info | Planned future optimization, not blocking |

No blocker anti-patterns found. All TODOs are deferred to Phase 5 and have working fallback behavior (catch + continue/skip).

### Human Verification Required

### 1. Sync Status Indicator Visual

**Test:** Launch the app, check sidebar bottom for sync status indicator.
**Expected:** Gray dot with "Sync off" when no sync directory exists. Green dot with "Synced" when sync directory is present. Indicator adapts when sidebar is collapsed (dot only).
**Why human:** Visual appearance and layout positioning.

### 2. Real File Sync Service

**Test:** Create sync directory at platform path, restart app, create tasks, check for changeset files in sync_dir/<nodeId>/.
**Expected:** Numbered changeset JSON files appear after task creation (once auto-export gap is fixed).
**Why human:** Requires real filesystem interaction with platform-specific paths.

### 3. Two-Device Convergence

**Test:** Install on two devices sharing a sync directory (iCloud/Syncthing). Create and edit tasks on both.
**Expected:** Both devices converge to same state after sync cycle.
**Why human:** Requires two physical devices with shared filesystem.

### Gaps Summary

**1 gap found — auto-export on database mutation is not wired.**

The `syncHookProvider` is correctly defined in `sync_providers.dart` and returns `SyncLifecycle.onDatabaseChanged` (a debounced export trigger). However, none of the 6 repositories (task, subtask, project, area, context, tag) actually call this hook after mutations. The hook is orphaned.

**Impact:** Without this wiring, local changes are only exported via:
- Periodic sync (every 30 seconds) — so changes eventually propagate
- App lifecycle pause event — exports when app goes to background
- Manual sync tap on the indicator

This means changes take up to 30 seconds to appear on other devices instead of the intended ~2 seconds (debounce window). The infrastructure works, but the automatic trigger path is broken.

**Root cause:** The plan specified adding `syncHookProvider` calls to repositories, but this was either missed during execution or intentionally deferred. The summaries don't mention this wiring gap.

**Fix required:** Each repository provider needs to read `syncHookProvider` and pass it as a callback, or call it directly after successful mutations. This is a small change (~1-2 lines per repository provider factory).

---

_Verified: 2026-03-07T17:15:00Z_
_Verifier: AI (gsd-verifier)_
