---
phase: 11-energy-time-filtering
plan: 03
subsystem: engage
tags: [filter-bar-integration, context-view, next-actions, stagger-animation, filtered-providers]
dependency_graph:
  requires:
    - 11-01 (filteredContextTasksProvider, filteredNextActionTasksProvider, unfilteredContextTaskCountProvider, unfilteredNextActionTaskCountProvider, selectedEnergyFilterProvider, selectedTimeFilterProvider)
    - 11-02 (EngageFilterBar widget with totalTaskCount/filteredTaskCount params)
  provides:
    - Context View page wired to filtered providers with EngageFilterBar
    - Next Actions page wired to filtered providers with EngageFilterBar
    - Stagger animation reset on energy/time filter changes in both pages
    - "X of Y shown" counter displayed when filters active
  affects:
    - lib/features/engage/presentation/pages/context_view_page.dart
    - lib/features/engage/presentation/pages/next_actions_page.dart
tech_stack:
  added: []
  patterns:
    - asData?.value pattern for AsyncValue unwrapping (Riverpod 3.2.1)
    - Always use filteredNextActionTasksProvider even with empty context set (energy/time still apply)
key_files:
  created: []
  modified:
    - lib/features/engage/presentation/pages/context_view_page.dart
    - lib/features/engage/presentation/pages/next_actions_page.dart
decisions:
  - "Always use filteredNextActionTasksProvider in Next Actions (not conditional on context selection) — ensures energy/time filters apply even when no contexts selected"
  - "Used asData?.value.length (not asData?.value?.length) — when asData is non-null, value is guaranteed non-null in Riverpod 3.2.1"
metrics:
  duration: 4 min
  completed: 2026-03-08T17:35:50Z
  tasks_completed: 3
  tasks_total: 3
  files_modified: 2
---

# Phase 11 Plan 03: Filter Bar Page Integration Summary

Wire EngageFilterBar into both Context View and Next Actions pages, switch to filtered task providers, pass total/filtered counts for "X of Y shown" counter, and extend stagger animation reset for energy/time filter changes.

## Tasks Completed

| # | Task | Commit | Key Changes |
|---|------|--------|-------------|
| 1 | Integrate EngageFilterBar into Context View Page | 57cb7ed | Switch to filteredContextTasksProvider, watch unfilteredContextTaskCountProvider, add energy/time filter tracking for animation reset, insert EngageFilterBar between header and list |
| 2 | Integrate EngageFilterBar into Next Actions Page | 04f6c02 | Always use filteredNextActionTasksProvider (chains context x energy x time), watch unfilteredNextActionTaskCountProvider, add energy/time filter tracking, insert EngageFilterBar between header and content |
| 3 | Run build_runner and verify full build | (no changes) | build_runner: 0 errors, flutter build linux --debug: success, dart analyze: 0 errors/warnings |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed null-aware operator warning on asData?.value?.length**
- **Found during:** Task 1
- **Issue:** `tasksAsync.asData?.value?.length` triggers `invalid_null_aware_operator` warning because when `asData` is non-null, `.value` is guaranteed non-null (short-circuiting)
- **Fix:** Changed to `tasksAsync.asData?.value.length ?? 0`
- **Files modified:** context_view_page.dart, next_actions_page.dart
- **Commit:** 57cb7ed, 04f6c02

**2. [Rule 1 - Bug] Always use filteredNextActionTasksProvider regardless of context selection**
- **Found during:** Task 2
- **Issue:** Original code used `nextActionTasksProvider` (raw, unfiltered) when no contexts were selected, meaning energy/time filters would not apply in that case
- **Fix:** Always use `filteredNextActionTasksProvider(selectedContextIds)` — when contextIds is empty, the provider's context filter is a no-op, but energy + time filters still apply correctly
- **Files modified:** next_actions_page.dart
- **Commit:** 04f6c02

## Verification Results

- `dart run build_runner build --delete-conflicting-outputs` — exits 0 (18 outputs, no errors)
- `flutter build linux --debug` — builds successfully
- `dart analyze lib/features/engage/` — 0 errors, 0 warnings (2 pre-existing eol_at_end_of_file infos)
- Context View: EngageFilterBar inserted between header and task list, uses filteredContextTasksProvider
- Next Actions: EngageFilterBar inserted between header and content, always uses filteredNextActionTasksProvider
- Both pages: energy/time filter state tracked for stagger animation reset

## Key Implementation Details

- **Context View**: Switches from `contextTasksProvider` to `filteredContextTasksProvider` — applies energy + time filtering on top of context-scoped query
- **Next Actions**: Always uses `filteredNextActionTasksProvider(selectedContextIds)` even when empty — provider handles empty set gracefully, energy/time always applied
- **Animation reset**: Both pages track `_previousEnergyFilter` (String?) and `_previousTimeFilter` (int?), resetting `_hasAnimated = false` on any change
- **Counter data**: Both pages watch unfiltered count providers for totalCount, compute filteredCount from `tasksAsync.asData?.value.length`
- **Widget placement**: EngageFilterBar sits between header Padding and Expanded content area in both pages

## Self-Check: PASSED

All 2 modified files exist. Both task commits verified (57cb7ed, 04f6c02).
