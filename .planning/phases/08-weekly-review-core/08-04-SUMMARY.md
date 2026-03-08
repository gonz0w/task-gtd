---
phase: 08-weekly-review-core
plan: 04
subsystem: ui, routing, settings
tags: [go_router, sidebar, riverpod, settings, review-badge, weekly-review]

# Dependency graph
requires:
  - phase: 08-weekly-review-core
    provides: ReviewWizardPage (08-03), review providers and data layer (08-01)
provides:
  - Review route at /review registered as StatefulShellBranch index 10
  - Review sidebar item with warm amber dot badge when review is due
  - Review Day dropdown in Settings page (Monday–Sunday, default Sunday)
  - settingsReviewDay provider and ReviewDayMutations notifier
affects: [review-wizard-ui, settings, navigation]

# Tech tracking
tech-stack:
  added: []
  patterns: [dot badge (non-count) sidebar indicator, settings section with dropdown]

key-files:
  created: []
  modified:
    - lib/core/routing/app_router.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/settings/presentation/pages/settings_page.dart
    - lib/features/settings/presentation/providers/settings_providers.dart

key-decisions:
  - "Review at sidebar branch index 10 — shifts Projects→11, Areas→12, Settings→13"
  - "Warm amber 8px dot badge (not count) for review due indicator"
  - "Review Day dropdown uses DropdownButtonFormField with initialValue (Flutter 3.41 API)"
  - "settingsReviewDay provider separate from review_providers.dart reviewDay to avoid circular import"

patterns-established:
  - "Dot badge pattern: _ReviewSidebarItemLayout with Container(shape: BoxShape.circle) for non-count indicators"
  - "Settings section pattern: titleMedium header + dropdown + bodySmall help text below"

requirements-completed: [REV-01, REV-04]

# Metrics
duration: 7min
completed: 2026-03-07
---

# Phase 8 Plan 4: App Integration Summary

**Review wizard wired into sidebar at index 10 with warm amber due-badge, go_router branch, and Settings Review Day dropdown defaulting to Sunday**

## Performance

- **Duration:** 7 min
- **Started:** 2026-03-08T00:51:12Z
- **Completed:** 2026-03-08T00:58:00Z
- **Tasks:** 1 of 2 (Task 2 is human verification checkpoint)
- **Files modified:** 7 (5 source + 2 generated)

## Accomplishments
- Review wizard accessible at /review via sidebar item at index 10
- Sidebar shows warm amber 8px dot when isReviewDueProvider emits true
- Settings page has Weekly Review section with Review Day dropdown (Monday–Sunday, default Sunday)
- All 14 branch indices consistent across router, sidebar, and shell page

## Task Commits

Each task was committed atomically:

1. **Task 1: Register review route, add sidebar item with due badge, add review day setting** - `a95a762` (feat)
2. **Task 2: Visual verification of complete weekly review flow** - PENDING (checkpoint:human-verify)

## Files Created/Modified
- `lib/core/routing/app_router.dart` - Added Review StatefulShellBranch at index 10, updated branch mapping comments
- `lib/features/shell/presentation/widgets/sidebar.dart` - Added _ReviewSidebarItem with warm amber dot badge, updated Settings to index 13
- `lib/features/shell/presentation/pages/shell_page.dart` - Updated Settings shortcut from branch 12 to 13
- `lib/features/settings/presentation/pages/settings_page.dart` - Added Weekly Review section with _ReviewDaySelector dropdown
- `lib/features/settings/presentation/providers/settings_providers.dart` - Added settingsReviewDay provider and ReviewDayMutations notifier
- `lib/core/routing/app_router.g.dart` - Regenerated codegen
- `lib/features/settings/presentation/providers/settings_providers.g.dart` - Regenerated codegen

## Decisions Made
- Review at sidebar branch index 10 — after Clarify (9), before Projects (11). This shifts Projects→11, Areas→12, Settings→13.
- Warm amber 8px circle dot badge (not count) for review due indicator — per plan spec, visually distinct from count badges used on Inbox/Someday/etc.
- DropdownButtonFormField with `initialValue` (not deprecated `value`) per Flutter 3.41 API.
- Created `settingsReviewDayProvider` in settings_providers.dart rather than reusing `reviewDayProvider` from review_providers.dart — avoids cross-feature coupling in settings page imports.

## Deviations from Plan

None — plan executed exactly as written.

## Issues Encountered
- 08-03 parallel execution was still in progress when this plan started — some step widget files were created mid-execution. The review_wizard_page.dart and step widgets appeared during build_runner codegen, enabling successful compilation without needing stubs.

## User Setup Required
None — no external service configuration required.

## Next Phase Readiness
- Task 2 (human verification) pending — full end-to-end review flow needs visual verification
- All Phase 8 code is integrated: data layer (08-01), project health (08-02), wizard UI (08-03), app wiring (08-04)
- Ready for human verification of the complete weekly review feature

## Self-Check: PASSED

All 5 modified source files verified present. Task 1 commit (a95a762) verified in git log. Task 2 (human-verify checkpoint) pending.

---
*Phase: 08-weekly-review-core*
*Completed: 2026-03-07 (Task 1 only — Task 2 awaiting human verification)*
