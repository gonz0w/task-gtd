---
phase: 07-transitions-motion
plan: 04
subsystem: theme, routing, accessibility
tags: [scroll-physics, focus-indicators, reduce-motion, accessibility, warm-ui]
dependency_graph:
  requires: [07-01]
  provides: [AppScrollBehavior, platformScrollPhysics, shouldReduceMotion, warm-focus-theme]
  affects: [app.dart, app_router.dart, app_theme.dart, sidebar_item.dart]
tech_stack:
  added: []
  patterns: [platform-adaptive-scroll, reduce-motion-guard, warm-focus-ring, keyboard-accessible-sidebar]
key_files:
  created:
    - lib/core/theme/scroll_physics.dart
    - lib/core/theme/motion.dart
  modified:
    - lib/core/theme/app_theme.dart
    - lib/app.dart
    - lib/core/routing/app_router.dart
    - lib/features/shell/presentation/widgets/sidebar_item.dart
decisions:
  - "AppScrollBehavior on MaterialApp.router (global, no wrapping) over ScrollConfiguration widget wrapper"
  - "ThemeData.focusColor for ListTile focus (no focusColor param on ListTileThemeData in Flutter)"
  - "Hide go_router NoTransitionPage via import hide to resolve name conflict with custom NoTransitionPage"
  - "SidebarItem Focus widget with onFocusChange + onKeyEvent for Enter/Space activation"
  - "shouldReduceMotion helper in separate motion.dart file (shared utility for all animation code)"
metrics:
  duration: 8 min
  completed: 2026-03-07
---

# Phase 7 Plan 4: Platform Scroll Physics, Warm Focus Indicators, Reduce-Motion Summary

Platform-adaptive scroll physics via AppScrollBehavior (bounce macOS, clamp Linux) applied globally on MaterialApp.router, warm amber keyboard focus indicators on all buttons and sidebar items, and reduce-motion accessibility guards on all page transitions.

## What Was Done

### Task 1: Platform scroll physics, warm focus indicators, reduce-motion (auto) ✅

**Platform scroll physics:**
- Created `lib/core/theme/scroll_physics.dart` with `platformScrollPhysics` getter (BouncingScrollPhysics on macOS, ClampingScrollPhysics on Linux)
- Created `AppScrollBehavior` extending `MaterialScrollBehavior` with `getScrollPhysics()` override
- Applied globally via `scrollBehavior: AppScrollBehavior()` on `MaterialApp.router` in `app.dart`

**Warm keyboard focus indicators:**
- Added `focusColor: AppColors.warmAmber.withValues(alpha: 0.2)` (light) / `0.25` (dark) on ThemeData
- Added warm amber focus `side` (border) via `WidgetStateProperty.resolveWith` on:
  - ElevatedButtonThemeData
  - TextButtonThemeData
  - OutlinedButtonThemeData
  - IconButtonThemeData (focus overlay + border)
- ListTile inherits `ThemeData.focusColor` automatically
- Updated SidebarItem with `Focus` widget wrapper:
  - `_isFocused` state toggles warm amber border (2px, 0.5 alpha)
  - `onKeyEvent` handles Enter/Space for keyboard activation
  - Keyboard users can Tab through sidebar and activate items

**Reduce-motion guard:**
- Created `lib/core/theme/motion.dart` with `shouldReduceMotion(BuildContext context)` helper
- Checks `MediaQuery.of(context).disableAnimations` — maps to OS accessibility settings
- Added `_fadeThroughOrNone()` and `_sharedAxisOrNone()` helpers in app_router.dart
- All 15 page routes now respect reduce-motion: use `NoTransitionPage` when reduce-motion is active
- Hid `go_router`'s `NoTransitionPage` via import hide to resolve name conflict

### Task 2: Visual verification of all Phase 7 animations (checkpoint) ⏳

Task 2 is a human-verify checkpoint requiring visual verification of:
- Page transitions (fade-through lateral, shared-axis drill-down)
- List stagger animations
- Empty states
- Celebration effects
- Dark mode
- Keyboard focus indicators
- Platform scroll physics
- Overall motion feel

**Status: PENDING — awaiting human verification.**

## Commits

| Task | Commit | Description |
|------|--------|-------------|
| 1 | 15747b5 | feat(07-04): platform scroll physics, warm focus indicators, reduce-motion guards |

## Deviations from Plan

None — plan executed exactly as written.

## Verification Results

- `dart analyze` on all 6 modified/created files: **No issues found** (0 errors, 0 warnings)
- `flutter build linux --debug`: **✓ Built successfully**
- `scroll_physics.dart` exports `platformScrollPhysics`: ✓
- `app_theme.dart` contains `focusColor`: ✓ (both light and dark themes)
- `shouldReduceMotion` utility available and used in router: ✓

## Self-Check: PENDING

Task 2 (human-verify checkpoint) has not been executed. Self-check will complete after visual verification.
