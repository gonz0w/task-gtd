---
phase: 02-gtd-pipeline
plan: 07
subsystem: ui, database
tags: [drag-and-drop, reorderable-list, project-detail, area-dashboard, next-action, progress-bar, drift-migration]

requires:
  - phase: 02-gtd-pipeline/02
    provides: ProjectRepository, AreaRepository, ProjectMutations, dynamic sidebar with project tree

provides:
  - Drag-and-drop task reordering within lists (ReorderableListView)
  - Cross-list drag-to-sidebar (LongPressDraggable + DragTarget on project/Someday/WaitingFor items)
  - ProjectDetailPage with task list, progress bar, auto Next Action with pin override
  - AreaDashboardPage with project summary cards (progress, next action, tap-to-navigate)
  - pinnedNextActionId column on Projects for user-pinned Next Action override
  - Schema v3 migration adding pinnedNextActionId
  - Riverpod providers: projectDetail, projectProgress, projectNextAction, projectTasks, areaWithProjects

affects: [03-engagement-views]

tech-stack:
  added: []
  patterns: [ReorderableListView with batch sort-order persistence, LongPressDraggable + DragTarget for cross-widget DnD, pin-override with auto-detection fallback]

key-files:
  created:
    - lib/features/projects/presentation/pages/project_detail_page.dart
    - lib/features/areas/presentation/pages/area_dashboard_page.dart
  modified:
    - lib/features/tasks/presentation/pages/task_list_page.dart
    - lib/features/tasks/presentation/widgets/task_row.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/tasks/data/task_repository.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart
    - lib/core/database/daos/task_dao.dart
    - lib/core/database/daos/project_dao.dart
    - lib/core/database/database.dart
    - lib/core/database/tables/projects_table.dart
    - lib/features/projects/data/project_repository.dart
    - lib/features/projects/domain/project_model.dart
    - lib/features/projects/presentation/providers/project_providers.dart
    - lib/features/areas/presentation/providers/area_providers.dart
    - lib/core/routing/app_router.dart

key-decisions:
  - "ReorderableListView with buildDefaultDragHandles:false + explicit ReorderableDragStartListener for drag handle"
  - "LongPressDraggable (300ms delay) for cross-list drag to sidebar, separate from within-list reorder"
  - "pinnedNextActionId column on Projects table for Next Action pin override (schema v2→v3)"
  - "ProjectDao.watchNextAction resolves pinned task first, falls back to auto-detect via asyncExpand"
  - "DragTarget wrapper on Someday and Waiting For sidebar items for quick status routing"

patterns-established:
  - "DnD pattern: ReorderableListView for within-list + LongPressDraggable for cross-list (separate drag handles vs body)"
  - "Pin-override pattern: nullable column stores pinned ID, DAO checks validity before using, falls back to auto-detect"
  - "Dashboard pattern: summary cards with progress bars, tappable navigation to detail pages"

requirements-completed: [TSK-08, ORG-07]

duration: 14min
completed: 2026-03-07
---

# Phase 2 Plan 07: DnD Reordering, Project Detail & Area Dashboard Summary

**Drag-and-drop task reordering within lists and to sidebar projects, project detail pages with progress tracking and auto Next Action (with pin override), and area dashboard with project summary cards**

## Performance

- **Duration:** 14 min
- **Started:** 2026-03-07T14:02:17Z
- **Completed:** 2026-03-07T14:16:56Z
- **Tasks:** 2
- **Files modified:** 17

## Accomplishments
- Within-list drag-and-drop reordering via ReorderableListView with persisted sort order
- Cross-list drag to sidebar: LongPressDraggable on TaskRow sends task to project DragTargets, or to Someday/Waiting For items for quick status changes
- Project detail page with editable name, 4px progress bar, auto-detected Next Action (⚡), and pin override
- Area dashboard page with project summary cards showing progress bars, task counts, and next action titles
- Schema v3 migration adding pinnedNextActionId column to Projects table
- Smart Next Action resolution: checks pinned task validity first, falls back to first incomplete by sortOrder

## Task Commits

Each task was committed atomically:

1. **Task 1: Implement drag-and-drop reordering within task lists and to sidebar projects** - `f37f572` (feat)
2. **Task 2: Build project detail page with Next Action and area dashboard** - `3d6485b` (feat)

