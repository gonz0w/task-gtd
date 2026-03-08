---
phase: 10-data-foundation
plan: 04
subsystem: ui
tags: [energy-level, time-estimate, nl-tokens, task-creation, clarify, quick-capture, inline-add]

# Dependency graph
requires:
  - phase: 10-data-foundation
    plan: 01
    provides: EnergyLevel enum, TaskModel fields, TaskRepository createTask params, AppColors energy constants
provides:
  - NL token parsing for energy (!high, !med, !low) and time (~5m, ~15m, ~30m, ~1h, ~2h)
  - Energy/time chips in task creation form (Ctrl+Shift+N)
  - Energy/time chips in clarify routing bar (organize step)
  - Energy/time NL parsing in quick capture dialog and inline add
  - TokenParseResult extended with energyLevel and estimatedMinutes fields
affects: [11-engage-ui]

# Tech tracking
tech-stack:
  added: []
  patterns: [nl-token-parsing, chip-selection-toggle, compact-organize-fields]

key-files:
  modified:
    - lib/features/capture/presentation/widgets/inline_token_detector.dart
    - lib/features/capture/presentation/providers/capture_providers.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart
    - lib/features/tasks/presentation/widgets/task_creation_form.dart
    - lib/features/clarify/presentation/widgets/routing_bar.dart
    - lib/features/capture/presentation/widgets/quick_capture_dialog.dart
    - lib/features/tasks/presentation/widgets/inline_add_task.dart
    - lib/features/tasks/presentation/pages/task_list_page.dart
    - lib/features/projects/presentation/pages/project_detail_page.dart

key-decisions:
  - "Energy/time token parsing added as static methods on InlineTokenDetector rather than a separate class — keeps parsing co-located with the existing token detection widget"
  - "TokenParseResult extended with energyLevel and estimatedMinutes fields to pass NL-parsed values through existing onAdd callback without changing signatures"
  - "Routing bar energy/time chips only shown for actionable destinations (Next Action, Project) — non-actionable routes (Someday, Reference, Trash) don't need engagement metadata"
  - "2h time chip includes GTD methodology tooltip: 'Tasks over 2 hours should be broken down further'"

patterns-established:
  - "NL token parsing with preset validation: Only accept valid preset values, reject arbitrary times"
  - "Token stripping with multi-pass cleanup: Strip tokens, collapse whitespace, trim"
  - "Compact vs full chip variants: Full chips in creation form, compact chips in routing bar"

requirements-completed: [ENR-01, ENR-02, TIM-01, TIM-02]

# Metrics
duration: 8min
completed: 2026-03-08
---

# Phase 10 Plan 04: Energy/Time UI Integration Summary

**NL token parsing for energy (!high/!med/!low) and time (~5m-~2h), chip selectors in task creation form and clarify routing bar, wired through all capture paths**

## Performance

- **Duration:** 8 min
- **Tasks:** 5/5
- **Files modified:** 9

## Accomplishments

- Added `parseEnergyToken()`, `parseTimeToken()`, and `stripEnergyTimeTokens()` static methods to InlineTokenDetector with regex-based NL token detection
- Extended `TokenParseResult` with `energyLevel` and `estimatedMinutes` fields for transparent energy/time passthrough
- Updated `CaptureMutations.captureTask()` and `TaskMutations.addTask()/addTaskDetailed()` to accept and pass through energy/time to repository
- Added `_EnergyChipRow` and `_TimeChipRow` widgets to task creation form (Ctrl+Shift+N) with bolt icon + warm gradient colors for energy, timer icon + primary color for time
- Added `_CompactEnergyChips` and `_CompactTimeChips` to clarify routing bar organize step, shown when routing to Next Action or Project
- Wired NL token parsing into quick capture dialog — energy/time tokens stripped from title and passed to `captureTask`
- Wired NL token parsing into inline add — energy/time tokens stripped from title, enriched `TokenParseResult` passed through `onAdd` callback
- Updated both callers of `InlineAddTask` (task list page and project detail page) to pass `tokens.energyLevel` and `tokens.estimatedMinutes` to `addTask()`
- Only valid presets accepted: 5m, 15m, 30m, 1h, 2h for time; high, med/medium, low for energy; arbitrary values like ~3h silently ignored

## Verification

- `dart analyze lib/features/tasks/ lib/features/capture/ lib/features/clarify/` — 0 errors, 0 warnings (45 pre-existing info-level lints only)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing Critical] Extended TokenParseResult and InlineAddTask callers**
- **Found during:** Task 5
- **Issue:** The `InlineAddTask.onAdd` callback passes `(title, tokens)` — energy/time from NL parsing needed to flow through to task creation at the call sites
- **Fix:** Extended `TokenParseResult` with `energyLevel` and `estimatedMinutes` fields; updated `TaskMutations.addTask()` to accept optional energy/time params; updated both `InlineAddTask` callers in task_list_page.dart and project_detail_page.dart to pass `tokens.energyLevel` and `tokens.estimatedMinutes`
- **Files modified:** inline_token_detector.dart, task_list_provider.dart, task_list_page.dart, project_detail_page.dart, inline_add_task.dart
- **Impact:** Required for correct energy/time passthrough from inline add to database

## Issues Encountered

None — all changes compiled and analyzed cleanly on first pass.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

- Full GTD pipeline now supports energy and time: creation form → clarify routing → detail panel (Plan 03) → quick capture → inline add
- NL token syntax (`!high`, `~30m`) works consistently across quick capture and inline add
- All values flow through to database via TaskRepository.createTask which already has the columns from Plan 01

## Self-Check: PASSED

- All 9 modified files verified present and compilable
- Key code patterns verified: parseEnergyToken, parseTimeToken, stripEnergyTimeTokens, _EnergyChipRow, _TimeChipRow, _CompactEnergyChips, _CompactTimeChips
- dart analyze: 0 errors, 0 warnings across all three feature directories

---
*Phase: 10-data-foundation*
*Completed: 2026-03-08*
