---
phase: quick-fix-01
plan: 01
subsystem: ui
tags: [dark-mode, theme, dropdown, sidebar, keyboard-shortcuts, flutter]

# Dependency graph
requires:
  - phase: 05-polish-platform-hardening
    provides: Theme infrastructure (flex_color_scheme), sidebar, shell_page keyboard shortcuts
provides:
  - Dark mode dropdown/popup readability via theme-level overrides
  - Theme-aware colors across sidebar, detail panel, task list
  - Safe keyboard shortcuts that don't intercept text editing
  - Modern styled InlineAddTask with rounded container
  - Accurate inbox-only count provider for sidebar badge
affects: []

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "AppColors.isDark(context) ternary for theme-aware widget colors"
    - "_isEditingText() guard pattern for keyboard shortcuts vs text fields"
    - "Dedicated count providers per sidebar section (inboxCountProvider)"

key-files:
  created: []
  modified:
    - lib/core/theme/app_theme.dart
    - lib/core/database/daos/task_dao.dart
    - lib/features/tasks/data/task_repository.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart
    - lib/features/tasks/presentation/widgets/task_detail_panel.dart
    - lib/features/tasks/presentation/widgets/inline_add_task.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/shell/presentation/widgets/sidebar_item.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/tasks/presentation/pages/task_list_page.dart

key-decisions:
  - "dropdownMenuTheme + popupMenuTheme at dark theme level for global coverage"
  - "Removed KeyboardListener wrapper from InlineAddTask — onSubmitted already handles Enter"
  - "_isEditingText() checks EditableText ancestry to guard destructive shortcuts"
  - "Separate watchInboxCount DAO method with status='inbox' filter for accurate badge"

patterns-established:
  - "isDark ternary: Use AppColors.isDark(context) ? dark : light for widget-level color"
  - "Text field guard: Check _isEditingText() before firing destructive keyboard shortcuts"

requirements-completed: []

# Metrics
duration: 6min
completed: 2026-03-07
---

# Quick Fix 01: Dark Mode Dropdown Readability & Input Fixes Summary

**Theme-aware dark mode colors across dropdowns/sidebar/panels, backspace-safe keyboard shortcuts, modern InlineAddTask styling, and accurate inbox-only sidebar count**

## Performance

- **Duration:** 6 min
- **Started:** 2026-03-07T18:19:03Z
- **Completed:** 2026-03-07T18:25:28Z
- **Tasks:** 3
- **Files modified:** 10

## Accomplishments
- All dropdowns (Eisenhower, settings, popups) display readable light text on dark backgrounds in dark mode
- Sidebar, detail panel, task list headers, and dividers all use theme-aware colors
- Backspace, Delete, and 'M' keys work normally in text fields without triggering task deletion/move
- InlineAddTask restyled with rounded container, surfaceContainerLow background, no border stroke
- Sidebar Inbox badge accurately counts only inbox-status tasks, not all active tasks

## Task Commits

Each task was committed atomically:

1. **Task 1: Fix dark mode dropdown/popup readability and theme-aware styling** - `b09e968` (fix)
2. **Task 2: Fix InlineAddTask backspace issue and restyle with elegant modern input** - `c440131` (fix)
3. **Task 3: Fix sidebar count accuracy — Inbox shows only inbox tasks** - `b5bfd7e` (fix)

## Files Created/Modified
- `lib/core/theme/app_theme.dart` - Added dropdownMenuTheme and popupMenuTheme to dark theme
- `lib/features/tasks/presentation/widgets/task_detail_panel.dart` - Theme-aware surface, divider, text colors; Eisenhower dropdown uses theme text
- `lib/features/shell/presentation/widgets/sidebar.dart` - sidebarBg(context), theme-aware hint/text colors in contexts header, area groups, collapse toggle, add project hint
- `lib/features/shell/presentation/widgets/sidebar_item.dart` - sidebarSel(context), theme-aware text, icon, and count badge colors
- `lib/features/tasks/presentation/pages/task_list_page.dart` - Theme-aware section header, proxy decorator surface, divider colors
- `lib/features/shell/presentation/pages/shell_page.dart` - _isEditingText() guard on backspace/delete/m shortcuts; divider theme-aware; inboxCountProvider
- `lib/features/tasks/presentation/widgets/inline_add_task.dart` - Removed KeyboardListener, modern rounded container, theme-aware text/hint colors
- `lib/core/database/daos/task_dao.dart` - Added watchInboxCount() with status='inbox' filter
- `lib/features/tasks/data/task_repository.dart` - Exposed watchInboxCount()
- `lib/features/tasks/presentation/providers/task_list_provider.dart` - Added inboxCountProvider (Riverpod codegen)

## Decisions Made
- Used theme-level dropdownMenuTheme/popupMenuTheme in dark getter for global dropdown coverage rather than per-widget fixes
- Removed KeyboardListener wrapper entirely — TextField.onSubmitted already handles Enter key, and the wrapper's separate FocusNode was causing key interception
- Added _isEditingText() helper checking EditableText widget ancestry to guard destructive shortcuts
- Created separate watchInboxCount() DAO method rather than parameterizing watchTaskCount() to keep queries simple and explicit

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- All four user-reported bugs resolved
- Dark mode fully usable across all UI surfaces
- Ready for Phase 5 Plan 4 or additional quick fixes

## Self-Check: PASSED

All 10 modified files verified present. All 3 task commits verified in git log. SUMMARY.md exists.

---
*Phase: quick-fix-01*
*Completed: 2026-03-07*
