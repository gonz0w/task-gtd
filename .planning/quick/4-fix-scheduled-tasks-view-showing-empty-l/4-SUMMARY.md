---
phase: quick-04
plan: 01
subsystem: database, ui
tags: [drift, dao, riverpod, date-filtering, gtd-views]

# Dependency graph
requires:
  - phase: 01-foundation-data-model
    provides: TaskDao, TaskRepository, task_list_provider patterns
provides:
  - watchTodayTasks DAO method for date-based today filtering
  - watchUpcomingTasks DAO method for future due-date filtering
  - Repository and provider routing for today/upcoming sections
affects: [task-list-views, sidebar-navigation, weekly-review]

# Tech tracking
tech-stack:
  added: []
  patterns: [date-boundary DAO queries with start-of-day/start-of-tomorrow range]

key-files:
  created: []
  modified:
    - lib/core/database/daos/task_dao.dart
    - lib/features/tasks/data/task_repository.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart

key-decisions:
  - "Today/Upcoming views use date-based DAO queries, not status-based filtering — sections are virtual date ranges, not task statuses"

patterns-established:
  - "Date-range DAO pattern: compute startOfToday/startOfTomorrow boundaries, filter dueDate within range"

requirements-completed: [QUICK-04]

# Metrics
duration: 1min
completed: 2026-03-08
---

# Quick Task 4: Fix Scheduled Tasks View Summary

**Date-based DAO queries for Today (dueDate=today) and Upcoming (dueDate>today) views, routed via switch in taskList provider**

## Performance

- **Duration:** 1 min
- **Started:** 2026-03-08T02:51:49Z
- **Completed:** 2026-03-08T02:53:06Z
- **Tasks:** 2
- **Files modified:** 3

## Accomplishments
- Added `watchTodayTasks()` DAO method filtering by dueDate within today's date range
- Added `watchUpcomingTasks()` DAO method filtering by dueDate after today (future only)
- Wired repository with `watchTodayTasks()` and `watchUpcomingTasks()` delegation methods
- Updated `taskList` provider to route 'today' and 'upcoming' sections to dedicated date-based queries instead of status-based filtering

## Task Commits

Each task was committed atomically:

1. **Task 1: Add date-based DAO query methods for Today and Upcoming** - `1061783` (feat)
2. **Task 2: Wire repository and provider to route today/upcoming** - `0f872bf` (feat)

## Files Created/Modified
- `lib/core/database/daos/task_dao.dart` - Added watchTodayTasks() and watchUpcomingTasks() with date boundary filtering, left outer join on subtasks, defer-date exclusion
- `lib/features/tasks/data/task_repository.dart` - Added watchTodayTasks() and watchUpcomingTasks() repository methods delegating to DAO
- `lib/features/tasks/presentation/providers/task_list_provider.dart` - Switch routing for 'today' and 'upcoming' sections to dedicated repo methods

## Decisions Made
- Today/Upcoming are date-based virtual views, not GTD statuses — tasks with any status can appear in Today/Upcoming based on their dueDate

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Today and Upcoming views now correctly show tasks based on due dates
- All existing status-based section views (inbox, someday, waiting_for, next_action) unaffected

---
## Self-Check: PASSED

All files exist, all commits verified, all must_have artifacts confirmed.

---
*Phase: quick-04*
*Completed: 2026-03-08*
