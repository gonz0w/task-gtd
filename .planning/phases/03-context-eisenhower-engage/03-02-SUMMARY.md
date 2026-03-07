# Plan 03-02 Summary
**Plan:** Context view page + sidebar navigation
**Status:** complete
**Duration:** 8 min

## What was done

- Created `lib/features/engage/presentation/providers/engage_providers.dart` with two Riverpod stream providers:
  - `contextTasksProvider(contextId)` — watches task repository for context-filtered tasks, pre-sorted by Eisenhower quadrant then sortOrder
  - `contextTaskCountProvider(contextId)` — maps the context tasks stream to its length for sidebar count badges
- Created `lib/features/engage/presentation/pages/context_view_page.dart`:
  - ConsumerWidget taking `contextId` as constructor parameter
  - Watches `contextTasksProvider` for filtered task list and `contextListProvider` to resolve context name for "@name" page header
  - Renders tasks using existing `TaskRow` widget with project name badge ("in ProjectName") shown below each task
  - Empty state with context-specific guidance message
  - Follows 3-column layout pattern (detail panel handled by ShellPage's SelectedTaskId)
  - Per CONTEXT.md: NO context chips at top, NO multi-context filter on this view
- Updated `lib/core/routing/app_router.dart`:
  - Added `/contexts/:contextId` child route under the Contexts branch (index 7)
  - Routes to `ContextViewPage(contextId: contextId)`
- Updated `lib/features/shell/presentation/widgets/sidebar.dart`:
  - Added `_ContextsSubgroup` collapsible section listing individual contexts below the Contexts management item
  - Each context item shows "@{name}" label with reactive task count badge from `contextTaskCountProvider`
  - On tap navigates via `context.go('/contexts/${context.id}')` to the context view page
  - Hidden in collapsed (icon-only) sidebar mode
  - Selected state highlights based on current route path matching
- Updated `lib/features/shell/presentation/pages/shell_page.dart`:
  - Added `currentLocation` parameter to Sidebar, derived from `GoRouterState.of(context).uri.path`

## Key decisions

- Project name badge displayed as "in ProjectName" text below task titles (subtle, muted color) rather than a chip/tag — keeps the clean Wunderlist aesthetic
- Context sub-items use the existing `SidebarItem` widget for visual consistency with count badges
- Collapsible "CONTEXTS" header uses smaller font (10px) to visually differentiate from the main "Contexts" management item
- Context subgroup hidden entirely in collapsed sidebar mode (icon-only rail) per plan spec
- Route detection for selected state uses exact path matching (`/contexts/${ctx.id}`)
- Cleaned up premature 03-03 generated code from engage_providers.g.dart (removed nextActionTasks, filteredNextActionTasks, newlyAvailableTasks, SelectedContextFilter providers)

## Files modified

- `lib/features/engage/presentation/providers/engage_providers.dart` — contextTasks and contextTaskCount providers (content unchanged, .g.dart regenerated)
- `lib/features/engage/presentation/providers/engage_providers.g.dart` — regenerated (removed premature 03-03 providers)
- `lib/features/engage/presentation/pages/context_view_page.dart` (created) — context-filtered task list page
- `lib/core/routing/app_router.dart` — added /contexts/:contextId child route
- `lib/core/routing/app_router.g.dart` — regenerated
- `lib/features/shell/presentation/widgets/sidebar.dart` — added context subgroup with count badges
- `lib/features/shell/presentation/pages/shell_page.dart` — pass currentLocation to Sidebar

## Verification

- `dart run build_runner build --delete-conflicting-outputs` — passed (40 outputs written)
- `dart analyze` (plan files only) — 3 info-level issues (all pre-existing), no errors, no warnings
- `flutter test` — 30/30 tests pass; 1 pre-existing smoke test failure (unrelated `widget_test.dart` looking for "TaskGTD" text)

## Deviations from Plan

### Out-of-Scope Discoveries

Untracked files from a premature 03-03 execution attempt were found in the working tree:
- `lib/features/engage/presentation/pages/next_actions_page.dart`
- `lib/features/engage/presentation/widgets/context_filter_popover.dart`
- `lib/features/engage/presentation/widgets/newly_available_section.dart`

These files reference providers not yet defined and have analysis errors. They are NOT committed and are NOT part of this plan. They will need to be addressed when Plan 03-03 is properly executed.

## Commits

- `81a9784`: feat(03-02): context view page + engage providers + routing
- `6f154a7`: feat(03-02): sidebar context sub-items with count badges and navigation
