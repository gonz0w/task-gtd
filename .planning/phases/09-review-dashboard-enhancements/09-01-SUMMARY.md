---
phase: 09-review-dashboard-enhancements
plan: 01
subsystem: review
tags: [riverpod, streak, providers, freezed, drift]

# Dependency graph
requires:
  - phase: 08-weekly-review-core
    provides: ReviewSessionModel, ReviewRepository, ReviewDao, review_providers
provides:
  - computeStreak() method on ReviewRepository returning current and best streak
  - duration computed getter on ReviewSessionModel
  - getAllCompletedSessions() query on ReviewDao
  - reviewStreakProvider (Riverpod async provider)
  - lastCompletedReviewProvider (Riverpod async provider)
affects: [09-02, review-dashboard-ui]

# Tech tracking
tech-stack:
  added: []
  patterns: [record-return-type-provider, activeReview-invalidation-pattern]

key-files:
  created: []
  modified:
    - lib/features/review/data/review_repository.dart
    - lib/features/review/domain/review_session_model.dart
    - lib/core/database/daos/review_dao.dart
    - lib/features/review/presentation/providers/review_providers.dart
    - lib/features/review/presentation/providers/review_providers.g.dart

key-decisions:
  - "Streak uses running counter with separate current/best tracking — current breaks on first gap, best tracks max across all runs"
  - "Both new providers watch activeReviewProvider for automatic invalidation when a review completes"

patterns-established:
  - "Record return type pattern: Dart 3.x record ({int current, int best}) supported by Riverpod codegen"
  - "activeReview invalidation: watching activeReviewProvider triggers re-evaluation when review state changes"

requirements-completed: [REV-05, REV-06, REV-07]

# Metrics
duration: 3min
completed: 2026-03-08
---

# Phase 09 Plan 01: Streak Computation & Dashboard Data Providers Summary

**Streak computation with 7-day tolerance window on ReviewRepository, duration getter on ReviewSessionModel, and reviewStreakProvider + lastCompletedReviewProvider Riverpod providers with activeReview invalidation**

## Performance

- **Duration:** 3 min
- **Started:** 2026-03-08T02:29:14Z
- **Completed:** 2026-03-08T02:32:28Z
- **Tasks:** 2
- **Files modified:** 5 (0 created, 5 modified)

## Accomplishments
- ReviewSessionModel.duration computed getter for review session elapsed time
- ReviewRepository.computeStreak() with 7-day tolerance, tracking current and best streaks
- ReviewDao.getAllCompletedSessions() one-shot query for streak computation
- reviewStreakProvider and lastCompletedReviewProvider with activeReview invalidation pattern

## Task Commits

Each task was committed atomically:

1. **Task 1: Add streak computation to ReviewRepository and duration getter to ReviewSessionModel** - `019c44b` (feat)
2. **Task 2: Add reviewStreakProvider and lastCompletedReviewProvider to review_providers.dart** - `1362842` (feat)

## Files Created/Modified
- `lib/features/review/domain/review_session_model.dart` - Added `duration` computed getter (completedAt - startedAt)
- `lib/features/review/data/review_repository.dart` - Added `computeStreak()` method with 7-day gap tolerance, imported dart:math
- `lib/core/database/daos/review_dao.dart` - Added `getAllCompletedSessions()` query returning all completed sessions DESC
- `lib/features/review/presentation/providers/review_providers.dart` - Added reviewStreakProvider and lastCompletedReviewProvider
- `lib/features/review/presentation/providers/review_providers.g.dart` - Codegen output for new providers

## Decisions Made
- Streak algorithm tracks running streak separately from current streak — current streak counts from most recent backward until first gap, best streak is the maximum running streak found anywhere in session history
- Both new providers watch `activeReviewProvider` to automatically invalidate and re-evaluate when a review session transitions from active to completed

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered
None — all codegen, analysis, and build passed cleanly.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Streak data and last completed review accessible via Riverpod providers, ready for dashboard UI consumption (09-02)
- Review aggregate data (inbox, overdue, stale, waiting-for) already available from Phase 8 providers
- All providers codegen cleanly and build successfully

## Self-Check: PASSED
