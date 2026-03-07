---
phase: 02-gtd-pipeline
plan: 06
subsystem: ui
tags: [flutter, riverpod, gtd-views, logbook, someday, waiting-for, date-grouping, sortable-table]

requires:
  - phase: 02-gtd-pipeline/01
    provides: TaskDao section queries (watchCompletedTasks, watchSomedayTasks, watchWaitingForTasks), TaskRepository with section streams, TaskModel with GTD fields

provides:
  - Logbook page with date-grouped completed tasks and uncomplete-to-restore
  - Someday/Maybe dedicated page with move-to-active action and inline quick-add
  - Waiting For table view with sortable columns (name, person, date, due) and Resolve/Follow Up actions
  - Section stream providers (completedTasks, somedayTasks, waitingForTasks) with count providers for sidebar badges
  - Sidebar Waiting For entry with badge count
  - updateTaskStatus method on TaskMutations provider

affects: [02-04, 02-07]

tech-stack:
  added: []
  patterns: [date-grouped list view with sticky headers, sortable table layout with column header state, section-specific Riverpod stream providers]

key-files:
  created:
    - lib/features/tasks/presentation/providers/section_providers.dart
    - lib/features/tasks/presentation/pages/logbook_page.dart
    - lib/features/tasks/presentation/pages/someday_page.dart
    - lib/features/tasks/presentation/pages/waiting_for_page.dart
  modified:
    - lib/core/routing/app_router.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart

key-decisions:
  - "Waiting For inserted at sidebar index 5 between Someday (4) and Logbook (6), shifting Projects to 7 and Areas to 8"
  - "Logbook date groups: Today, Yesterday, This Week, Last Week, then monthly headers (e.g., February 2026) — no need for SliverStickyHeader, Column with dividers is sufficient"
  - "Waiting For uses stateful sorting with enum-based column tracking rather than DataTable widget for lighter weight and more control"
  - "Follow Up action creates inbox task with pattern 'Follow up with [person] about [title]' for re-processing through clarify"

patterns-established:
  - "Section provider pattern: @riverpod Stream<List<TaskModel>> for section-specific queries, plus @riverpod Stream<int> count provider for sidebar badges"
  - "Date group helper: _dateGroupLabel(DateTime) function computing relative group labels (Today, Yesterday, This Week, Last Week, Month Year)"
  - "Sortable table pattern: enum-based _SortColumn with ascending toggle, applied in stateful widget via _sortTasks helper"

requirements-completed: [TSK-07, ORG-08, ORG-09]

duration: 9min
completed: 2026-03-07
---

# Phase 2 Plan 06: Logbook, Someday/Maybe, and Waiting For Views Summary

**Three dedicated GTD section views: Logbook with date-grouped completed task archive and uncomplete-to-restore, Someday/Maybe with inline add and move-to-active, Waiting For with sortable person/date/name table and Resolve/Follow Up actions**

## Performance

- **Duration:** 9 min
- **Started:** 2026-03-07T13:48:02Z
- **Completed:** 2026-03-07T13:57:35Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments
- Logbook page with date-grouped completed tasks (Today, Yesterday, This Week, Last Week, monthly headers) and one-click uncomplete-to-restore
- Someday/Maybe page with task list, notes preview, creation dates, Move to Active action, and inline quick-add that creates tasks with status='someday'
- Waiting For page with sortable table layout (Task Name, Person, Delegated Date, Due Date columns), Resolve action (completes task → Logbook), and Follow Up action (creates inbox task)
- Section stream providers and count providers wired to sidebar badges for Someday and Waiting For counts
- Sidebar updated with Waiting For entry (index 5) between Someday and Logbook
- All three pages routed from sidebar navigation via go_router StatefulShellBranch

## Task Commits

Each task was committed atomically:

1. **Task 1: Create section providers and Logbook page with date-grouped completed tasks** - `f8be836` (feat)
2. **Task 2: Build Someday/Maybe and Waiting For dedicated views** - `80a9c8c` (feat)

## Files Created/Modified
- `lib/features/tasks/presentation/providers/section_providers.dart` — Stream providers for completed, someday, and waiting-for tasks + count providers
- `lib/features/tasks/presentation/pages/logbook_page.dart` — Date-grouped completed tasks archive with uncomplete-to-restore
- `lib/features/tasks/presentation/pages/someday_page.dart` — Someday/Maybe view with move-to-active and inline add
- `lib/features/tasks/presentation/pages/waiting_for_page.dart` — Sortable table view with person column, Resolve, Follow Up
- `lib/core/routing/app_router.dart` — Routes for /logbook, /someday, /waiting-for pointing to dedicated pages
- `lib/features/shell/presentation/pages/shell_page.dart` — Wired somedayCount and waitingForCount providers to sidebar
- `lib/features/shell/presentation/widgets/sidebar.dart` — Added Waiting For entry at index 5 with count badge

## Decisions Made
- **Sidebar index 5 for Waiting For:** Inserted between Someday (4) and Logbook (6) since Waiting For is an active tracking view (like Someday) rather than a completed archive (like Logbook). Projects shifted to 7, Areas to 8.
- **Column layout over DataTable for Waiting For:** Custom Row-based layout with stateful sort gives more control over styling and behavior than Flutter's DataTable widget, which is heavier and less customizable.
- **Follow Up creates inbox task:** Rather than a complex follow-up tracking system, the Follow Up action simply creates a new inbox task that goes through normal GTD clarify workflow.
- **Logbook Column layout over SliverStickyHeader:** Simple Column with dividers is sufficient for date grouping since the list is already ordered by completedAt DESC from the DAO query.

## Deviations from Plan

None — plan executed exactly as written.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- All three dedicated GTD section views complete and functional
- Section providers and count providers ready for any view that needs section task streams
- Sidebar navigation fully wired with badge counts for Someday and Waiting For
- Ready for Plan 02-07 (drag-and-drop reordering, project detail page, area dashboard)

---
*Phase: 02-gtd-pipeline*
*Completed: 2026-03-07*
