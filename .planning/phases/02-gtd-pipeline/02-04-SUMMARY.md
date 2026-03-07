---
phase: 02-gtd-pipeline
plan: 04
subsystem: ui, data
tags: [flutter, riverpod, gtd-clarify, triage, routing, drag-drop, keyboard-shortcuts, context-menu]

requires:
  - phase: 02-gtd-pipeline/01
    provides: TaskDao section queries (watchInboxTasks), TaskRepository status update methods
  - phase: 02-gtd-pipeline/02
    provides: ProjectModel, ContextModel, project/context providers for routing UI

provides:
  - ClarifyMutations notifier with all GTD routing methods (Next Action, Project, Someday, Reference, Waiting For, Trash, Skip)
  - ClarifyPage with one-at-a-time triage workflow and Inbox Zero celebration
  - TriageCard focused display widget for inbox items
  - RoutingBar with all GTD destination buttons and inline context/project/waitingFor pickers
  - Right-click "Move to →" context menu on task rows
  - Keyboard "m" shortcut for move destination picker
  - DragTarget project sidebar items accepting task drops
  - /clarify route at branch index 9

affects: [02-07]

tech-stack:
  added: []
  patterns: [clarify mutations pattern (shared routing logic for UI, context menu, keyboard, drag), DragTarget sidebar items with context picker dialogs]

key-files:
  created:
    - lib/features/clarify/presentation/providers/clarify_providers.dart
    - lib/features/clarify/presentation/pages/clarify_page.dart
    - lib/features/clarify/presentation/widgets/triage_card.dart
    - lib/features/clarify/presentation/widgets/routing_bar.dart
    - lib/features/clarify/presentation/widgets/inbox_zero_celebration.dart
  modified:
    - lib/core/routing/app_router.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/tasks/presentation/widgets/task_row.dart

key-decisions:
  - "All three power user bypass methods (right-click, keyboard 'm', drag) route through ClarifyMutations for consistent behavior"
  - "Context picker shown as dialog for right-click/keyboard moves, inline chips for routing bar"
  - "_ProjectDropTarget wraps each sidebar project item as ConsumerStatefulWidget DragTarget with context picker on drop"
  - "Clarify sidebar item at branch index 9, shares inbox count badge with Inbox item"

patterns-established:
  - "Shared mutation pattern: ClarifyMutations used by routing bar, context menu, keyboard shortcut, and drag-drop — single source of truth for GTD routing"
  - "DragTarget sidebar pattern: ConsumerStatefulWidget wrapping SidebarItem with visual hover feedback and dialog-based context selection on drop"

requirements-completed: [CLR-01, CLR-02, CLR-03, CLR-04]

duration: 16min
completed: 2026-03-07
---

# Phase 2 Plan 04: GTD Clarify Workflow Summary

**One-at-a-time inbox triage with routing bar (6 GTD destinations), required context assignment, project autocomplete, Inbox Zero celebration, and three power user bypass methods (right-click 'Move to →', keyboard 'm', drag-to-sidebar)**

## Performance

- **Duration:** 16 min
- **Started:** 2026-03-07T14:02:14Z
- **Completed:** 2026-03-07T14:19:05Z
- **Tasks:** 2
- **Files modified:** 9

## Accomplishments
- Complete GTD clarify workflow: focused triage card with single-row routing bar showing all destinations
- Context picker enforced for actionable routing (Next Action, Project); not required for Someday, Reference, Trash
- Project autocomplete with "Create new" option, Waiting For person name field
- Inbox Zero celebration with animated checkmark and auto-navigate to /today after 2.5s
- Three power user bypass methods: right-click context menu, keyboard "m" shortcut, drag-to-sidebar project
- All routing methods share ClarifyMutations for consistent behavior

## Task Commits

Each task was committed atomically:

1. **Task 1: Build triage card, routing bar, and clarify page with Inbox Zero celebration** - `501a6c7` (feat)
2. **Task 2: Add power user bypass methods for inbox items** - `37287cf` (feat)

