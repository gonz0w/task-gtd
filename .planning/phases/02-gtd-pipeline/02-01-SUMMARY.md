---
phase: 02-gtd-pipeline
plan: 01
subsystem: database
tags: [drift, sqlite, crdt, dao, freezed, migration, gtd-entities]

requires:
  - phase: 01-foundation-data-model/01
    provides: Drift database with Tasks/Subtasks tables, CrdtColumns mixin pattern
  - phase: 01-foundation-data-model/03
    provides: TaskDao CRUD pattern, TaskModel domain class, TaskRepository pipeline

provides:
  - Projects, Areas, Contexts, Tags, TaskTags tables with CRDT columns
  - ProjectDao with progress tracking and auto Next Action detection
  - AreaDao with area-projects dashboard query
  - ContextDao and TagDao with full CRUD
  - TaskDao section-specific queries (inbox, completed, someday, waitingFor, byProject, byContext)
  - TaskModel extended with all GTD fields (projectId, contextId, status, waitingFor, recurrence)
  - TaskRepository with new section queries and status update method
  - Schema migration v1→v2 with addColumn for new task fields

affects: [02-02, 02-03, 02-04, 02-05, 02-06, 02-07]

tech-stack:
  added: []
  patterns: [entity DAO pattern (DatabaseAccessor with join queries), schema migration via addColumn, section-filtered task streams]

key-files:
  created:
    - lib/core/database/tables/projects_table.dart
    - lib/core/database/tables/areas_table.dart
    - lib/core/database/tables/contexts_table.dart
    - lib/core/database/tables/tags_table.dart
    - lib/core/database/tables/task_tags_table.dart
    - lib/core/database/daos/project_dao.dart
    - lib/core/database/daos/area_dao.dart
    - lib/core/database/daos/context_dao.dart
    - lib/core/database/daos/tag_dao.dart
  modified:
    - lib/core/database/tables/tasks_table.dart
    - lib/core/database/database.dart
    - lib/core/database/daos/task_dao.dart
    - lib/features/tasks/domain/task_model.dart
    - lib/features/tasks/data/task_repository.dart

key-decisions:
  - "Stub DAOs created in Task 1 for codegen, fleshed out in Task 2 — database.dart references all DAOs so codegen requires them"
  - "ProjectDao uses caseMatch+sum for completed count aggregation (avoids subquery)"
  - "AreaDao.watchAreaWithProjects uses asyncExpand for nested stream composition"
  - "TagDao.addTagToTask takes explicit CRDT fields rather than auto-generating them — caller controls HLC"
  - "Fixed intl dependency from ^0.19.0 to ^0.20.2 for flutter_localizations compatibility"

patterns-established:
  - "Entity DAO pattern: DatabaseAccessor with left-join for computed counts, grouped by entity PK"
  - "Section-specific task queries: reuse watchAllTasks with section parameter for status-based filtering"
  - "Schema migration: createTable for new tables, addColumn for extending existing tables"

requirements-completed: [ORG-01, ORG-05, ORG-06, ORG-09, ORG-10]

duration: 7min
completed: 2026-03-07
---

# Phase 2 Plan 01: Schema Migration + Entity DAOs Summary

**5 GTD entity tables (Projects, Areas, Contexts, Tags, TaskTags) with CRDT columns, 4 entity DAOs with progress tracking and join queries, TaskDao extended with section-specific queries (inbox/completed/someday/waitingFor), and TaskModel/TaskRepository updated with all organizational fields**

## Performance

- **Duration:** 7 min
- **Started:** 2026-03-07T13:34:11Z
- **Completed:** 2026-03-07T13:41:44Z
- **Tasks:** 2
- **Files modified:** 29

## Accomplishments
- Complete GTD entity schema: Projects (with area FK), Areas, Contexts (with icon), Tags (with color), TaskTags (many-to-many join)
- Tasks table extended with 7 new columns: projectId, contextId, status, waitingForPerson, waitingForDate, recurrenceRule, recurrenceType
- Schema migration v1→v2 with createTable for new tables and addColumn for extended task fields
- ProjectDao with task count aggregation, progress tracking, and auto Next Action detection per CONTEXT.md
- TaskDao section-specific queries enabling inbox, logbook, someday/maybe, and waiting-for views
- All 29 existing database tests pass — zero regressions

