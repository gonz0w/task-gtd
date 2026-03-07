---
phase: 04-sync-infrastructure
plan: 01
subsystem: sync
tags: [hlc, crdt, changeset, conflict-resolution, uuid]

# Dependency graph
requires:
  - phase: 01-foundation-data-model
    provides: Drift database with CrdtColumns mixin on all 7 tables
provides:
  - HlcService for monotonic timestamp generation
  - NodeIdentity for persistent device ID
  - CrdtMetadata.stamp() helper for all repository writes
  - ChangesetEngine for export/import/merge across all 7 tables
  - ChangesetSerializer for JSON changeset encoding
affects: [04-sync-infrastructure]

# Tech tracking
tech-stack:
  added: []
  patterns: [HLC timestamp format (ISO8601-counter-nodeId), last-write-wins merge, dependency-ordered table import, sync_state.json per-node tracking]

key-files:
  created:
    - lib/core/sync/hlc_service.dart
    - lib/core/sync/node_identity.dart
    - lib/core/sync/crdt_metadata.dart
    - lib/core/sync/changeset_engine.dart
    - lib/core/sync/changeset_serializer.dart
    - lib/core/providers/sync_providers.dart
    - test/core/sync/hlc_service_test.dart
    - test/core/sync/changeset_engine_test.dart
  modified:
    - lib/bootstrap.dart
    - lib/core/database/daos/task_dao.dart
    - lib/features/tasks/data/task_repository.dart
    - lib/features/tasks/data/subtask_repository.dart
    - lib/features/projects/data/project_repository.dart
    - lib/features/areas/data/area_repository.dart
    - lib/features/contexts/data/context_repository.dart
    - lib/features/tags/data/tag_repository.dart
    - test/core/database/task_dao_test.dart

key-decisions:
  - "NodeIdentity resolved at app startup (bootstrap.dart) for synchronous HlcService provider — avoids async cascade through 39+ provider call sites"
  - "HLC hand-rolled (~120 lines) instead of pub package — avoids critical-path dependency for simple algorithm"
  - "ChangesetEngine uses raw SQL (customSelect/customStatement) for table-agnostic export/merge — no per-table DAO methods needed"
  - "Merge processes tables in FK dependency order: areas → projects → contexts → tags → tasks → subtasks → task_tags"

patterns-established:
  - "CrdtMetadata.stamp(hlcService) pattern for all database writes — replaces DateTime.now()/nodeId:'local'"
  - "HLC format: {ISO8601}-{counter:04x}-{nodeId} — lexicographically sortable for conflict resolution"
  - "Repository constructors accept HlcService as parameter, provided via hlcServiceProvider"
  - "DAO methods that stamp HLC metadata accept HlcService parameter from repository layer"

requirements-completed: [SYN-02, SYN-03]

# Metrics
duration: 11min
completed: 2026-03-07
---

# Phase 4 Plan 1: CRDT Sync Engine Summary

**HLC-based CRDT sync engine with proper device identity, changeset export/import across all 7 tables, and last-write-wins merge conflict resolution**

## Performance

- **Duration:** 11 min
- **Started:** 2026-03-07T16:13:44Z
- **Completed:** 2026-03-07T16:25:00Z
- **Tasks:** 2
- **Files modified:** 24

## Accomplishments
- Real HLC timestamps on every database write with unique device nodeId (no more 'local' placeholders)
- ChangesetEngine exports all changes since a given HLC as structured JSON covering all 7 synced tables
- Merge imports resolve conflicts via HLC comparison — later HLC wins at row level, tombstones propagate
- 18 new unit tests (7 HLC + 11 changeset) covering monotonicity, counter increment, export filtering, merge insert/update/skip, serialization round-trip

## Task Commits

Each task was committed atomically:

1. **Task 1: HLC service, node identity, and CRDT metadata helper** - `6241c50` (feat)
2. **Task 2: Changeset export/import engine with HLC-based merge** - `55b7cd5` (feat)

## Files Created/Modified
- `lib/core/sync/hlc_service.dart` - Hybrid Logical Clock with monotonic timestamps
- `lib/core/sync/node_identity.dart` - Persistent UUIDv4 device ID (databases/node_id.txt)
- `lib/core/sync/crdt_metadata.dart` - CrdtMetadata.stamp() helper for all writes
- `lib/core/sync/changeset_engine.dart` - Export/import/merge engine for all 7 tables
- `lib/core/sync/changeset_serializer.dart` - JSON envelope serialization
- `lib/core/providers/sync_providers.dart` - hlcServiceProvider (synchronous)
- `lib/bootstrap.dart` - NodeIdentity.resolve() at startup
- `lib/core/database/daos/task_dao.dart` - DAO methods accept HlcService parameter
- `lib/features/*/data/*_repository.dart` - All 6 repositories use CrdtMetadata.stamp()
- `test/core/sync/hlc_service_test.dart` - 7 HLC unit tests
- `test/core/sync/changeset_engine_test.dart` - 11 changeset/merge tests

## Decisions Made
- **NodeIdentity at bootstrap:** Resolved async node ID at app startup to keep all providers synchronous. This avoids converting 39+ provider call sites from sync to async, which would have been massively disruptive.
- **Hand-rolled HLC:** ~120 lines of code vs adding a pub dependency for a critical-path algorithm. The HLC algorithm is well-defined and simple.
- **Raw SQL for ChangesetEngine:** Used customSelect/customStatement for table-agnostic queries. This avoids writing per-table DAO export/merge methods and naturally handles all column types.
- **FK-ordered merge:** Tables processed in areas→projects→contexts→tags→tasks→subtasks→task_tags order to satisfy foreign key constraints during import.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] TaskDao methods needed HlcService parameter**
- **Found during:** Task 1 (Repository updates)
- **Issue:** Plan said "pass HlcService to DAO" for methods like completeTask, reorderTasks, moveTaskToProject — but these had different signatures
- **Fix:** Updated TaskDao method signatures to accept HlcService, used CrdtMetadata.stamp() inside
- **Files modified:** lib/core/database/daos/task_dao.dart, test/core/database/task_dao_test.dart
- **Verification:** All 20 existing DAO tests pass with updated signatures
- **Committed in:** 6241c50

**2. [Rule 3 - Blocking] Repository provider async cascade risk**
- **Found during:** Task 1 (Provider wiring)
- **Issue:** Making taskRepositoryProvider async (FutureProvider) would break 39+ existing call sites across the app that use `ref.watch(taskRepositoryProvider)` synchronously
- **Fix:** Made NodeIdentity.resolve() callable at bootstrap (before ProviderScope), cached result for synchronous access. HlcService provider stays synchronous.
- **Files modified:** lib/core/sync/node_identity.dart, lib/bootstrap.dart, lib/core/providers/sync_providers.dart
- **Verification:** All provider call sites unchanged, build_runner succeeds
- **Committed in:** 6241c50

---

**Total deviations:** 2 auto-fixed (2 blocking)
**Impact on plan:** Both fixes necessary for correct integration without disrupting the existing codebase. No scope creep.

## Review Findings

Review skipped — autonomous plan execution.

## Issues Encountered
None — implementation matched plan intent closely.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- HLC service and changeset engine ready for Plan 04-02 (file transport layer)
- ChangesetSerializer provides the JSON format that file transport will read/write
- ChangesetEngine.getLastSyncHlc/setLastSyncHlc ready for sync orchestrator

---
*Phase: 04-sync-infrastructure*
*Completed: 2026-03-07*
