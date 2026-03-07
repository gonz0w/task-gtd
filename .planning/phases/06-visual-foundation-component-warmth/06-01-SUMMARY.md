---
phase: "06-visual-foundation-component-warmth"
plan: "01"
subsystem: "theme"
tags: [theme, tokens, colors, spacing, warmth, typography]
dependency_graph:
  requires: []
  provides: [warmth-theme-extension, spacing-constants, warm-color-palette, typography-scale]
  affects: [all-phase-6-plans, app-theme, card-radius, checkbox-fill-color]
tech_stack:
  added: [gap]
  patterns: [ThemeExtension, 4px-spacing-grid, warm-tinted-shadows]
key_files:
  created:
    - lib/core/theme/spacing.dart
    - lib/core/theme/warmth_theme_extension.dart
  modified:
    - lib/core/theme/colors.dart
    - lib/core/theme/app_theme.dart
    - pubspec.yaml
decisions:
  - Warm amber (0xFFD4916B) as new primary accent; existing blue preserved as `primary` alias and `accentBlue` for 490+ backward-compatible references
  - Checkbox fill changed from blue to warm amber for consistent warm identity
  - Shadow tints use warm brown (0x0D8B7355 light, 0x14000000 dark) for natural light feel
  - Typography titleMedium upgraded from w500 to w600 for stronger visual hierarchy consistency
  - Eisenhower quadrant colors with dark mode variants for proper contrast on dark backgrounds
metrics:
  duration: "5 min"
  completed: "2026-03-07T22:18:20Z"
---

# Phase 6 Plan 01: Warm Theme Infrastructure Summary

**Warm amber primary accent with ThemeExtension tokens, 4px spacing grid, warmed functional colors, and consistent typography scale — foundation for all Phase 6 visual work.**

## What Was Done

### Task 1: Create warm palette, spacing constants, and ThemeExtension tokens (dc81d85)

- **colors.dart**: Added warm amber primary (`warmAmber`, `warmAmberLight`, `warmAmberDark`), warmed functional colors (tomato overdue, forest success, warm amber warning), Eisenhower quadrant colors with dark variants, sidebar hover colors, row alternate backgrounds, shadow tints. Preserved all existing color names as aliases. Zero pure black/white values.
- **spacing.dart**: Created 4px grid constants (xs=4, sm=8, md=12, lg=16, xl=24, xxl=32, xxxl=48) with EdgeInsets shortcut helpers.
- **warmth_theme_extension.dart**: Created `WarmthTheme` ThemeExtension (286 lines) with border radii (card 14, button 10, input 8, dialog 18, checkbox 10), warm-tinted shadows (card/dialog/hover), surface tokens, density tokens, light/dark factories, copyWith, lerp, and BorderRadius convenience getters.
- **pubspec.yaml**: Added `gap: ^3.0.1` for semantic Flex layout gaps.

### Task 2: Register ThemeExtension in AppTheme and establish typography scale (4fa505b)

- Registered `WarmthTheme.light()` and `WarmthTheme.dark()` as ThemeExtensions in both themes.
- Updated `defaultRadius` from 8 to 10 in FlexSubThemesData (buttons are the most common component at 10px radius).
- Established consistent 3-weight typography scale: w400 (body), w500 (labels), w600 (titles) with consistent line heights (1.2 titles, 1.3 labels, 1.4 body) and letterSpacing 0.1 on label sizes.
- Updated card border radius from 8px to 14px per CONTEXT.md.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Checkbox fill color updated to warm amber**
- **Found during:** Task 1
- **Issue:** `checkboxChecked` was `0xFF4A90D9` (blue) which conflicts with the new warm amber identity
- **Fix:** Changed to `0xFFD4916B` (warm amber) to match the new primary accent
- **Files modified:** lib/core/theme/colors.dart
- **Commit:** dc81d85

**2. [Rule 2 - Missing] Dark Eisenhower quadrant color variants**
- **Found during:** Task 1
- **Issue:** Plan specified Eisenhower quadrant colors but didn't mention dark mode variants; same colors on dark backgrounds would have poor contrast
- **Fix:** Added `darkEisenhowerQ1-Q4` with slightly brighter variants and an `eisenhower(context, quadrant)` helper method
- **Files modified:** lib/core/theme/colors.dart
- **Commit:** dc81d85

## Verification

- `dart analyze lib/core/theme/` — **No issues found**
- `flutter pub get` — **Got dependencies!** (gap 3.0.1 resolved)
- colors.dart — warmAmber present, no pure black (0xFF000000) or pure white (0xFFFFFFFF)
- spacing.dart — 7 grid constants (xs through xxxl), 58 lines
- warmth_theme_extension.dart — WarmthTheme with light/dark factories, 286 lines (min 60 required)
- app_theme.dart — WarmthTheme extension registered in both themes, card radius 14px

## Commits

| Task | Commit | Message |
|------|--------|---------|
| 1 | dc81d85 | feat(06-01): create warm palette, spacing constants, and WarmthTheme extension |
| 2 | 4fa505b | feat(06-01): register WarmthTheme extension, update typography scale and card radius |

## Duration

5 minutes (2 tasks, 5 files)
