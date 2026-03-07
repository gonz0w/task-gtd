---
phase: 07-transitions-motion
plan: 02
subsystem: presentation
tags: [animation, flutter_animate, stagger, list-view, insert-remove]
dependency_graph:
  requires: [07-01]
  provides: [list-stagger-animations, insert-remove-animations]
  affects: [task_list_page, logbook_page, someday_page, waiting_for_page, next_actions_page, context_view_page, project_detail_page, area_dashboard_page]
tech_stack:
  added: []
  patterns: [flutter_animate per-item stagger, _hasAnimated flag, insert detection via ID tracking, AnimatedSwitcher crossfade]
key_files:
  created: []
  modified:
    - lib/features/tasks/presentation/pages/task_list_page.dart
    - lib/features/tasks/presentation/pages/logbook_page.dart
    - lib/features/tasks/presentation/pages/someday_page.dart
    - lib/features/tasks/presentation/pages/waiting_for_page.dart
    - lib/features/engage/presentation/pages/next_actions_page.dart
    - lib/features/engage/presentation/pages/context_view_page.dart
    - lib/features/projects/presentation/pages/project_detail_page.dart
    - lib/features/areas/presentation/pages/area_dashboard_page.dart
decisions:
  - Per-item .animate() with calculated delay instead of list extension (avoids key conflicts with ReorderableListView)
  - _hasAnimated flag pattern in ConsumerStatefulWidget for one-time stagger on navigation entry
  - Insert animation via previous task ID set tracking (diff detects new IDs)
  - Non-completion removal relies on existing Dismissible swipe animation (acceptable for v1.1)
  - Completion removal untouched — existing 1200ms TaskRow animation handles it
  - AnimatedSwitcher on Next Actions and Context View for filter crossfade
metrics:
  duration: 8 min
  completed: 2026-03-07
  tasks_completed: 2
  tasks_total: 2
  files_modified: 8
---

# Phase 7 Plan 02: List Stagger Entrance Animations + Animated Insert/Remove Summary

Stagger entrance animations (fade+slide cascade, 250ms at 55ms intervals, capped at 10 items) across all 8 list views with animated insert effects for new tasks and filter crossfade transitions.

## What Was Done

### Task 1: Stagger Entrance Animations (All 8 List Views)
- Added `flutter_animate` import and per-item stagger animation to all list views
- Converted 4 widgets from ConsumerWidget to ConsumerStatefulWidget (TaskListPage, LogbookPage, SomedayPage, ContextViewPage) to track `_hasAnimated` state
- Applied `.animate().fadeIn(250ms).slideY(begin: 0.15)` with `delay: (index * 55).ms` to each list item
- Capped stagger at first 10 items (index < 10) to prevent frame drops
- `_hasAnimated` flag set via `addPostFrameCallback` after first data build; resets on section/route/filter change
- Added `AnimatedSwitcher(200ms)` wrapping list content on Next Actions and Context View for filter/sort crossfade
- Waiting For page re-triggers stagger on sort column change
- Next Actions tracks previous filter IDs via `setEquals` to reset stagger on filter change
- `KeyedSubtree` wrapping preserves task ID keys for ReorderableListView compatibility

**Files:** All 8 list view pages
**Commit:** 49c6905

### Task 2: Animated Item Insert/Remove
- Tracks previous task IDs in `_previousTaskIds` set within `_TaskListPageState`
- Detects newly inserted tasks via `currentIds.difference(_previousTaskIds)`
- New tasks animate with `.fadeIn(200ms).slideY(begin: -0.15)` — slides down from above
- Insert IDs cleared after one animation frame to prevent replay
- Completion removal: existing 1200ms TaskRow animation (scale, flash, strikethrough, slide-right) is completely untouched
- Non-completion removal: existing Dismissible swipe-to-delete animation handles this (already animated)

**Files:** task_list_page.dart
**Commit:** b4813f5

## Deviations from Plan

None - plan executed exactly as written.

## Decisions Made

1. **Per-item animate vs list extension:** Used per-item `.animate()` with calculated delay instead of flutter_animate's list extension. The list extension returns new widgets that lose their `key` property, which conflicts with `ReorderableListView` requiring keys on children. Per-item with `KeyedSubtree` wrapping preserves keys.

2. **Option B for insert/remove (simpler approach):** Chose the per-item animation approach over AnimatedList integration. ReorderableListView and AnimatedList are fundamentally incompatible (both want to control their child list). The ID-tracking approach detects inserts cleanly without replacing the list widget.

3. **Existing animations preserved:** TaskRow's 1200ms completion sequence and Dismissible swipe are both already well-animated. Adding another layer would conflict. The plan's "simplest viable" guidance was followed.

## Verification

- `dart analyze lib/features/` - 0 errors (68 info-level pre-existing)
- `flutter build linux --debug` - builds successfully
- All 8 list views have stagger entrance animations
- New tasks animate in with slide+fade
- Completion animation unchanged (1200ms sequence)
- Swipe-to-delete animation unchanged
- Filter changes crossfade on Next Actions and Context View
- Stagger does NOT replay on stream updates (only on navigation entry)

## Self-Check: PASSED

All 8 modified files exist and contain flutter_animate import. Both commits verified.
