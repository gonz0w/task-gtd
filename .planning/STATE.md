# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-03-06)

**Core value:** Every task flows through a real GTD pipeline — Capture, Clarify, Organize, Engage — so nothing falls through the cracks and you always know what to do next in your current context.
**Current focus:** Phase 2 — GTD Pipeline

## Current Position

Phase: 2 of 5 (GTD Pipeline)
Plan: 2 of 7 in current phase
Status: In Progress
Last activity: 2026-03-07 — Completed 02-03-PLAN.md (quick capture with NLP dates + hotkey)

Progress: [██████████████████████████████] 30%

## Performance Metrics

**Velocity:**
- Total plans completed: 7
- Average duration: 11 min
- Total execution time: 1.2 hours

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 01-foundation-data-model | 5/5 | 60 min | 12 min |
| 02-gtd-pipeline | 2/7 | 17 min | 9 min |

**Recent Trend:**
- Last 5 plans: 01-03 (11 min), 01-04 (13 min), 01-05 (8 min), 02-01 (7 min), 02-03 (10 min)
- Trend: steady, fast

*Updated after each plan completion*

## Accumulated Context

### Decisions

Decisions are logged in PROJECT.md Key Decisions table.
Recent decisions affecting current work:

- [Roadmap]: CRDT metadata columns baked into schema from Phase 1 (no retrofit)
- [Roadmap]: Separate SQLite DB files from day one (tasks.db, settings.db)
- [Roadmap]: AI features (AI-01–AI-05, SEM-01–SEM-03, AGT-01–AGT-02) deferred to v2
- [Roadmap]: Graph DB skipped — SQLite recursive CTEs handle all relationships
- [01-01]: dependency_overrides for analyzer ^10.0.0 to resolve riverpod_generator/drift_dev conflict
- [01-01]: Upgraded freezed to ^3.2.5 for build compatibility with riverpod_generator 4.x
- [01-01]: Rounded checkboxes (borderRadius 10) for Wunderlist-style circular appearance
- [01-02]: Custom sidebar widget over NavigationRail — NavigationRail doesn't support grouped headers
- [01-02]: Riverpod @riverpod function provider for GoRouter (Ref, not legacy AppRouterRef)
- [01-03]: Renamed TaskListNotifier to TaskMutations to avoid Riverpod codegen name collision
- [01-03]: Freezed 3.x requires abstract class keyword for mixin-based codegen
- [01-03]: CRDT HLC metadata filled with ISO8601 + 'local' nodeId until Phase 4 sync
- [01-03]: Subtask counts computed via left-join in DAO, not denormalized columns
- [01-04]: Renamed TaskDetailNotifier to TaskDetailMutations to avoid Riverpod codegen name collision
- [01-04]: Renamed SubtaskNotifier to SubtaskMutations for consistent naming pattern
- [01-04]: Used @riverpod SelectedTaskId notifier instead of StateProvider (removed in Riverpod 3.x)
- [01-04]: AnimatedSize for panel slide-in rather than SlideTransition
- [01-04]: Clipboard toolbar buttons omitted to avoid experimental API warnings
- [01-05]: AnimatedBuilder + AnimationController for multi-stage completion animation (scale, flash, slide)
- [01-05]: TaskCreationForm as dialog rather than bottom sheet for desktop
- [01-05]: Hide Drift isNull/isNotNull in tests to resolve matcher conflict
- [01-05]: Removed GROUP BY from watchAllTasks — was incorrectly collapsing subtask join rows
- [02-01]: Stub DAOs needed in Task 1 for codegen — database.dart references all DAOs
- [02-01]: ProjectDao uses caseMatch+sum for completed count aggregation
- [02-01]: AreaDao uses asyncExpand for nested stream composition
- [02-01]: TagDao takes explicit CRDT fields in addTagToTask — caller controls HLC
- [02-01]: Fixed intl ^0.19.0 → ^0.20.2 for flutter_localizations compatibility
- [02-03]: chrono_dart ParsedResult.index returns num — cast to int for type safety
- [02-03]: Floating capture v1 uses window_manager bring-to-front (true floating window deferred to v2)
- [02-03]: Graceful hotkey fallback — system hotkey fails silently, in-app shortcuts remain functional

### Pending Todos

None yet.

### Blockers/Concerns

- drift_crdt migration limitations — evaluate custom HLC columns on plain Drift as alternative (Phase 1)
- Flutter Linux launch reliability — smoke-test on 3+ distros before heavy feature work (Phase 1)
- iCloud sync fundamentally unreliable for structured data — CRDT file-per-device pattern required (Phase 4)

## Session Continuity

Last session: 2026-03-07
Stopped at: Completed 02-03-PLAN.md — quick capture with NLP dates + hotkey
Resume file: None
