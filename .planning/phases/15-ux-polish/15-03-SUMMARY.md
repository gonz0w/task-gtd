---
phase: 15-ux-polish
plan: 03
subsystem: ui
tags: [multi-select, batch-operations, undo, batch-action-bar, keyboard-shortcuts]

# Dependency graph
requires:
  - phase: 15-ux-polish
    provides: "Selection provider, context menu, inline edit (Plans 01-02)"
  - phase: 06-visual-foundation-component-warmth
    provides: "WarmthTheme extension for batch bar styling"
provides:
  - "BatchActionBar floating widget for batch task operations"
  - "Batch mutation methods (complete, delete, move, set priority/energy)"
  - "Ctrl/Cmd+click multi-select and Shift+click range select on TaskRow"
  - "Ctrl+A select all visible tasks, Escape clears selection"
  - "Batch-aware context menu with count labels"
  - "Selection clears on navigation change"
affects: []

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "BatchUndoAction wrapping for all multi-task mutations"
    - "AnimatedSlide for batch bar slide-up/down animation"
    - "HardwareKeyboard.instance for modifier key detection in InkWell onTap"
    - "isSelected parameter threaded from build() to _buildDismissibleRow()"

key-files:
  created:
    - "lib/features/tasks/presentation/widgets/batch_action_bar.dart"
  modified:
    - "lib/features/tasks/presentation/providers/task_list_provider.dart"
    - "lib/features/tasks/presentation/widgets/task_row.dart"
    - "lib/features/shell/presentation/pages/shell_page.dart"
    - "lib/features/tasks/presentation/pages/task_list_page.dart"
    - "lib/features/engage/presentation/pages/context_view_page.dart"
    - "lib/features/projects/presentation/pages/project_detail_page.dart"

key-decisions:
  - "visibleIndex/onRangeSelect are optional — Shift+click range works in list views with index, Ctrl+click works everywhere"
  - "Batch context menu shows simplified menu (Complete, Priority, Energy, Move, Delete) — hides complex submenus (Tags, Context, Due Date) not suitable for batch"
  - "Right-clicking unselected task clears selection (single-task menu), right-clicking selected task shows batch menu"
  - "Ctrl+A reads current section from navigation index and selects all tasks from that section's provider"

patterns-established:
  - "Batch bar positioned via Stack in ShellPage — floats above content"
  - "Selection clear on navigation via _onItemSelected callback"

requirements-completed: [UXP-03]

# Metrics
duration: 9min
completed: 2026-03-09
---

# Phase 15 Plan 03: Multi-Select & Batch Actions Summary

**Multi-select with Ctrl/Cmd+click toggle, Shift+click range, floating BatchActionBar, and BatchUndoAction for single-undo batch complete/delete/move/priority/energy**

## Performance

- **Duration:** 9 min
- **Started:** 2026-03-09T00:56:37Z
- **Completed:** 2026-03-09T01:06:12Z
- **Tasks:** 2
- **Files modified:** 7

## Accomplishments
- Batch mutation methods (batchCompleteTasks, batchDeleteTasks, batchSetPriority, batchSetEnergy, batchMoveTasks) in TaskMutations with BatchUndoAction wrapping
- Multi-select wired into TaskRow: Ctrl/Cmd+click toggles, Shift+click selects range, warm highlight background for selected rows
- Floating BatchActionBar widget with count label, Complete/Priority/Energy/Move/Delete buttons, close button, and slide animation
- Batch-aware context menu showing count labels ("Delete 5 tasks") with simplified batch menu
- Ctrl+A selects all visible tasks, Escape clears selection (priority over shortcuts panel and deselect)
- Selection clears automatically on sidebar navigation

## Task Commits

Each task was committed atomically:

1. **Task 1: Batch mutation methods and selection wiring in TaskRow** - `59ff536` (feat)
2. **Task 2: Batch action bar and navigation clear** - `848b878` (feat)

## Files Created/Modified
- `lib/features/tasks/presentation/widgets/batch_action_bar.dart` - NEW: Floating batch action bar widget with Complete, Priority, Energy, Move, Delete buttons
- `lib/features/tasks/presentation/providers/task_list_provider.dart` - Added 5 batch mutation methods to TaskMutations
- `lib/features/tasks/presentation/widgets/task_row.dart` - Multi-select tap handling, selection highlight, batch-aware context menu, visibleIndex/onRangeSelect params
- `lib/features/shell/presentation/pages/shell_page.dart` - Stack wrapper for BatchActionBar, Ctrl+A shortcut, Escape priority update, selection clear on nav
- `lib/features/tasks/presentation/pages/task_list_page.dart` - Pass visibleIndex and onRangeSelect to TaskRow
- `lib/features/engage/presentation/pages/context_view_page.dart` - Pass visibleIndex and onRangeSelect through _ContextTaskRow
- `lib/features/projects/presentation/pages/project_detail_page.dart` - Pass visibleIndex and onRangeSelect through _ProjectTaskRow

## Decisions Made
- visibleIndex and onRangeSelect are optional parameters — Shift+click range only works in views that pass an index (list builders), while Ctrl+click toggle works universally
- Batch context menu shows simplified set of actions: Complete, Set Priority, Set Energy, Move To, Delete — omits Tags/Context/Due Date submenus (too complex for batch)
- Right-clicking an unselected task replaces selection with just that task (per CONTEXT.md)
- Ctrl+A reads current section from navigation shell index to determine which task list to select all from

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed isSelected scope issue in TaskRow**
- **Found during:** Task 1 (Selection highlight)
- **Issue:** `isSelected` was declared in `build()` but used in `_buildDismissibleRow()` which is a separate method — Dart scope doesn't carry local variables into methods
- **Fix:** Added `isSelected` as a named parameter to `_buildDismissibleRow()` and passed it from both call sites
- **Files modified:** lib/features/tasks/presentation/widgets/task_row.dart
- **Verification:** dart analyze passes with no errors
- **Committed in:** 59ff536 (Task 1 commit)

**2. [Rule 1 - Bug] Fixed String? vs String type mismatch in batchSetPriority**
- **Found during:** Task 1 (Batch mutations)
- **Issue:** `eisenhowerQuadrant` field in copyWith expects `String` not `String?` — parameter was declared as nullable
- **Fix:** Changed parameter type from `String?` to `String`
- **Files modified:** lib/features/tasks/presentation/providers/task_list_provider.dart
- **Verification:** dart analyze passes with no errors
- **Committed in:** 59ff536 (Task 1 commit)

---

**Total deviations:** 2 auto-fixed (2 bugs)
**Impact on plan:** Both auto-fixes were necessary type/scope corrections. No scope creep.

## Review Findings

Review skipped — autonomous plan, findings not applicable.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Phase 15 (UX Polish) is now complete — all 3 plans executed
- Multi-select and batch operations ready for production use
- All batch operations backed by single BatchUndoAction for clean Ctrl+Z undo
- Ready for milestone completion verification

---
*Phase: 15-ux-polish*
*Completed: 2026-03-09*