## Task Commits

Each task was committed atomically:

1. **Task 1: Create GTD entity tables and extend Tasks with organizational columns** - `ee7ede9` (feat)
2. **Task 2: Create entity DAOs, extend TaskDao, update TaskModel and TaskRepository** - `90afc80` (feat)

## Files Created/Modified
- `lib/core/database/tables/projects_table.dart` — Projects table with CrdtColumns, area FK, sort order
- `lib/core/database/tables/areas_table.dart` — Areas of Responsibility table with CrdtColumns
- `lib/core/database/tables/contexts_table.dart` — GTD Contexts table with icon field
- `lib/core/database/tables/tags_table.dart` — Tags table with color field
- `lib/core/database/tables/task_tags_table.dart` — Task-tag many-to-many join table (single UUIDv7 PK for CRDT)
- `lib/core/database/tables/tasks_table.dart` — Extended with projectId, contextId, status, waitingFor, recurrence columns
- `lib/core/database/database.dart` — Schema v2 with all new tables/DAOs registered and migration strategy
- `lib/core/database/daos/project_dao.dart` — CRUD + watchAllProjects with task counts, progress, auto Next Action
- `lib/core/database/daos/area_dao.dart` — CRUD + watchAreaWithProjects for dashboard view
- `lib/core/database/daos/context_dao.dart` — CRUD for GTD contexts
- `lib/core/database/daos/tag_dao.dart` — CRUD + addTagToTask, removeTagFromTask, watchTagsForTask
- `lib/core/database/daos/task_dao.dart` — Extended with watchInboxTasks, watchCompletedTasks, watchSomedayTasks, watchWaitingForTasks, watchTasksByProject, watchTasksByContext, updateTaskStatus
- `lib/features/tasks/domain/task_model.dart` — Added projectId, contextId, status, waitingFor, recurrence fields
- `lib/features/tasks/data/task_repository.dart` — Updated with new field mapping, section query proxies, status update method

## Decisions Made
- **Stub DAOs for codegen:** database.dart references all DAOs in @DriftDatabase annotation, so stub DAOs were needed in Task 1 for code generation to succeed. Full implementations added in Task 2.
- **ProjectDao aggregation:** Used `caseMatch` + `sum` for completed task count rather than a subquery — cleaner and compatible with Drift's query builder.
- **AreaDao nested streams:** Used `asyncExpand` to compose area + projects streams rather than a join, keeping the query simpler.
- **TagDao CRDT fields:** `addTagToTask` takes explicit HLC/nodeId/modified parameters rather than auto-generating — keeps CRDT metadata control with the caller (repository layer).
- **intl version bump:** Updated from `^0.19.0` to `^0.20.2` to resolve flutter_localizations version conflict introduced by SDK update.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] intl dependency version conflict with flutter_localizations**
- **Found during:** Task 1 (flutter analyze)
- **Issue:** `intl ^0.19.0` conflicted with `flutter_localizations` which requires `intl 0.20.2`
- **Fix:** Updated pubspec.yaml `intl` constraint to `^0.20.2`
- **Files modified:** pubspec.yaml, pubspec.lock
- **Verification:** `flutter analyze` resolves dependencies successfully
- **Committed in:** ee7ede9 (Task 1 commit)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Dependency version fix was necessary for compilation. No scope creep.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None beyond the auto-fixed deviation above.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- All GTD entity tables and DAOs ready for repository/provider layer (Plan 02-02)
- TaskDao section queries ready for sidebar navigation wiring (Plan 02-02)
- TaskModel with all GTD fields ready for capture modal (Plan 02-03) and clarify workflow (Plan 02-04)
- Schema migration strategy established for future column additions
- All existing tests pass — safe to build on this foundation

---
*Phase: 02-gtd-pipeline*
*Completed: 2026-03-07*
