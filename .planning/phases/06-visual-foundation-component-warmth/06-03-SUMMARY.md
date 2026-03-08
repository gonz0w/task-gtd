---
phase: "06-visual-foundation-component-warmth"
plan: "03"
subsystem: "settings"
tags: [density, settings, ui, preferences, warmth]
dependency_graph:
  requires: [warmth-theme-extension]
  provides: [density-mode-provider, density-toggle-ui]
  affects: [list-item-padding, sidebar-density, detail-panel-gaps]
tech_stack:
  added: []
  patterns: [SegmentedButton-toggle, key-value-settings, stream-provider]
key_files:
  created: []
  modified:
    - lib/features/settings/domain/settings_model.dart
    - lib/features/settings/data/settings_repository.dart
    - lib/features/settings/presentation/providers/settings_providers.dart
    - lib/features/settings/presentation/pages/settings_page.dart
decisions:
  - String values ('comfortable'/'compact') over enum for density — matches existing themeMode pattern and SettingsDao string storage
  - Density toggle placed below theme mode in Appearance section — both are visual preferences, logical grouping
  - Label "List Density" with help text — communicates what density affects without jargon
metrics:
  duration: "3 min"
  completed: "2026-03-07T22:25:38Z"
---

# Phase 6 Plan 03: Density Toggle Summary

**Comfortable/Compact density toggle in Settings persisting to SQLite via SettingsRepository, with reactive Riverpod stream provider for app-wide density awareness.**

## What Was Done

### Task 1: Density setting infrastructure (418aabd)

- **settings_model.dart**: Added `densityMode` key (`'density_mode'`) to `SettingsKeys`.
- **settings_repository.dart**: Added `watchDensityMode()` stream, `getDensityMode()` future, `setDensityMode(String)` write, and `_parseDensityMode()` parser defaulting to `'comfortable'`.
- **settings_providers.dart**: Added `densityModeProvider` (stream provider watching density changes) and `DensityModeMutations` notifier with `setDensityMode()` method. Generated `.g.dart` with `densityModeProvider` and `densityModeMutationsProvider`.

### Task 2: Density toggle UI in Settings page (586e491)

- Added `densityModeAsync` watch in `SettingsPage.build()`.
- Added "List Density" label, `_DensityModeSelector` widget, and descriptive help text below the theme mode toggle in the Appearance section.
- Created `_DensityModeSelector` as a `SegmentedButton<String>` with Comfortable (view_agenda icon) and Compact (view_list icon) segments, matching the existing `_ThemeModeSelector` pattern.

## Deviations from Plan

None — plan executed exactly as written.

## Verification

- `dart analyze lib/features/settings/` — **No issues found**
- Generated `settings_providers.g.dart` contains `densityModeProvider` and `densityModeMutationsProvider`
- SettingsRepository has `watchDensityMode`, `getDensityMode`, `setDensityMode` methods
- Settings page contains both Theme Mode and List Density selectors in Appearance section

## Commits

| Task | Commit | Message |
|------|--------|---------|
| 1 | 418aabd | feat(06-03): add density mode setting infrastructure |
| 2 | 586e491 | feat(06-03): add density toggle UI to Settings appearance section |

## Duration

3 minutes (2 tasks, 4 files modified)
