---
phase: 07-transitions-motion
plan: 01
subsystem: routing/transitions
tags: [page-transitions, animations, go-router, motion]
dependency_graph:
  requires: []
  provides: [page-transition-helpers, fade-through-nav, shared-axis-drilldown]
  affects: [app-routing, navigation-feel]
tech_stack:
  added: [animations ^2.0.11, flutter_animate ^4.5.2, confetti ^0.8.0]
  patterns: [CustomTransitionPage wrapper, FadeThroughTransition, SharedAxisTransition]
key_files:
  created:
    - lib/core/routing/page_transitions.dart
  modified:
    - pubspec.yaml
    - pubspec.lock
    - lib/core/routing/app_router.dart
decisions:
  - FadeThroughPage wraps CustomTransitionPage with 250ms FadeThroughTransition for lateral nav
  - SharedAxisPage wraps CustomTransitionPage with 300ms SharedAxisTransition.vertical for drill-down
  - dialogScaleTransitionBuilder as standalone function (not class) for dialog transition reuse
  - NoTransitionPage with Duration.zero for instant-switch cases
  - state.pageKey on all CustomTransitionPage instances enables rapid-nav interrupt
metrics:
  duration: 3 min
  completed: 2026-03-07
---

# Phase 7 Plan 1: Page Transition Infrastructure Summary

Fade-through (250ms) on 13 sidebar routes, shared-axis vertical (300ms) on 3 drill-down routes, plus dialog scale+fade builder and no-transition helper — using animations package with go_router CustomTransitionPage wrappers.

## What Was Done

### Task 1: Add Phase 7 dependencies and create page transition helpers
**Commit:** `b7e5df1`

Added three packages to pubspec.yaml:
- `animations: ^2.0.11` — Material motion transitions (FadeThroughTransition, SharedAxisTransition)
- `flutter_animate: ^4.5.2` — Declarative stagger/fade/slide effects (used in later plans)
- `confetti: ^0.8.0` — Celebration effects (used in 07-03)

Created `lib/core/routing/page_transitions.dart` (88 lines) with four reusable helpers:
1. **FadeThroughPage\<T\>** — 250ms fade-through for lateral sidebar navigation
2. **SharedAxisPage\<T\>** — 300ms shared-axis vertical for drill-down navigation
3. **dialogScaleTransitionBuilder** — 95%→100% scale + fade for dialog open/close
4. **NoTransitionPage\<T\>** — zero-duration for instant switch cases

### Task 2: Apply page transitions to all GoRoute entries
**Commit:** `833c18f`

Converted all 16 GoRoute entries from `builder:` to `pageBuilder:`:

**FadeThroughPage (13 lateral sidebar routes):**
`/inbox`, `/today`, `/upcoming`, `/next-actions`, `/someday`, `/waiting-for`, `/logbook`, `/contexts`, `/tags`, `/clarify`, `/projects`, `/areas`, `/settings`

**SharedAxisPage (3 drill-down sub-routes):**
`/contexts/:contextId`, `/projects/:projectId`, `/areas/:areaId`

All routes use `key: state.pageKey` which ensures rapid navigation interrupts any in-progress transition immediately (go_router cancels the old animation when a new page with a different key arrives).

## Verification Results

| Check | Result |
|-------|--------|
| `flutter pub get` | All 3 packages resolved without conflicts |
| `dart analyze lib/core/routing/` | No issues found |
| `grep -c "FadeThroughPage\|SharedAxisPage" app_router.dart` | 16 (13 + 3) |
| `grep transitions in page_transitions.dart` | All 4 helpers defined |

## Deviations from Plan

None — plan executed exactly as written.

## Self-Check: PASSED

- [x] lib/core/routing/page_transitions.dart exists (88 lines)
- [x] lib/core/routing/app_router.dart modified (16 transition usages)
- [x] pubspec.yaml contains animations, flutter_animate, confetti
- [x] Commit b7e5df1 exists
- [x] Commit 833c18f exists
