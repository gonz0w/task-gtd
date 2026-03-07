---
phase: 05-polish-platform-hardening
plan: 01
subsystem: search
tags: [drift, sql, riverpod, freezed, flutter, overlay, keyword-search]

# Dependency graph
requires:
  - phase: 01-foundation-data-model
    provides: database schema (tasks, subtasks, projects, contexts, tags tables)
  - phase: 01-foundation-data-model
    provides: shell page layout with sidebar and content area
provides:
  - SearchDao with UNION ALL cross-entity keyword search
  - SearchResultModel (Freezed) with match position data
  - SearchRepository with min-2-char filtering
  - Riverpod providers (SearchQuery, SearchResults, SearchFocusTrigger)
  - Persistent SearchBarWidget with live filtering
  - SearchResultsPopover with categorized, highlighted results
affects: [05-polish-platform-hardening]

# Tech tracking
tech-stack:
  added: []
  patterns: [overlay popover with CompositedTransformFollower, provider-based focus trigger]

key-files:
  created:
    - lib/core/database/daos/search_dao.dart
    - lib/features/search/domain/search_result_model.dart
    - lib/features/search/data/search_repository.dart
    - lib/features/search/presentation/providers/search_providers.dart
    - lib/features/search/presentation/widgets/search_bar_widget.dart
    - lib/features/search/presentation/widgets/search_results_popover.dart
  modified:
    - lib/core/database/database.dart
    - lib/features/shell/presentation/pages/shell_page.dart

key-decisions:
  - "SearchFocusTrigger counter-increment provider for cross-widget Ctrl+K focus coordination"
  - "CompositedTransformFollower + OverlayEntry for popover positioning anchored to search bar"
  - "UNION ALL single SQL query for all 5 entity types — single DB round-trip"

patterns-established:
  - "Overlay popover pattern: LayerLink + CompositedTransformFollower + OverlayEntry for dropdown UI"
  - "Provider-based focus trigger: Notifier counter increment to trigger widget focus from global shortcuts"

requirements-completed: [SRC-01, SRC-02]

# Metrics
duration: 14min
completed: 2026-03-07
---

# Phase 5 Plan 1: Keyword Search Summary

**Cross-entity keyword search with persistent search bar, UNION ALL SQL queries across 5 entity types, categorized popover results with highlighted matches, and Ctrl+K focus shortcut**

## Performance

- **Duration:** 14 min
- **Started:** 2026-03-07T17:28:56Z
- **Completed:** 2026-03-07T17:43:12Z
- **Tasks:** 2
- **Files modified:** 10

## Accomplishments
- SearchDao executing UNION ALL query across tasks (title + notes), subtasks, projects, contexts, and tags with case-insensitive LIKE matching
- Freezed SearchResultModel with entity type enum, match position data for highlighted rendering
- Persistent SearchBarWidget at top of content area with real-time query updating
- SearchResultsPopover with categorized sections (Tasks, Projects, Contexts, Tags, Subtasks), highlighted matched text via TextSpan, and keyboard/click navigation
- Ctrl+K global shortcut to focus search bar via provider-based focus trigger
- Navigation on result selection: tasks open detail panel, projects/contexts navigate to detail pages

## Task Commits

Each task was committed atomically:

1. **Task 1: Search data layer (DAO, repository, model, providers)** - `3776787` (feat)
2. **Task 2: Search UI — persistent bar with popover results and navigation** - `a3d6898` (feat)

## Files Created/Modified
- `lib/core/database/daos/search_dao.dart` - UNION ALL SQL search across all entity tables
- `lib/features/search/domain/search_result_model.dart` - Freezed model with entity type, match position
- `lib/features/search/data/search_repository.dart` - Repository with match position computation
- `lib/features/search/presentation/providers/search_providers.dart` - SearchQuery, SearchResults, SearchFocusTrigger providers
- `lib/features/search/presentation/widgets/search_bar_widget.dart` - Persistent search bar with overlay management
- `lib/features/search/presentation/widgets/search_results_popover.dart` - Categorized results popover with highlighting
- `lib/core/database/database.dart` - Registered SearchDao in daos list
- `lib/features/shell/presentation/pages/shell_page.dart` - Integrated search bar and Ctrl+K shortcut

## Decisions Made
- Used SearchFocusTrigger counter-increment provider instead of GlobalKey for cross-widget Ctrl+K focus coordination
- CompositedTransformFollower + OverlayEntry pattern for popover positioning (consistent with Flutter overlay best practices)
- Single UNION ALL query for all 5 entity types for efficiency (one DB round-trip)
- Results ordered by exact title match first, then entity type priority (task > project > context > tag > subtask)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Re-registered SearchDao after parallel plan overwrote database.dart**
- **Found during:** Task 2 (Search UI integration)
- **Issue:** Parallel execution of plan 05-02 overwrote database.dart, removing the SearchDao registration from Task 1
- **Fix:** Re-added SearchDao import and daos list entry to database.dart
- **Files modified:** lib/core/database/database.dart
- **Verification:** build_runner regenerated database.g.dart with searchDao accessor; dart analyze passed with no errors
- **Committed in:** a3d6898 (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Fix was essential for SearchDao to be accessible from repository. No scope creep.

## Issues Encountered
None — all features implemented as specified.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Search feature complete and integrated into shell
- Ready for Phase 5 Plan 3 (undo + keyboard shortcuts) which may add shortcuts to the shell
- Ctrl+K shortcut pattern established for future keyboard shortcut expansion

## Self-Check: PASSED

All 7 created files verified present on disk. Both task commits (3776787, a3d6898) verified in git log.

---
*Phase: 05-polish-platform-hardening*
*Completed: 2026-03-07*
