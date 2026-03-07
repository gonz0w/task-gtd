---
phase: quick-fix-02
plan: 01
subsystem: ui
tags: [fab, snackbar, undo, date-picker, inline-panel, flutter]

# Dependency graph
requires:
  - phase: quick-fix-01
    provides: Theme-aware colors, _isEditingText guard, sidebar fixes
provides:
  - FAB-free shell — keyboard-only quick capture
  - Compact undo toast positioned above InlineAddTask
  - Inline expandable date picker with quick-pick chips and calendar grid
affects: []

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "AnimatedSize + AnimatedRotation expand/collapse for inline date picker (same as recurrence)"
    - "Quick-pick chip row for common date shortcuts"
    - "SnackBarThemeData at theme level for consistent toast styling"
    - "Snackbar margin.bottom: 64 to clear InlineAddTask bar"

key-files:
  created:
    - .planning/quick/2-remove-fab-fix-snackbar-inline-datepicker/2-PLAN.md
    - .planning/quick/2-remove-fab-fix-snackbar-inline-datepicker/2-SUMMARY.md
  modified:
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/core/providers/undo_providers.dart
    - lib/core/theme/app_theme.dart
    - lib/features/tasks/presentation/widgets/task_detail_panel.dart

key-decisions:
  - "FAB removed entirely — keyboard shortcuts are the primary affordance for power users"
  - "Snackbar duration reduced from 5s to 3s — enough time to notice + click Undo"
  - "Snackbar left margin 280px to align with content area (right of sidebar)"
  - "Inline date picker auto-collapses on date selection for fast flow"
  - "Quick-pick chips: Today, Tomorrow, Next Week (next Monday), In 3 days"
  - "Calendar grid uses compact 30px row height to fit in 400px panel"

patterns-established:
  - "_DateSection: reusable expandable date section with inline picker for detail panel"
  - "SnackBarThemeData: warm background, rounded shape, 13px text in both light/dark themes"

requirements-completed: []

# Metrics
duration: 8min
completed: 2026-03-07
---

# Quick Fix 02: Remove FAB, Fix Snackbar, Inline Date Picker Summary

**Removed quick capture FAB, redesigned undo snackbar as compact auto-dismissing toast, replaced modal date picker with inline slide-in panel**

## Performance

- **Duration:** 8 min
- **Tasks:** 3
- **Files modified:** 4

## Accomplishments
- Quick capture FAB (floating + button) removed — Ctrl+N / Ctrl+Shift+N remain as keyboard shortcuts
- Undo snackbar redesigned: compact 13px text, rounded shape, 3s auto-dismiss, positioned above InlineAddTask (64px bottom margin)
- SnackBarThemeData added to both light and dark themes for consistent warm aesthetic
- Due date and defer date now use inline expandable panels instead of modal showDatePicker
- Inline picker includes quick-pick chips (Today, Tomorrow, Next Week, In 3 days) and compact calendar month grid
- Calendar supports month navigation, highlights today and selected date, dims past dates

## Task Commits

Each task was committed atomically:

1. **Task 1: Remove quick capture FAB** - `a19c5b6` (fix)
2. **Task 2: Redesign undo snackbar** - `a885880` (fix)
3. **Task 3: Inline date picker panels** - `0d50460` (feat)

## Files Created/Modified
- `lib/features/shell/presentation/pages/shell_page.dart` - Removed floatingActionButton block, kept keyboard shortcut comment
- `lib/core/providers/undo_providers.dart` - Compact snackbar: 3s duration, 64px bottom margin, rounded shape, AppColors.primaryLight action text
- `lib/core/theme/app_theme.dart` - Added SnackBarThemeData to both light (textPrimary bg) and dark (warm gray bg) themes
- `lib/features/tasks/presentation/widgets/task_detail_panel.dart` - Replaced _DateField with _DateSection (expand/collapse), added _InlineDatePicker with quick chips + calendar grid, added _QuickChip widget, removed _pickDate method

## Decisions Made
- FAB removed entirely (not hidden) — keyboard-only capture matches power-user desktop workflow
- Snackbar margin left: 280px positions it in the content area, not overlapping sidebar
- Calendar uses Monday-start week (Mo-Su headers), 30px row height for compactness
- Quick-pick "Next Week" resolves to next Monday, not +7 days

## Deviations from Plan

None.

## Issues Encountered

None.

## User Setup Required

None.

## Self-Check: PASSED

All 4 modified files verified. All 3 task commits verified in git log. SUMMARY.md exists.

---
*Phase: quick-fix-02*
*Completed: 2026-03-07*
