---
phase: 01-foundation-data-model
plan: 02
subsystem: ui, routing
tags: [go_router, StatefulShellRoute, sidebar, navigation, flutter, riverpod]

requires:
  - phase: 01-foundation-data-model/01
    provides: Flutter project scaffold, theme, database

provides:
  - go_router StatefulShellRoute.indexedStack with 8 GTD section branches
  - Full GTD sidebar with grouped sections (top/Projects/Areas)
  - Collapsible sidebar (260px → 64px icon-only rail)
  - ShellPage layout (sidebar | divider | content area)
  - TaskListPage placeholder for all GTD sections

affects: [01-03, 01-04, 01-05]

tech-stack:
  added: []
  patterns: [StatefulShellRoute.indexedStack for sidebar navigation, @riverpod GoRouter provider, AnimatedContainer sidebar collapse, feature-first shell/tasks module structure]

key-files:
  created:
    - lib/core/routing/app_router.dart
    - lib/core/routing/app_router.g.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/shell/presentation/widgets/sidebar_item.dart
    - lib/features/shell/presentation/widgets/sidebar_group.dart
    - lib/features/tasks/presentation/pages/task_list_page.dart
  modified:
    - lib/app.dart

key-decisions:
  - "Custom sidebar widget over NavigationRail — NavigationRail doesn't support grouped headers (top group, Projects, Areas) which is a locked decision"
  - "Riverpod @riverpod function provider for GoRouter — uses Ref parameter (riverpod_generator 4.x pattern, not legacy AppRouterRef)"

patterns-established:
  - "StatefulShellRoute.indexedStack: Each GTD section is a StatefulShellBranch preserving its navigation state"
  - "Shell layout pattern: ShellPage wraps sidebar + divider + content in a Row"
  - "Sidebar collapse: AnimatedContainer width transition between 260px and 64px"
  - "Disabled items: Projects and Areas appear dimmed with Opacity(0.4) and null onTap"

requirements-completed: [DES-03]

duration: 5min
completed: 2026-03-07
---

# Phase 1 Plan 02: Navigation Shell with Full GTD Sidebar Summary

**go_router StatefulShellRoute.indexedStack with 8 GTD section branches, collapsible sidebar with grouped sections (top/Projects/Areas), count badges, and warm shell layout**

## Performance

- **Duration:** 5 min
- **Started:** 2026-03-07T03:27:48Z
- **Completed:** 2026-03-07T03:32:26Z
- **Tasks:** 2
- **Files modified:** 8

## Accomplishments
- go_router configured with StatefulShellRoute.indexedStack and 8 state-preserving branches for all GTD sections
- Full sidebar with three groups: top (Inbox, Today, Upcoming, Anytime, Someday, Logbook), Projects, Areas
- Sidebar collapses to 64px icon-only rail and expands to 260px with smooth AnimatedContainer transition
- Shell layout with sidebar | warm gray 1px divider | content area
- Projects and Areas sections appear dimmed/disabled as placeholders
- List-based UI enforced — no kanban, boards, or card views (DES-03)

## Task Commits

Each task was committed atomically:

1. **Task 1: Create go_router configuration with StatefulShellRoute for GTD sections** - `9047939` (feat)
2. **Task 2: Build full GTD sidebar with grouped sections, collapse toggle, and count badges** - `a8ad1ab` (feat)

## Files Created/Modified
- `lib/core/routing/app_router.dart` — GoRouter with StatefulShellRoute.indexedStack, 8 branches, @riverpod provider
- `lib/core/routing/app_router.g.dart` — Generated Riverpod provider code
- `lib/features/shell/presentation/pages/shell_page.dart` — Shell layout: sidebar + divider + content, collapse state management
- `lib/features/shell/presentation/widgets/sidebar.dart` — Full GTD sidebar with three groups, collapse toggle, AnimatedContainer
- `lib/features/shell/presentation/widgets/sidebar_item.dart` — Navigation item with icon, label, selected highlight, count badge
- `lib/features/shell/presentation/widgets/sidebar_group.dart` — Header-grouped section with uppercase label and divider
- `lib/features/tasks/presentation/pages/task_list_page.dart` — Placeholder page showing section name
- `lib/app.dart` — Updated to MaterialApp.router with GoRouter config

## Decisions Made
- **Custom sidebar over NavigationRail:** NavigationRail doesn't support grouped headers (top group, Projects, Areas) which is a locked CONTEXT.md decision. Built custom AnimatedContainer-based sidebar per RESEARCH.md recommendation (Open Question 4).
- **Riverpod @riverpod for GoRouter:** Used function-based `@riverpod` with `Ref` parameter (riverpod_generator 4.x pattern). Legacy `AppRouterRef` typedef was removed in current generator version.

## Deviations from Plan

None — plan executed exactly as written.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- Navigation shell complete — every feature plugs into the sidebar
- TaskListPage is the placeholder for Plan 03 to flesh out with actual task list data
- ShellPage layout ready for detail panel addition in Plan 04
- All 8 GTD sections are routable and state-preserving
- Ready for Plan 01-03 (Task CRUD pipeline)

---
*Phase: 01-foundation-data-model*
*Completed: 2026-03-07*
