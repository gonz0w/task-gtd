---
phase: 15-ux-polish
plan: 01
subsystem: ui
tags: [undo, multi-select, keyboard-shortcuts, riverpod, flutter]

# Dependency graph
requires:
  - phase: 05-polish-platform-hardening
    provides: UndoAction base class and UndoService stack
provides:
  - BatchUndoAction for wrapping multiple undo actions into one stack entry
  - SelectedTaskIds Riverpod provider for multi-select state
  - SelectionAnchor provider for Shift+click range selection
  - duplicateTask in TaskRepository and TaskMutations
  - KeyboardShortcutsPanel sidebar widget with 4 categories
affects: [15-ux-polish]

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "BatchUndoAction wraps N UndoActions into single stack entry with reverse-order undo"
    - "Selection state as Set<String> in Riverpod notifier — toggle/range/all/clear API"
    - "Keyboard shortcuts panel replaces detail panel via state flag toggle"

key-files:
  created:
    - lib/features/tasks/presentation/providers/selection_provider.dart
    - lib/features/shell/presentation/widgets/keyboard_shortcuts_panel.dart
  modified:
    - lib/core/undo/undo_action.dart
    - lib/features/tasks/data/task_repository.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart
    - lib/features/shell/presentation/pages/shell_page.dart

key-decisions:
  - "duplicateTask uses stream-first pattern (watchTaskById.first) matching completeRecurringTask approach"
  - "Shortcuts panel replaces detail panel (not overlay) — consistent with CONTEXT.md sidebar pattern"
  - "'?' key detected via LogicalKeyboardKey.question + Shift+slash fallback for US keyboard layout"
  - "Ctrl+/ now toggles sidebar panel instead of showing old dialog"

patterns-established:
  - "BatchUndoAction pattern: wrap List<UndoAction> for batch ops"
  - "Selection state pattern: Set<String> with anchor index for range selection"

requirements-completed: [UXP-04]

# Metrics
duration: 6min
completed: 2026-03-09
---

# Phase 15 Plan 01: Foundation Infrastructure Summary

**BatchUndoAction for batch operations, multi-select providers, task duplication, and keyboard shortcuts panel replacing detail panel on '?' key**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-09T00:39:04Z
- **Completed:** 2026-03-09T00:45:20Z
- **Tasks:** 2
- **Files modified:** 8

## Accomplishments
- BatchUndoAction class wraps multiple UndoActions into a single undo stack entry with reverse-order execution
- SelectedTaskIds and SelectionAnchor Riverpod providers for multi-select state with toggle/addRange/selectAll/clear API
- duplicateTask creates a full field-copy of any task with new UUIDv7 and "(copy)" title suffix
- KeyboardShortcutsPanel sidebar widget with 4 categories: Navigation, Task Actions, View Switching, Focus Mode
- '?' key and Ctrl+/ both toggle the shortcuts panel, Escape and navigation close it

## Task Commits

Each task was committed atomically:

1. **Task 1: BatchUndoAction, selection provider, and duplicate task** - `7f4f034` (feat)
2. **Task 2: Keyboard shortcuts reference panel (UXP-04)** - `438b47b` (feat)

## Files Created/Modified
- `lib/core/undo/undo_action.dart` - Added BatchUndoAction class
- `lib/features/tasks/presentation/providers/selection_provider.dart` - NEW: SelectedTaskIds and SelectionAnchor providers
- `lib/features/tasks/presentation/providers/selection_provider.g.dart` - Generated Riverpod code
- `lib/features/tasks/data/task_repository.dart` - Added duplicateTask method
- `lib/features/tasks/presentation/providers/task_list_provider.dart` - Added duplicateTask pass-through in TaskMutations
- `lib/features/tasks/presentation/providers/task_list_provider.g.dart` - Regenerated
- `lib/features/shell/presentation/widgets/keyboard_shortcuts_panel.dart` - NEW: Sidebar shortcuts panel widget
- `lib/features/shell/presentation/pages/shell_page.dart` - Wired '?' key, Ctrl+/ toggle, and panel rendering

## Decisions Made
- duplicateTask uses stream-first pattern (watchTaskById.first) matching existing completeRecurringTask approach — no new getTaskById method needed
- Shortcuts panel replaces detail panel (not overlay) — consistent with CONTEXT.md sidebar pattern
- '?' key detected via LogicalKeyboardKey.question + Shift+slash fallback for US keyboard layout
- Ctrl+/ now toggles sidebar panel instead of showing old ShortcutCheatSheet dialog
- Recurrence intentionally NOT copied in duplicate — duplicated tasks are one-off copies

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed duplicateTask to use correct CRDT metadata fields**
- **Found during:** Task 1 (duplicateTask implementation)
- **Issue:** Plan used `meta.hlcTimestamp` and `meta.deviceId` which don't exist — CrdtMetadata.stamp returns `({String hlc, String nodeId, String modified})`
- **Fix:** Used correct field names `meta.hlc`, `meta.nodeId`, `meta.modified` and `TasksCompanion.insert` named constructor matching existing patterns
- **Files modified:** lib/features/tasks/data/task_repository.dart
- **Verification:** dart analyze passes with no errors
- **Committed in:** 7f4f034 (Task 1 commit)

**2. [Rule 1 - Bug] Fixed duplicateTask to use stream-first pattern instead of non-existent getTaskById**
- **Found during:** Task 1 (duplicateTask implementation)
- **Issue:** Plan used `_taskDao.getTaskById()` which doesn't exist in TaskDao — only `watchTaskById()` stream is available
- **Fix:** Used `watchTaskById(sourceTaskId).first` matching existing completeRecurringTask pattern
- **Files modified:** lib/features/tasks/data/task_repository.dart
- **Verification:** Matches existing code pattern, dart analyze clean
- **Committed in:** 7f4f034 (Task 1 commit)

---

**Total deviations:** 2 auto-fixed (2 bugs — plan code used wrong API names/field names)
**Impact on plan:** Both fixes were necessary for compilation. No scope creep.

## Review Findings

Review skipped — autonomous plan execution.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- BatchUndoAction ready for Plan 03's batch delete/complete/move operations
- SelectedTaskIds and SelectionAnchor ready for Plan 03's multi-select wiring in TaskRow
- duplicateTask ready for Plan 02's right-click context menu
- Keyboard shortcuts panel complete (UXP-04) — no further work needed

---
*Phase: 15-ux-polish*
*Completed: 2026-03-09*
