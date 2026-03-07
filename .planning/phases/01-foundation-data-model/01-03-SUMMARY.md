---
phase: 01-foundation-data-model
plan: 03
subsystem: tasks, database, ui
tags: [drift, dao, riverpod, freezed, crud, task-list, inline-add, overdue-styling]

requires:
  - phase: 01-foundation-data-model/01
    provides: Drift database with Tasks/Subtasks tables, theme with overdue color
  - phase: 01-foundation-data-model/02
    provides: Navigation shell with sidebar, TaskListPage placeholder, go_router

provides:
  - TaskDao with CRUD operations, tombstone filtering, defer-date filtering, subtask count join
  - Freezed TaskModel domain class bridging Drift data and application logic
  - TaskRepository with UUIDv7 generation and CRDT-safe mutations
  - Reactive task list via Riverpod stream provider with section filtering
  - TaskMutations notifier for add, complete, uncomplete, delete
  - Medium-density TaskRow widget with overdue coral styling on due date text
  - InlineAddTask quick-add row with Enter-to-create and auto-refocus
  - Sidebar Inbox badge wired to real task count

affects: [01-04, 01-05]

tech-stack:
  added: []
  patterns: [DAO → Repository → Provider → Widget data pipeline, Freezed domain models with abstract class (v3.x), TaskMutations notifier for fire-and-forget mutations, Dismissible for swipe-to-delete]

key-files:
  created:
    - lib/core/database/daos/task_dao.dart
    - lib/features/tasks/domain/task_model.dart
    - lib/features/tasks/data/task_repository.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart
    - lib/features/tasks/presentation/widgets/task_row.dart
    - lib/features/tasks/presentation/widgets/inline_add_task.dart
  modified:
    - lib/core/database/database.dart
    - lib/features/tasks/presentation/pages/task_list_page.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/shell/presentation/widgets/sidebar.dart

key-decisions:
  - "Renamed TaskListNotifier to TaskMutations to avoid Riverpod codegen name collision with taskListProvider"
  - "Used abstract class for Freezed 3.x compatibility (mixin-based codegen requires abstract keyword)"
  - "CRDT HLC metadata filled with ISO8601 timestamp and 'local' nodeId until sync is implemented in Phase 4"
  - "Subtask counts computed via left-join in DAO query rather than denormalized columns"

patterns-established:
  - "Data pipeline: DAO → Repository → Riverpod Provider → Widget for all feature data flows"
  - "TaskMutations pattern: separate notifier for mutations, stream provider for reactive reads"
  - "Freezed abstract class: all domain models use abstract class with _$ mixin (Freezed 3.x)"
  - "Dismissible swipe-to-delete: all list items use Dismissible for soft-delete"

requirements-completed: [TSK-01, TSK-02, TSK-03]

duration: 11min
completed: 2026-03-07
---

# Phase 1 Plan 03: Task CRUD Pipeline and Task List UI Summary

**Drift DAO with CRDT-safe CRUD, Freezed TaskModel, reactive Riverpod task list with medium-density rows, overdue coral styling on due dates, inline quick-add, and sidebar badge wired to real task count**

## Performance

- **Duration:** 11 min
- **Started:** 2026-03-07T03:34:46Z
- **Completed:** 2026-03-07T03:46:35Z
- **Tasks:** 2
- **Files modified:** 16 (6 created, 4 modified, 6 generated)

## Accomplishments
- Full task CRUD pipeline: DAO → Repository → Provider → Widget with reactive Drift streams
- TaskDao filters tombstoned (isDeleted) and future-deferred (deferDate) tasks in all queries
- Inline quick-add creates tasks instantly with UUIDv7 IDs and Enter key, auto-refocuses for rapid entry
- Medium-density task rows with checkbox, title, notes preview, subtask badge, and due date badge
- Overdue due dates display warm coral text only — no row background changes per CONTEXT.md
- Sidebar Inbox count badge reflects real task count via Riverpod stream provider

## Task Commits

Each task was committed atomically:

1. **Task 1: Create Task DAO, domain model, and repository with CRDT-aware operations** - `4feb8ce` (feat)
2. **Task 2: Build task list page with medium-density rows, overdue styling, and inline quick-add** - `f8af817` (feat)

