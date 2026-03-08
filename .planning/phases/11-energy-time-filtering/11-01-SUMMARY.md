---
phase: 11-energy-time-filtering
plan: 01
subsystem: settings, engage
tags: [energy-filter, time-filter, state-management, persistence, riverpod]
dependency_graph:
  requires: []
  provides:
    - SettingsKeys for energy_filter, time_filter_minutes, include_no_energy, include_unestimated
    - SettingsRepository typed watch/get/set for all four filter settings
    - Settings stream providers and mutation notifiers for filter settings
    - Engage filter notifiers (SelectedEnergyFilter, SelectedTimeFilter, IncludeNoEnergy, IncludeUnestimated)
    - applyEngageFilters utility with AND logic and null-passthrough
    - filteredNextActionTasks chaining context + energy + time
    - filteredContextTasks, hasActiveEngageFilters, unfiltered count providers
  affects:
    - lib/features/engage/presentation/providers/engage_providers.dart
    - lib/features/settings/domain/settings_model.dart
    - lib/features/settings/data/settings_repository.dart
    - lib/features/settings/presentation/providers/settings_providers.dart
tech_stack:
  added: []
  patterns:
    - Prefixed settings import to avoid provider name collision between engage notifiers and settings stream providers
    - Named bool parameters for lint compliance (avoid_positional_boolean_parameters)
    - asData?.value pattern for Riverpod 3.x AsyncValue unwrapping (not valueOrNull)
key_files:
  created: []
  modified:
    - lib/features/settings/domain/settings_model.dart
    - lib/features/settings/data/settings_repository.dart
    - lib/features/settings/presentation/providers/settings_providers.dart
    - lib/features/settings/presentation/providers/settings_providers.g.dart
    - lib/features/engage/presentation/providers/engage_providers.dart
    - lib/features/engage/presentation/providers/engage_providers.g.dart
decisions:
  - "Prefixed settings import (`as settings`) to resolve provider name collision — engage notifiers IncludeNoEnergy/IncludeUnestimated generate providers with same name as settings stream providers"
  - "Used asData?.value instead of valueOrNull — valueOrNull not available in Riverpod 3.2.1"
  - "Converted positional bool params to named params ({required bool include/value}) to satisfy avoid_positional_boolean_parameters lint"
metrics:
  duration: 9 min
  completed: 2026-03-08T17:22:02Z
  tasks_completed: 3
  tasks_total: 3
  files_modified: 6
---

# Phase 11 Plan 01: Filter Settings & State Layer Summary

Complete persistence and state management layer for GTD energy/time filtering — SettingsKeys, repository methods, settings providers, engage filter notifiers, and filtered task providers with AND-logic composition.

## Tasks Completed

| # | Task | Commit | Key Changes |
|---|------|--------|-------------|
| 1 | Add filter SettingsKeys + SettingsRepository methods | b3c1dc1 | 4 new SettingsKeys constants, typed watch/get/set for all 4 filter settings with correct defaults |
| 2 | Add settings stream providers and mutation notifiers | d41e00d | 4 stream providers + 4 mutation notifiers in settings_providers.dart, codegen regenerated |
| 3 | Add engage filter notifiers + filtered task providers | 262ef8b | SelectedEnergyFilter/SelectedTimeFilter/IncludeNoEnergy/IncludeUnestimated notifiers, applyEngageFilters, updated filteredNextActionTasks, filteredContextTasks, hasActiveEngageFilters, unfiltered counts |

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed positional boolean parameters lint**
- **Found during:** Task 1
- **Issue:** `setIncludeNoEnergy(bool)` and `setIncludeUnestimated(bool)` triggered `avoid_positional_boolean_parameters` lint (info level but plan required 0 issues)
- **Fix:** Converted to named parameters: `{required bool include}` in repository and providers
- **Files modified:** settings_repository.dart, settings_providers.dart, engage_providers.dart
- **Commit:** Included in b3c1dc1, d41e00d, 262ef8b

**2. [Rule 1 - Bug] Fixed provider naming collision**
- **Found during:** Task 3
- **Issue:** Engage notifier classes `IncludeNoEnergy` and `IncludeUnestimated` generate providers with identical names (`includeNoEnergyProvider`, `includeUnestimatedProvider`) as the settings stream providers imported from settings_providers.dart. The local g.dart definitions shadow the imports, causing `build()` methods to reference the wrong provider type.
- **Fix:** Used prefixed import `as settings` for settings_providers.dart. All references to settings stream providers and mutation notifiers now use `settings.` prefix.
- **Files modified:** engage_providers.dart
- **Commit:** 262ef8b

**3. [Rule 1 - Bug] Fixed valueOrNull API unavailable in Riverpod 3.2.1**
- **Found during:** Task 3
- **Issue:** Plan used `asyncValue.valueOrNull` but this getter doesn't exist on `AsyncValue` in Riverpod 3.2.1. The project uses `asData?.value` pattern everywhere.
- **Fix:** Replaced all `valueOrNull` usages with `asData?.value` (matching existing project pattern)
- **Files modified:** engage_providers.dart
- **Commit:** 262ef8b

## Verification Results

- `dart run build_runner build --delete-conflicting-outputs` — exits 0
- `dart analyze lib/features/settings/` — 0 issues
- `dart analyze lib/features/engage/ lib/features/settings/` — 0 issues in modified files (2 pre-existing eol_at_end_of_file infos in unmodified files)
- `flutter build linux --debug` — builds successfully
- All provider names verified in generated .g.dart files
- `filteredNextActionTasks` signature unchanged — existing call sites unaffected

## Key Implementation Details

- **Energy filter**: accepts 'high'/'medium'/'low'/null (no filter). Stored as string in KV. _parseEnergyFilter validates.
- **Time filter**: accepts 5/15/30/60/120/null (Any). Stored as string. _parseTimeFilterMinutes validates.
- **Include toggles**: default true (show all). _parseBoolTrue only returns false on explicit 'false'.
- **Filter composition**: AND logic — task must pass both energy AND time filter. Null task values pass through when include-unset is ON.
- **Persistence**: All 4 settings persist via SettingsDao KV store. Engage notifiers read initial value from settings stream in build(), persist on every change.
- **Backward compatibility**: filteredNextActionTasks keeps same (Ref, Set<String>) signature. Existing context filtering preserved as step 1, energy+time added as step 2+3.

## Self-Check: PASSED

All 6 modified files exist. All 3 task commits verified (b3c1dc1, d41e00d, 262ef8b).
