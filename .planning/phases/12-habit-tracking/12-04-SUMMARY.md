---
phase: 12-habit-tracking
plan: 04
subsystem: habits, ui, tasks
tags: [flutter, riverpod, bidirectional-sync, dashboard-widget, review-integration, streak]

# Dependency graph
requires:
  - phase: 12-habit-tracking
    provides: Habit data layer (tables, models, StreakEngine, repository, providers)
  - phase: 12-habit-tracking
    provides: Habit list page with completion UI and snackbar undo
  - phase: 12-habit-tracking
    provides: Habit detail page with heatmap, stats, and milestone badges
provides:
  - Bidirectional task-habit completion bridge (habit→task and task→habit)
  - HabitDashboardWidget with progress ring for review dashboard
  - HabitReviewWidget with weekly completion grid and streak health summary
  - Cross-completion snackbar notifications
  - Backfill validation (3-day limit) without task sync
  - LinkedTaskId auto-update after completeRecurringTask (new UUID)
affects: [12-habit-tracking, review]

# Tech tracking
tech-stack:
  added: []
  patterns: [bidirectional-completion-bridge, cross-completion-toast, backfill-validation]

key-files:
  created:
    - lib/features/habits/presentation/widgets/habit_dashboard_widget.dart
    - lib/features/habits/presentation/widgets/habit_review_widget.dart
  modified:
    - lib/features/habits/presentation/providers/habit_providers.dart
    - lib/features/habits/data/habit_repository.dart
    - lib/core/database/daos/habit_dao.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart
    - lib/features/review/presentation/pages/review_dashboard_page.dart
    - lib/features/review/presentation/widgets/review_next_actions_step.dart

key-decisions:
  - "Undo only reverses habit completion — does NOT auto-undo recurring task side (completeRecurringTask already created new instance)"
  - "Backfill completions do NOT trigger bidirectional task sync — only today triggers cross-completion"
  - "Task→habit bridge uses unawaited() fire-and-forget pattern to not block task completion UX"
  - "HabitReviewWidget embedded within Next Actions wizard step as collapsible ExpansionTile — avoids changing step count/keyboard nav"
  - "HabitDashboardWidget shows at-risk count via lightweight heuristic (created > 1 day ago, not done today)"

patterns-established:
  - "Cross-completion snackbar: info-only (no undo action), 2s duration, uses rootScaffoldMessengerKey"
  - "Bidirectional bridge: provider-level coordination, not repository coupling (avoids circular deps)"
  - "LinkedTaskId auto-update: after completeRecurringTask returns new ID, habit's linkedTaskId is updated"

requirements-completed: [HAB-01, HAB-02, HAB-04, HAB-06]

# Metrics
duration: 6min
completed: 2026-03-08
---

# Phase 12 Plan 04: Bidirectional Bridge, Dashboard & Review Widgets Summary

**Bidirectional task-habit completion bridge with linkedTaskId auto-update, progress ring dashboard widget, and weekly review widget with completion grid and streak health — integrated into review dashboard and wizard**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-08T20:08:57Z
- **Completed:** 2026-03-08T20:15:47Z
- **Tasks:** 2
- **Files modified:** 10 (2 created + 8 modified, including codegen)

## Accomplishments
- Bidirectional completion bridge: completing a habit auto-completes linked recurring task (and updates linkedTaskId to new instance), completing a task auto-marks linked habit as done
- HabitDashboardWidget with circular progress ring, expandable habit list, at-risk streak nudges, tap-to-navigate to /habits
- HabitReviewWidget with 7-day completion grid (Mon-Sun cells) and streak health summary (growing/broken/at-risk/new indicators)
- Cross-completion shows info-only snackbar toast via rootScaffoldMessengerKey
- Backfill validation (3-day limit) without triggering task sync

## Task Commits

Each task was committed atomically:

1. **Task 1: Implement bidirectional task-habit completion bridge** - `41d89ad` (feat)
2. **Task 2: Create dashboard widget and weekly review widget, integrate into existing pages** - `17a4b42` (feat)

## Files Created/Modified
- `lib/features/habits/presentation/widgets/habit_dashboard_widget.dart` - Dashboard progress ring widget with expandable habit list and at-risk nudges
- `lib/features/habits/presentation/widgets/habit_review_widget.dart` - Weekly review widget with 7-day completion grid and streak health summary
- `lib/features/habits/presentation/providers/habit_providers.dart` - Bidirectional bridge: completeForToday, checkAndCompleteLinkedHabit, backfill validation, cross-completion toast
- `lib/features/habits/data/habit_repository.dart` - Added findHabitByLinkedTaskId for task→habit direction
- `lib/core/database/daos/habit_dao.dart` - Added findHabitByLinkedTaskId query
- `lib/features/tasks/presentation/providers/task_list_provider.dart` - Calls checkAndCompleteLinkedHabit after task completion
- `lib/features/review/presentation/pages/review_dashboard_page.dart` - Integrated HabitDashboardWidget after stale projects
- `lib/features/review/presentation/widgets/review_next_actions_step.dart` - Embedded HabitReviewWidget as collapsible section in wizard

## Decisions Made
- Undo only reverses habit completion — recurring task side not auto-undone (documented limitation, too complex with new UUID generation)
- Backfill does NOT trigger bidirectional task completion — only today's completions sync with tasks
- Task→habit bridge uses `unawaited()` fire-and-forget to not block task completion UX
- Dashboard widget uses lightweight at-risk heuristic (habit created > 1 day ago, not done today) instead of full streak computation
- HabitReviewWidget embedded in existing Next Actions step as collapsible ExpansionTile — avoids changing wizard step count or keyboard navigation indices

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Phase 12 (Habit Tracking) is now complete — all 4 plans delivered
- Habits are fully integrated into the GTD workflow: dedicated page, detail page with heatmap, bidirectional task linking, dashboard overview, and weekly review summary
- Ready for Phase 13 (next milestone phase)

---
*Phase: 12-habit-tracking*
*Completed: 2026-03-08*
