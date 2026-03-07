---
phase: "06-visual-foundation-component-warmth"
plan: "02"
subsystem: "theme"
tags: [theme, components, no-ripple, buttons, inputs, cards, dialogs, warmth]
dependency_graph:
  requires:
    - phase: "06-01"
      provides: "WarmthTheme extension, warm color palette, spacing constants"
  provides: [warm-component-themes, global-no-ripple, hover-color-shift, filled-inputs, warm-card-dialog-themes]
  affects: [all-views, all-dialogs, all-forms, task-row, sidebar]
tech_stack:
  added: []
  patterns: [NoSplash.splashFactory, WidgetStateProperty-hover-resolve, filled-input-no-border, zero-elevation-warm-shadow]
key_files:
  created: []
  modified:
    - lib/core/theme/app_theme.dart
key_decisions:
  - "NoSplash.splashFactory globally disables all Material ripple — individual components define hover behavior"
  - "ElevatedButton hover darkens (light) / lightens (dark) instead of ripple — smooth 150ms animation"
  - "Inputs use sidebarBackground fill (light) / darkInputFill 0xFF2C2926 (dark) with no border unfocused"
  - "Card/dialog elevation 0 — warm shadows applied at view level via WarmthTheme.cardShadow"
  - "Snackbar text uses warm surface color (not pure white) for consistency"
  - "Checkbox check color uses warm surface/dark background (not pure white) for consistency"
metrics:
  duration: "2 min"
  completed: "2026-03-07T22:24:40Z"
---

# Phase 6 Plan 02: Warm Component Themes Summary

**Global no-ripple with hover color shift on all buttons, filled borderless inputs with warm focus glow, zero-elevation cards/dialogs for view-level warm shadows, generous list tile padding, and warm styling on all Material component overrides.**

## What Was Done

### Task 1: Global no-ripple + button/input/checkbox component themes (f380825)

- **Global no-ripple:** Added `splashFactory: NoSplash.splashFactory`, `highlightColor: Colors.transparent`, `hoverColor: Colors.transparent` to both light and dark `base.copyWith()` — eliminates all Material ripple effects globally.
- **ElevatedButton:** Uses `WidgetStateProperty.resolveWith` for hover color shift — `primaryDark` on hover in light mode, `primaryLight` on hover in dark mode. Zero elevation, transparent overlay, 150ms animation.
- **TextButton:** Primary foreground color, 8% opacity background shift on hover, 10px border radius.
- **OutlinedButton:** Same hover pattern as TextButton, with warm border color (`AppColors.border` / `darkBorder`).
- **IconButton:** 8% opacity primary background on hover, transparent otherwise.
- **Input fields:** Filled with `sidebarBackground` (light) / `darkInputFill` 0xFF2C2926 (dark). `BorderSide.none` for unfocused state. Warm focus glow ring via `primary.withValues(alpha: 0.5)` at width 2.
- **Checkbox:** Warm check mark color (`AppColors.surface` / `darkBackground` instead of pure white), transparent overlay (no ripple on check).

### Task 2: Card/dialog/listTile/snackbar/appBar component themes with warm shadows (f380825)

- **Card:** Elevation 0, transparent shadow, 14px radius, `EdgeInsets.zero` margin — warm shadows applied via WarmthTheme.cardShadow at view level.
- **Dialog:** 18px radius, elevation 0, transparent shadow and surface tint, warm background.
- **ListTile:** Generous padding — `vertical: 6`, `minVerticalPadding: 10`, 8px rounded shape.
- **AppBar:** `scrolledUnderElevation: 0` prevents Material 3 scroll shadow, transparent surface tint.
- **SnackBar:** Upgraded to 12px radius, elevation 0. Text uses warm surface color (not pure white).
- **SegmentedButton:** 10px radius, transparent overlay (no ripple).
- **PopupMenu:** Warm surface color, 12px radius, elevation 0, transparent shadow.
- **DropdownMenu:** Warm surface, 12px radius, zero elevation with matching MenuStyle.
- **Tooltip:** Warm dark background with warm surface text (light mode) / warm light background with dark text (dark mode).
- **FloatingActionButton:** Updated foreground from pure white to warm surface/off-white colors.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing] Dark mode input fill color**
- **Found during:** Task 1
- **Issue:** Plan specified "slightly lighter than darkSurface" but no such color existed in AppColors
- **Fix:** Created local `darkInputFill` constant (0xFF2C2926) — warm gray slightly lighter than darkSurface (0xFF252220) for visual differentiation
- **Files modified:** lib/core/theme/app_theme.dart
- **Commit:** f380825

**2. [Rule 2 - Missing] Checkbox check mark uses warm colors**
- **Found during:** Task 1
- **Issue:** Both themes used `Colors.white` for checkbox check mark — conflicts with "no pure white" rule from CONTEXT.md
- **Fix:** Light uses `AppColors.surface` (warm off-white), dark uses `AppColors.darkBackground` (warm dark) for check mark color
- **Files modified:** lib/core/theme/app_theme.dart
- **Commit:** f380825

**3. [Rule 2 - Missing] FloatingActionButton foreground warm**
- **Found during:** Task 2
- **Issue:** FAB used `Colors.white` foreground — conflicts with warm palette
- **Fix:** Light uses `AppColors.surface`, dark uses `AppColors.darkTextPrimary`
- **Files modified:** lib/core/theme/app_theme.dart
- **Commit:** f380825

## Verification

- `dart analyze lib/core/theme/app_theme.dart` — **No issues found**
- `dart analyze lib/core/theme/` — **No issues found**
- `NoSplash.splashFactory` present in both light (line 50) and dark (line 372) themes
- `WidgetState.hovered` present in 8 button theme locations (4 per mode)
- Card elevation 0 in both themes
- Dialog borderRadius 18 in both themes
- ListTile minVerticalPadding 10 in both themes
- AppBar scrolledUnderElevation 0 in both themes
- `BorderSide.none` on all 4 unfocused input borders (light + dark, border + enabledBorder)

## Commits

| Task | Commit | Message |
|------|--------|---------|
| 1+2 | f380825 | feat(06-02): global no-ripple + warm button/input/checkbox component themes |

## Duration

2 minutes (2 tasks, 1 file modified, +321/-65 lines)
