---
phase: 11-energy-time-filtering
plan: 04
subsystem: engage
tags: [filter-animation, cross-fade, filtered-empty-state, smart-suggestions, show-all-reset]
dependency_graph:
  requires:
    - 11-01 (selectedEnergyFilterProvider, selectedTimeFilterProvider, includeNoEnergyProvider, includeUnestimatedProvider)
    - 11-02 (EngageFilterBar widget)
    - 11-03 (filteredContextTasksProvider, filteredNextActionTasksProvider wired into pages)
  provides:
    - FilterTransitionWrapper for 200ms cross-fade on filter changes
    - AnimatedFilterCounter for smooth X of Y counter transitions
    - FilteredEmptyState with smart suggestions and Show All button
    - Both engage pages wrapped with filter transition animations
    - Both engage pages show warm empty state when filters hide all tasks
  affects:
    - lib/features/engage/presentation/widgets/filter_transition_wrapper.dart
    - lib/features/engage/presentation/widgets/animated_filter_counter.dart
    - lib/features/engage/presentation/widgets/filtered_empty_state.dart
    - lib/features/engage/presentation/pages/context_view_page.dart
    - lib/features/engage/presentation/pages/next_actions_page.dart
tech_stack:
  added: []
  patterns:
    - FilterTransitionWrapper uses AnimatedSwitcher + KeyedSubtree for content-level cross-fade
    - shouldReduceMotion(context) check bypasses animation for accessibility
    - Smart suggestion ranking by filter relaxation impact (most tasks revealed wins)
key_files:
  created:
    - lib/features/engage/presentation/widgets/filter_transition_wrapper.dart
    - lib/features/engage/presentation/widgets/animated_filter_counter.dart
    - lib/features/engage/presentation/widgets/filtered_empty_state.dart
  modified:
    - lib/features/engage/presentation/pages/context_view_page.dart
    - lib/features/engage/presentation/pages/next_actions_page.dart
decisions:
  - "FilterTransitionWrapper wraps the ListView (not individual rows) — content-level cross-fade for smoother transitions"
  - "Smart suggestions sort by revealed task count descending — highest impact suggestion shown first"
  - "Watch unfiltered task list (contextTasksProvider/nextActionTasksProvider) only for empty state path — acceptable perf tradeoff"
metrics:
  duration: 4 min
  completed: 2026-03-08T17:43:41Z
  tasks_completed: 3
  tasks_total: 3
  files_created: 3
  files_modified: 2
---

# Phase 11 Plan 04: Filter Animation & Empty State Polish Summary

Animated filter transitions with 200ms cross-fade via FilterTransitionWrapper, AnimatedFilterCounter for smooth "X of Y shown" updates, and FilteredEmptyState with smart suggestions ranking which filter relaxation reveals the most tasks.

## Tasks Completed

| # | Task | Commit | Key Changes |
|---|------|--------|-------------|
| 1 | Create FilterTransitionWrapper and AnimatedFilterCounter | 2f8705c | Two new widgets: cross-fade wrapper keyed by composite filter state (respects shouldReduceMotion), animated counter that auto-hides when no filter active |
| 2 | Create FilteredEmptyState with smart suggestions | 7e81827 | Warm empty state with filter-off icon, smart suggestion engine ranking energy/time/include-unset relaxations by task count impact, Show All button |
| 3 | Integrate into both engage pages | dd5251f | Both pages: composite filterKey, FilterTransitionWrapper around task lists, FilteredEmptyState when filters hide all tasks, onShowAll resets all filters |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed unnecessary_lambdas lint in FilteredEmptyState**
- **Found during:** Task 2
- **Issue:** `unfilteredTasks.where((t) => _passesTime(t))` triggers `unnecessary_lambdas` info — closure can be replaced with tearoff
- **Fix:** Changed to `unfilteredTasks.where(_passesTime)` and `unfilteredTasks.where(_passesEnergy)`
- **Files modified:** filtered_empty_state.dart
- **Commit:** 7e81827

**2. [Rule 1 - Bug] Fixed comment_references lint for unimported type**
- **Found during:** Task 2
- **Issue:** Doc comment referenced `[EmptyStateView]` with bracket notation but the type isn't imported — triggers `comment_references` info
- **Fix:** Changed to backtick notation `` `EmptyStateView` ``
- **Files modified:** filtered_empty_state.dart
- **Commit:** 7e81827

## Verification Results

- `dart analyze lib/features/engage/` — 0 errors, 0 warnings (2 pre-existing eol_at_end_of_file infos)
- `flutter build linux --debug` — builds successfully
- FilterTransitionWrapper: 200ms cross-fade keyed by composite filter state, bypasses animation when shouldReduceMotion is true
- AnimatedFilterCounter: cross-fade on number changes, auto-hides when shown >= total
- FilteredEmptyState: warm amber icon + title + smart suggestion + Show All button
- Both pages: composite filterKey from energy/time/includeNoEnergy/includeUnestimated
- Both pages: FilteredEmptyState shown when filtered empty but unfiltered has tasks
- Both pages: Show All resets all four filter states via named param `.set(value: true)`

## Key Implementation Details

- **FilterTransitionWrapper**: Uses `AnimatedSwitcher` with `KeyedSubtree(key: ValueKey(filterKey))` — the switcher detects key changes and cross-fades between old and new content. `shouldReduceMotion` check returns child directly without animation.
- **AnimatedFilterCounter**: Returns `SizedBox.shrink()` when shown >= total (no visual noise when unfiltered). Uses `ValueKey('$shown-$total-$hiddenHint')` for AnimatedSwitcher keying.
- **FilteredEmptyState**: `_computeSuggestion()` evaluates 4 possible relaxations (clear energy, raise/clear time, include no-energy, include unestimated), counts how many tasks each would reveal, picks the highest. Uses `_passesEnergy` and `_passesTime` helpers matching the filter logic in engage_providers.
- **Unfiltered task watch**: Context View watches `contextTasksProvider(widget.contextId)`, Next Actions watches `nextActionTasksProvider` — only used for empty state detection and smart suggestion computation.
- **Show All reset**: Both pages call `.clear()` on energy and time providers, `.set(value: true)` on include-no-energy and include-unestimated providers — named bool params per project convention.

## Self-Check: PASSED

All 6 files verified present. All 3 task commits verified (2f8705c, 7e81827, dd5251f).
