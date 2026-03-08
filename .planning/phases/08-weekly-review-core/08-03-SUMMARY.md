---
phase: 08-weekly-review-core
plan: 03
subsystem: review
tags: [review-wizard, pageview, keyboard-navigation, step-indicator, quick-capture, riverpod, live-data]

# Dependency graph
requires:
  - phase: 08-weekly-review-core
    plan: 01
    provides: ReviewSession notifier, activeReviewProvider, ReviewStep enum, ReviewSessionModel
  - phase: 08-weekly-review-core
    plan: 02
    provides: allProjectsHealthProvider, ProjectHealth model
provides:
  - ReviewWizardPage with 5-step guided wizard, keyboard nav, quick capture
  - ReviewStepIndicator horizontal progress indicator
  - ReviewStepContent shared step layout wrapper
  - ReviewInboxStep, ReviewNextActionsStep, ReviewProjectsStep, ReviewWaitingForStep, ReviewSomedayStep
affects: [08-04, review-dashboard, settings-page]

# Tech tracking
tech-stack:
  added: []
  patterns: [animated-switcher-with-fade-through, focus-key-event-handler, step-content-wrapper]

key-files:
  created:
    - lib/features/review/presentation/widgets/review_step_indicator.dart
    - lib/features/review/presentation/widgets/review_step_content.dart
    - lib/features/review/presentation/widgets/review_inbox_step.dart
    - lib/features/review/presentation/widgets/review_next_actions_step.dart
    - lib/features/review/presentation/widgets/review_projects_step.dart
    - lib/features/review/presentation/widgets/review_waiting_for_step.dart
    - lib/features/review/presentation/widgets/review_someday_step.dart
  modified:
    - lib/features/review/presentation/pages/review_wizard_page.dart

key-decisions:
  - "AnimatedSwitcher+FadeThroughTransition over PageView for step transitions — simpler widget tree, no PageController lifecycle"
  - "Focus+onKeyEvent over KeyboardListener for keyboard handling — better integration with Riverpod ref.read"
  - "somedayTasksProvider (section_providers) used for someday step — matches existing WaitingForPage pattern"
  - "Go to Clarify button navigates to /clarify route rather than embedding ClarifyPage inline — simpler, reuses existing flow"

patterns-established:
  - "Focus+onKeyEvent pattern for wizard keyboard shortcuts with Ctrl modifier detection"
  - "AnimatedSwitcher+FadeThroughTransition for step-by-step content transitions"
  - "ReviewStepContent wrapper for consistent step layout (title, description, content, bottom bar)"

requirements-completed: [REV-01, REV-02, REV-03]

# Metrics
duration: 7min
completed: 2026-03-07
---

# Phase 8 Plan 3: Review Wizard UI Summary

**Full-page 5-step guided weekly review wizard with AnimatedSwitcher+FadeThroughTransition step transitions, keyboard navigation (PgUp/PgDown/Enter/Escape/Ctrl+N), horizontal step indicator, in-review quick capture, and live Riverpod data for each step's content**

## Performance

- **Duration:** 7 min
- **Started:** 2026-03-08T00:51:06Z
- **Completed:** 2026-03-08T00:58:22Z
- **Tasks:** 2
- **Files modified:** 8 (7 created, 1 modified)

## Accomplishments
- Complete review wizard page replacing placeholder stub with full implementation
- 5-step guided flow: Empty Inbox, Review Next Actions, Review Projects, Review Waiting For, Review Someday/Maybe
- Keyboard navigation: PgUp/PgDown/Arrow for step movement, Enter to complete step, Escape to exit, Ctrl+N for quick capture
- Horizontal step progress indicator with completed/current/upcoming visual states
- Step content wrapper with consistent layout, title, description, and "Mark Complete" button with check animation
- Grand celebration overlay with confetti and stats summary on all-steps completion
- Session persistence: creates new session or restores active session for resume-later
- Each step watches live Riverpod providers for real-time data updates
- Projects step groups by health status with coral/amber/green indicators
- Waiting-for step shows age highlighting (>14d amber, >30d coral)

