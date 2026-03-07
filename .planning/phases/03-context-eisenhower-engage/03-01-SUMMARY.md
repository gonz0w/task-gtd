# Plan 03-01 Summary

**Plan:** Eisenhower data layer + assignment UI
**Status:** complete
**Duration:** 6 min

## What was done

- Created `Eisenhower` enum at `lib/features/engage/domain/eisenhower.dart` with four quadrants (doFirst, schedule, delegate, drop), each with GTD-friendly labels, Material icons, warm subtle colors, DB string values, and sort priority
- Added `fromString()` factory (defaults to Q2/schedule for null/unknown), `next` getter for cycling, and `dbValue` for DB persistence
- Added `eisenhowerQuadrant` column to Tasks table (nullable, default 'q2') in `tasks_table.dart`
- Bumped schema version 3→4 with migration block `if (from < 4)` in `database.dart`
- Added `eisenhowerQuadrant` field (`@Default('q2')`) to Freezed `TaskModel`
- Added `watchNextActionTasks()` to `TaskDao` — returns next_action tasks sorted by Eisenhower quadrant then due date
- Updated `watchTasksByContext()` in `TaskDao` to sort by `eisenhowerQuadrant` ASC then `sortOrder` ASC
- Extracted `_mapRowsToTaskWithSubtaskCounts` shared helper method in `TaskDao`
- Mapped `eisenhowerQuadrant` in `TaskRepository` `_toModel`, `_toModelFromTask`, and `updateTask` companion
- Added `watchNextActionTasks()` delegation in `TaskRepository`
- Added `updateEisenhowerQuadrant()` method to `TaskDetailMutations`
- Added Eisenhower dropdown picker section in task detail panel between Repeat and Notes, showing all four quadrants with colored icons and labels
- Added inline Eisenhower icon to task row trailing section — cycles quadrants on click, shows tooltip on hover, uses 16px subtle colored icon

## Key decisions

- Eisenhower icon colors use warm tones matching the Wunderlist aesthetic: coral (q1), blue (q2, matches primary), amber/gold (q3), muted gray (q4)
- New tasks default to Q2 (Schedule) via DB column default — no capture provider changes needed
- `watchTasksByContext` now sorts by Eisenhower quadrant before sortOrder (progressive disclosure through sort order, not visible matrix)
- `watchNextActionTasks` sorts by eisenhowerQuadrant ASC then dueDate ASC (nulls last naturally in SQLite)
- Inline icon placed before recurrence indicator in task row trailing section for consistent reading order

## Files modified

- `lib/features/engage/domain/eisenhower.dart` (created) — Eisenhower enum with labels, icons, colors, sort priority
- `lib/core/database/tables/tasks_table.dart` — eisenhowerQuadrant column
- `lib/core/database/database.dart` — schema v4 migration
- `lib/core/database/database.g.dart` — regenerated Drift code
- `lib/core/database/daos/task_dao.dart` — watchNextActionTasks, updated watchTasksByContext, extracted helper
- `lib/core/database/daos/task_dao.g.dart` — regenerated DAO code
- `lib/features/tasks/domain/task_model.dart` — eisenhowerQuadrant field
- `lib/features/tasks/domain/task_model.freezed.dart` — regenerated Freezed code
- `lib/features/tasks/data/task_repository.dart` — eisenhowerQuadrant mapping, watchNextActionTasks
- `lib/features/tasks/data/task_repository.g.dart` — regenerated provider code
- `lib/features/tasks/presentation/providers/task_detail_provider.dart` — updateEisenhowerQuadrant
- `lib/features/tasks/presentation/providers/task_detail_provider.g.dart` — regenerated provider code
- `lib/features/tasks/presentation/widgets/task_detail_panel.dart` — Eisenhower dropdown picker
- `lib/features/tasks/presentation/widgets/task_row.dart` — inline Eisenhower icon

## Verification

- `dart run build_runner build --delete-conflicting-outputs` — passed (160 outputs written)
- `dart analyze` — 26 info-level issues (all pre-existing), no errors, no warnings
- `flutter test` — 30/30 tests pass; 1 pre-existing smoke test failure (unrelated `widget_test.dart` looking for "TaskGTD" text)

## Commits

- `adf98e4`: feat(03-01): Eisenhower enum + schema v4 migration + domain model updates
- `bb7f829`: feat(03-01): Eisenhower assignment UI — detail panel dropdown + task row inline icon