## Files Created/Modified
- `lib/core/database/daos/task_dao.dart` — Drift DAO with CRUD, tombstone filtering, defer-date filtering, subtask count join
- `lib/core/database/daos/task_dao.g.dart` — Generated DAO mixin
- `lib/features/tasks/domain/task_model.dart` — Freezed domain model with subtask count fields
- `lib/features/tasks/domain/task_model.freezed.dart` — Generated Freezed code
- `lib/features/tasks/data/task_repository.dart` — Repository bridging domain and Drift with UUIDv7
- `lib/features/tasks/data/task_repository.g.dart` — Generated Riverpod provider
- `lib/features/tasks/presentation/providers/task_list_provider.dart` — Stream provider + TaskMutations notifier
- `lib/features/tasks/presentation/providers/task_list_provider.g.dart` — Generated providers
- `lib/features/tasks/presentation/widgets/task_row.dart` — Medium-density row with overdue coral styling
- `lib/features/tasks/presentation/widgets/inline_add_task.dart` — Quick-add row with Enter-to-create
- `lib/features/tasks/presentation/pages/task_list_page.dart` — Full task list with AsyncValue handling and empty state
- `lib/features/shell/presentation/pages/shell_page.dart` — Now ConsumerStatefulWidget with task count provider
- `lib/features/shell/presentation/widgets/sidebar.dart` — Updated to accept and pass inboxCount
- `lib/core/database/database.dart` — Registered TaskDao in @DriftDatabase annotation
- `lib/core/database/database.g.dart` — Regenerated with DAO accessor
- `lib/core/routing/app_router.g.dart` — Regenerated (no logical changes)

## Decisions Made
- **TaskMutations naming:** Renamed from TaskListNotifier to avoid Riverpod codegen collision where both the stream provider and notifier would generate `taskListProvider`. TaskMutations generates `taskMutationsProvider` cleanly.
- **Freezed 3.x abstract class:** Freezed 3.x generates `mixin _$TaskModel` (not abstract class), requiring the model class to be declared `abstract class TaskModel with _$TaskModel`.
- **HLC placeholder:** CRDT metadata (hlc, nodeId, modified) filled with ISO8601 timestamps and 'local' nodeId. Real HLC generation deferred to Phase 4 sync implementation.
- **Subtask counts via join:** Computed via left-join in watchAllTasks rather than denormalized columns, keeping the schema normalized and CRDT-friendly.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Freezed 3.x requires abstract class keyword**
- **Found during:** Task 1 (TaskModel creation)
- **Issue:** Freezed 3.x generates `mixin _$TaskModel` not `abstract class _$TaskModel`, causing `non_abstract_class_inherits_abstract_member` error
- **Fix:** Added `abstract` keyword to `class TaskModel with _$TaskModel`
- **Files modified:** lib/features/tasks/domain/task_model.dart
- **Verification:** `flutter analyze` passes cleanly
- **Committed in:** 4feb8ce (Task 1 commit)

**2. [Rule 3 - Blocking] Riverpod codegen name collision between stream provider and notifier**
- **Found during:** Task 2 (provider creation)
- **Issue:** Both `taskList` function and `TaskListNotifier` class generated `taskListProvider`, causing duplicate symbol
- **Fix:** Renamed notifier to `TaskMutations` which generates `taskMutationsProvider`
- **Files modified:** lib/features/tasks/presentation/providers/task_list_provider.dart, lib/features/tasks/presentation/pages/task_list_page.dart
- **Verification:** `flutter analyze` passes, codegen produces distinct providers
- **Committed in:** f8af817 (Task 2 commit)

---

**Total deviations:** 2 auto-fixed (1 bug, 1 blocking)
**Impact on plan:** Both fixes were necessary for compilation. No scope creep.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None beyond the auto-fixed deviations above.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- Task CRUD pipeline fully operational — ready for detail panel (Plan 04) to wire onTap
- TaskRepository and providers ready for subtask operations (Plan 04)
- TaskRow ready for inline subtask expand and completion animation (Plan 04/05)
- All GTD sections share the same TaskListPage with section filtering
- ShellPage ready for detail panel addition (right-side slide-in panel)

---
*Phase: 01-foundation-data-model*
*Completed: 2026-03-07*