## Task Commits

Each task was committed atomically:

1. **Task 1: Review wizard page with PageView, keyboard navigation, step indicator, and quick capture** - `2826949` (feat)
2. **Task 2: Five review step content widgets with live data** - `29946e6` (feat)

## Files Created/Modified
- `lib/features/review/presentation/pages/review_wizard_page.dart` - Full wizard page replacing placeholder (ConsumerStatefulWidget, Focus+onKeyEvent, AnimatedSwitcher, CelebrationOverlay)
- `lib/features/review/presentation/widgets/review_step_indicator.dart` - Horizontal 5-circle progress indicator with connecting lines and step titles
- `lib/features/review/presentation/widgets/review_step_content.dart` - Shared step layout wrapper with title/description/complete button/step counter
- `lib/features/review/presentation/widgets/review_inbox_step.dart` - Step 1: inbox count, task list preview, "Go to Clarify" button
- `lib/features/review/presentation/widgets/review_next_actions_step.dart` - Step 2: next actions with complete/defer actions
- `lib/features/review/presentation/widgets/review_projects_step.dart` - Step 3: projects grouped by health status with progress bars
- `lib/features/review/presentation/widgets/review_waiting_for_step.dart` - Step 4: waiting-for items with age highlighting and follow-up/resolve actions
- `lib/features/review/presentation/widgets/review_someday_step.dart` - Step 5: someday items with promote/delete actions

## Decisions Made
1. **AnimatedSwitcher+FadeThroughTransition over PageView**: Simpler widget tree without PageController lifecycle management; FadeThroughTransition provides smooth 300ms transitions consistent with existing page_transitions.dart pattern
2. **Focus+onKeyEvent over KeyboardListener**: Better integration with Riverpod ref.read in state; onKeyEvent returns KeyEventResult for proper event handling chain
3. **somedayTasksProvider for someday step**: Uses existing section_providers.dart rather than taskListProvider(section: 'someday'), matching WaitingForPage pattern
4. **Go to Clarify navigation over inline embedding**: Navigates to /clarify route using context.go() rather than embedding ClarifyPage inline — simpler, reuses existing flow, and step auto-updates when user returns because it watches live providers

## Deviations from Plan

### Design Decisions

**1. AnimatedSwitcher+FadeThroughTransition instead of PageView**
- **Plan specified:** PageView.builder with NeverScrollableScrollPhysics + SharedAxisTransition
- **Implementation:** AnimatedSwitcher with FadeThroughTransition and keyed ValueKey per step
- **Reason:** Simpler architecture — no PageController lifecycle, no physics management. AnimatedSwitcher with keyed children achieves the same smooth transition effect with less code. FadeThroughTransition from the same animations package provides clean step-to-step transitions.

**2. Used existing route for review wizard**
- **Plan assumed:** Creating a new page that needed routing
- **Implementation:** Replaced the existing placeholder ReviewWizardPage (from 08-04 pre-registration) with full implementation
- **Reason:** Route and sidebar integration already existed from 08-04's forward-looking route stub

---

**Total deviations:** 2 design decisions
**Impact on plan:** Both are implementation detail choices that achieve the same UX goals. No scope reduction.

## Issues Encountered
None — all analysis passed with 0 issues, build succeeded on first attempt.

## User Setup Required
None — no external service configuration required.

## Next Phase Readiness
- Review wizard UI complete, all 5 step content widgets rendering live data
- Route already registered at /review (from 08-04 pre-registration)
- Sidebar item with review due badge ready for 08-04 integration
- Ready for settings page review day picker (08-04)

## Self-Check: PASSED

All 8 files verified present. Both task commits (2826949, 29946e6) verified in git log.

---
*Phase: 08-weekly-review-core*
*Completed: 2026-03-07*
