---
phase: 13-focus-mode
plan: 03
subsystem: focus
tags: [go-router, shell, wakelock, navigation-guard, task-row, context-menu]

# Dependency graph
requires:
  - phase: 13-focus-mode
    provides: FocusSession notifier, isSessionActiveProvider, focusSuggestions, suggestTasks, defaultEnergyForTimeOfDay
provides:
  - /focus route as StatefulShellBranch index 16
  - Focus toolbar button in shell header
  - Navigation guard dialog for active session protection
  - "Focus on this" hover icon on task rows (bypasses wizard)
  - "Focus on this" context menu item on task rows
  - wakelock_plus integration (enable/disable lifecycle)
  - Sidebar auto-collapse during focus sessions
affects: [13-focus-mode]

# Tech tracking
tech-stack:
  added: [wakelock_plus]
  patterns:
    - "Navigation guard: ref.read(isSessionActiveProvider) check before goBranch, confirmation dialog"
    - "Hover-reveal icon pattern: MouseRegion + _isHovered state + conditional rendering in trailing Row"
    - "Wizard bypass: direct focusSessionProvider.notifier.start() with task metadata"

key-files:
  created:
    - lib/features/focus/presentation/pages/focus_session_page.dart
  modified:
    - pubspec.yaml
    - lib/core/routing/app_router.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/tasks/presentation/widgets/task_row.dart

key-decisions:
  - "wakelock_plus ^1.4.0 (not ^4.2.0 as plan specified — v4.x not published yet)"
  - "Stub FocusSessionPage created for router compilation — 13-02 will replace with full implementation"
  - "Focus toolbar button placed in Row alongside SearchBarWidget (not inside it)"

patterns-established:
  - "Navigation guard pattern: check provider state before goBranch, show dialog, end session silently on confirm"
  - "Wizard bypass: 'Focus on this' calls start() directly with task metadata, context.go('/focus')"

requirements-completed: [FOC-04, FOC-05]

# Metrics
duration: 10min
completed: 2026-03-08
---

# Phase 13 Plan 03: Shell Integration & Entry Points Summary

**Focus mode routed at /focus (branch 16) with toolbar button, "Focus on this" hover+context-menu on task rows, navigation guard dialog, wakelock_plus screen-awake, and sidebar auto-collapse**

## Performance

- **Duration:** 10 min
- **Started:** 2026-03-08T21:36:10Z
- **Completed:** 2026-03-08T21:46:28Z
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments
- Focus mode accessible as /focus route (branch 16) with FadeThroughPage transition
- Shell toolbar shows Focus button (center_focus_strong icon) on all pages
- "Focus on this" hover icon on task rows auto-starts session with task's duration/energy, bypassing wizard
- "Focus on this" also available in right-click context menu
- Navigation guard prevents accidental session loss — confirmation dialog on navigation away
- wakelock_plus added for screen-awake during sessions
- Sidebar auto-collapses when focus session becomes active

## Task Commits

Each task was committed atomically:

1. **Task 1: Add wakelock_plus, focus route, shell integration** - `e551857` (feat)
2. **Task 2: "Focus on this" entry point on task rows and context menu** - `1f64a36` (feat)

## Files Created/Modified
- `lib/features/focus/presentation/pages/focus_session_page.dart` - Stub page for router (13-02 will replace)
- `pubspec.yaml` - Added wakelock_plus ^1.4.0 dependency
- `lib/core/routing/app_router.dart` - Focus branch 16 at /focus route
- `lib/features/shell/presentation/pages/shell_page.dart` - Toolbar Focus button, navigation guard, sidebar auto-collapse
- `lib/features/shell/presentation/widgets/sidebar.dart` - Updated doc comment noting Focus (index 16) hidden
- `lib/features/tasks/presentation/widgets/task_row.dart` - Hover focus icon + context menu "Focus on this"

## Decisions Made
- Used wakelock_plus ^1.4.0 instead of plan's ^4.2.0 — version 4.x doesn't exist in pub.dev yet
- Created stub FocusSessionPage (Rule 3 - blocking) so router compiles before 13-02 completes
- Placed Focus toolbar button in a Row with SearchBarWidget rather than inside the search widget

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Created stub FocusSessionPage for router compilation**
- **Found during:** Task 1 (Route registration)
- **Issue:** app_router.dart references FocusSessionPage but 13-02 (which creates it) hasn't been fully executed yet
- **Fix:** Created minimal stub page at lib/features/focus/presentation/pages/focus_session_page.dart
- **Files modified:** lib/features/focus/presentation/pages/focus_session_page.dart
- **Verification:** Build succeeds, route accessible
- **Committed in:** e551857 (Task 1 commit)

**2. [Rule 1 - Bug] Fixed wakelock_plus version constraint**
- **Found during:** Task 1 (flutter pub get)
- **Issue:** Plan specified ^4.2.0 but that version doesn't exist — pub get fails
- **Fix:** Changed to ^1.4.0 (latest published version)
- **Files modified:** pubspec.yaml
- **Verification:** flutter pub get succeeds
- **Committed in:** e551857 (Task 1 commit)

---

**Total deviations:** 2 auto-fixed (1 blocking, 1 bug)
**Impact on plan:** Both fixes essential for compilation. No scope creep.

## Review Findings

Review skipped — autonomous plan, review context not required.

## Issues Encountered

None

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness
- Focus mode fully wired into app shell — accessible from toolbar and task rows
- 13-02 needs to complete (full FocusSessionPage with wizard, timer, task view)
- Navigation guard and sidebar collapse ready for active sessions
- wakelock lifecycle hooked into navigation-away guard (enable/disable also needed in session page)

---
*Phase: 13-focus-mode*
*Completed: 2026-03-08*