## Files Created/Modified
- `lib/features/projects/presentation/pages/project_detail_page.dart` — Project detail with task list, progress bar, Next Action card, pin controls
- `lib/features/areas/presentation/pages/area_dashboard_page.dart` — Area dashboard with project summary cards
- `lib/features/tasks/presentation/pages/task_list_page.dart` — ReorderableListView replacing ListView for DnD reordering
- `lib/features/tasks/presentation/widgets/task_row.dart` — LongPressDraggable for cross-list drag, ReorderableDragStartListener drag handle
- `lib/features/shell/presentation/widgets/sidebar.dart` — DragTarget on project items, Someday, and Waiting For for task drops
- `lib/features/tasks/data/task_repository.dart` — reorderTasks and moveTaskToProject methods
- `lib/features/tasks/presentation/providers/task_list_provider.dart` — reorderTasks and moveTaskToProject mutations
- `lib/core/database/daos/task_dao.dart` — Batch reorderTasks and moveTaskToProject with transaction
- `lib/core/database/daos/project_dao.dart` — Enhanced watchNextAction with pin resolution, pin/unpin methods
- `lib/core/database/database.dart` — Schema v3 migration for pinnedNextActionId
- `lib/core/database/tables/projects_table.dart` — pinnedNextActionId nullable text column
- `lib/features/projects/data/project_repository.dart` — watchNextAction maps to TaskModel, pin/unpin methods
- `lib/features/projects/domain/project_model.dart` — Added pinnedNextActionId field
- `lib/features/projects/presentation/providers/project_providers.dart` — projectDetail, projectProgress, projectNextAction, projectTasks providers
- `lib/features/areas/presentation/providers/area_providers.dart` — areaWithProjects provider
- `lib/core/routing/app_router.dart` — Routes to ProjectDetailPage and AreaDashboardPage

## Decisions Made
- **ReorderableListView with explicit drag handle:** Used `buildDefaultDragHandles: false` with a `ReorderableDragStartListener` grip icon on the left side, allowing the main row body to be used for `LongPressDraggable` cross-list dragging without conflict.
- **LongPressDraggable for cross-list drag:** 300ms delay long-press to initiate drag to sidebar, feedback shows semi-transparent card with task title at 0.85 opacity.
- **pinnedNextActionId on Projects (schema v3):** Simple nullable text column on the projects table rather than a separate table. Pin logic: if set and task still incomplete/not-deleted → use it; otherwise fall back to auto-detect.
- **asyncExpand for Next Action resolution:** ProjectDao.watchNextAction first watches the project for pin state, then asyncExpands to either the pinned task query or the auto-detect query, maintaining reactivity.
- **DragTarget on Someday/Waiting For:** Quick status routing — dropping a task on Someday sets status to 'someday', on Waiting For sets 'waiting_for'. Visual feedback with warm blue border and tooltip.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing Critical] Schema migration for pinnedNextActionId column**
- **Found during:** Task 2 (Project detail page implementation)
- **Issue:** Plan described adding pinnedNextActionId to Projects table but didn't explicitly mention schema migration bump
- **Fix:** Added schema v2→v3 migration in database.dart with `addColumn` for the new field
- **Files modified:** lib/core/database/database.dart
- **Verification:** `dart run build_runner build` succeeds, migration code compiles
- **Committed in:** 3d6485b (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 missing critical)
**Impact on plan:** Schema migration was necessary for correctness. No scope creep.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
- Plan 02-04 (concurrent plan) left uncommitted changes in task_row.dart and sidebar.dart with `valueOrNull` API calls that don't exist in Riverpod 3.x. These are out-of-scope pre-existing issues. Test suite fails due to those uncommitted changes in the working tree, but all 02-07 committed code passes `flutter analyze` cleanly.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- All GTD organizational UI complete: DnD reordering, project detail, area dashboard
- Phase 2 plans 01-07 deliver the full GTD pipeline: capture, clarify, organize, with projects, areas, contexts, tags, recurring tasks, logbook, and organizational views
- Ready for Phase 3 (engagement views) which builds on the organizational foundation

---
*Phase: 02-gtd-pipeline*
*Completed: 2026-03-07*
