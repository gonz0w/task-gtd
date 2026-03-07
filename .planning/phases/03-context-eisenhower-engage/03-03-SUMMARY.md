# Plan 03-03 Summary

**Plan:** Next Actions unified view + deferred reveal
**Status:** complete
**Duration:** 10 min

## What was done

- Added `watchNewlyAvailableTasks()` to `TaskDao` — returns tasks where deferDate is not null, deferDate <= now, deferDate > now - 24 hours (the "Became available today" set)
- Added `watchNewlyAvailableTasks()` delegation in `TaskRepository` mapping to `TaskModel`
- Added `nextActionTasksProvider` — reactive stream of all next-action tasks sorted by Eisenhower quadrant then due date
- Added `filteredNextActionTasksProvider(contextIds)` — filters next-action tasks by context IDs with OR logic; empty set returns all
- Added `newlyAvailableTasksProvider` — reactive stream of tasks that became available within last 24 hours
- Added `SelectedContextFilter` Riverpod state notifier holding `Set<String>` for multi-context filter with toggle/clear/selectAll methods
- Created `NewlyAvailableSection` widget — collapsible "Became available today" section with task count, AnimatedSize toggle, and warm coral "NEW" badge on each task
- Created `ContextFilterPopover` widget — IconButton opening AlertDialog with CheckboxListTile per context, active filter badge dot, "Clear all" button, status hint text
- Created `NextActionsPage` — unified Engage view with page header, ContextFilterPopover button, NewlyAvailableSection at top, four Eisenhower quadrant sections (Do First, Schedule, Delegate, Drop) with colored icons, count badges, and task rows showing project badge + @context metadata
- Replaced Anytime route (`/anytime`) with Next Actions route (`/next-actions`) at branch index 3
- Updated sidebar item at index 3 from "Anytime" (layers icon) to "Next Actions" (playlist_play icon)
- Within each quadrant section, tasks sorted by due date (soonest first, null due date at bottom)
- Empty state shows "No next actions" with guidance to process inbox via Clarify

## Key decisions

- Sidebar icon for Next Actions: `Icons.playlist_play_rounded` — conveys "action list" intent
- "NEW" badge uses warm coral color (0xFFD4816B) at 9px font, 15% opacity background — subtle but noticeable
- Context filter dialog uses AlertDialog with CheckboxListTile pattern (consistent with existing codebase patterns) rather than PopupMenuButton
- When filter is active, the filter icon switches to `filter_list_rounded` (filled) with primary color + badge dot for clear visual indicator
- Project metadata badge uses muted divider background pill; context shown as "@name" text — both at 10px below the task row
- Had to re-add engage providers to the shared file after 03-02 (running in parallel) overwrote the file — providers now coexist: contextTasks, contextTaskCount (from 03-02) + nextActionTasks, filteredNextActionTasks, newlyAvailableTasks, SelectedContextFilter (from 03-03)

## Files modified

- `lib/core/database/daos/task_dao.dart` — added watchNewlyAvailableTasks()
- `lib/core/database/daos/task_dao.g.dart` — regenerated
- `lib/features/tasks/data/task_repository.dart` — added watchNewlyAvailableTasks() delegation
- `lib/features/tasks/data/task_repository.g.dart` — regenerated
- `lib/features/engage/presentation/providers/engage_providers.dart` — added nextActionTasks, filteredNextActionTasks, newlyAvailableTasks, SelectedContextFilter
- `lib/features/engage/presentation/providers/engage_providers.g.dart` — regenerated
- `lib/features/engage/presentation/pages/next_actions_page.dart` (created) — unified Next Actions view
- `lib/features/engage/presentation/widgets/context_filter_popover.dart` (created) — multi-context filter popover
- `lib/features/engage/presentation/widgets/newly_available_section.dart` (created) — collapsible deferred reveal section
- `lib/core/routing/app_router.dart` — replaced Anytime branch with Next Actions
- `lib/core/routing/app_router.g.dart` — regenerated
- `lib/features/shell/presentation/widgets/sidebar.dart` — renamed Anytime to Next Actions with new icon

## Verification

- `dart run build_runner build --delete-conflicting-outputs` — passed (all outputs written)
- `dart analyze` — 28 info-level issues (all pre-existing), no errors, no warnings
- `flutter test` — 30/30 tests pass; 1 pre-existing smoke test failure (unrelated `widget_test.dart` looking for "TaskGTD" text)

## Commits

- `2f5fdf6`: feat(03-03): Next Actions providers + DAO query for newly available tasks
- `8c1ddd6`: feat(03-03): Next Actions page + context filter + newly available section