## Files Created/Modified
- `lib/features/clarify/presentation/providers/clarify_providers.dart` — inboxTasks stream + ClarifyMutations with 7 routing methods
- `lib/features/clarify/presentation/pages/clarify_page.dart` — One-at-a-time triage with AnimatedSwitcher, skip button, count badge
- `lib/features/clarify/presentation/widgets/triage_card.dart` — Large focused card showing task title, notes, due date, creation date
- `lib/features/clarify/presentation/widgets/routing_bar.dart` — 6 destination buttons with inline context/project/waitingFor pickers
- `lib/features/clarify/presentation/widgets/inbox_zero_celebration.dart` — AnimatedScale + FadeTransition checkmark, auto-navigate after 2.5s
- `lib/core/routing/app_router.dart` — Added /clarify route at branch index 9
- `lib/features/shell/presentation/widgets/sidebar.dart` — Added Clarify sidebar item, _ProjectDropTarget with DragTarget and context picker
- `lib/features/shell/presentation/pages/shell_page.dart` — Keyboard "m" shortcut, move destination picker dialog, context picker
- `lib/features/tasks/presentation/widgets/task_row.dart` — Right-click context menu with "Move to →" submenu, context picker dialog

## Decisions Made
- **Shared ClarifyMutations pattern:** All three power user bypass methods (right-click, keyboard "m", drag-to-sidebar) route through the same ClarifyMutations notifier, ensuring consistent routing behavior regardless of input method.
- **Context picker as dialog vs inline:** The routing bar uses inline ActionChip pickers (embedded in the page). Right-click and keyboard moves use SimpleDialog pickers (overlaid on any view).
- **ProjectDropTarget as ConsumerStatefulWidget:** Each sidebar project item wraps in a DragTarget that manages hover state and shows a context picker dialog on task drop.
- **Clarify at sidebar index 9:** Added between Tags (8) and dynamic projects (10+), sharing the inbox count badge to show items needing processing.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed _ProjectsGroup/AreaGroupWidget merge corruption**
- **Found during:** Task 2 (sidebar drag target implementation)
- **Issue:** Changing _ProjectsGroup from StatelessWidget to ConsumerWidget caused the build method to be replaced with _AreaGroupWidgetState content, losing both the project list rendering and the area group widget
- **Fix:** Rewrote _ProjectsGroup.build() with full project/area rendering logic, restored _AreaGroupWidget as separate StatefulWidget, introduced _ProjectDropTarget as ConsumerStatefulWidget with DragTarget
- **Files modified:** lib/features/shell/presentation/widgets/sidebar.dart
- **Verification:** flutter analyze passes, all project items render correctly
- **Committed in:** 37287cf (Task 2 commit)

**2. [Rule 3 - Blocking] Fixed AsyncValue.valueOrNull → asData?.value for Riverpod 3.x**
- **Found during:** Task 2 (flutter analyze)
- **Issue:** Riverpod 3.x AsyncValue doesn't have `valueOrNull` getter; code used it for reading project/context lists synchronously
- **Fix:** Changed all `valueOrNull` calls to `asData?.value` with explicit type annotations to prevent inference failures
- **Files modified:** task_row.dart, shell_page.dart, sidebar.dart
- **Verification:** flutter analyze passes with 0 errors, 0 warnings
- **Committed in:** 37287cf (Task 2 commit)

---

**Total deviations:** 2 auto-fixed (1 bug, 1 blocking)
**Impact on plan:** Both fixes necessary for correctness. No scope creep.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None beyond the auto-fixed deviations above.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- Complete clarify workflow ready for user testing
- ClarifyMutations reusable by any future UI surface needing GTD routing
- Drag-to-sidebar project targets ready for Plan 02-07 drag-and-drop enhancements
- All 30 core database tests pass, 0 regressions
- flutter analyze: 0 errors, 0 warnings (26 pre-existing info-level items)

---
*Phase: 02-gtd-pipeline*
*Completed: 2026-03-07*
