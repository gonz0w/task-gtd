---
phase: 07-transitions-motion
plan: 03
subsystem: core-widgets, empty-states, celebrations
tags: [empty-state, celebration, animation, confetti, warm-ui]
dependency_graph:
  requires: [07-01, 07-02]
  provides: [EmptyStateView, CelebrationOverlay, CelebrationTier]
  affects: [task_list_page, logbook_page, someday_page, waiting_for_page, next_actions_page, context_view_page, project_detail_page, inbox_zero_celebration]
tech_stack:
  added: []
  patterns: [reusable-widget-extraction, tiered-animation-system, reduce-motion-respect, ref-listen-transition-detection]
key_files:
  created:
    - lib/core/widgets/empty_state.dart
    - lib/core/widgets/celebration_overlay.dart
  modified:
    - lib/features/tasks/presentation/pages/task_list_page.dart
    - lib/features/tasks/presentation/pages/logbook_page.dart
    - lib/features/tasks/presentation/pages/someday_page.dart
    - lib/features/tasks/presentation/pages/waiting_for_page.dart
    - lib/features/engage/presentation/pages/next_actions_page.dart
    - lib/features/engage/presentation/pages/context_view_page.dart
    - lib/features/projects/presentation/pages/project_detail_page.dart
    - lib/features/clarify/presentation/widgets/inbox_zero_celebration.dart
decisions:
  - Warm amber icon at 60% opacity (light) / 70% opacity (dark) for empty states
  - Section-aware empty state helper (_emptyStateForSection) for task_list_page inbox vs generic
  - CelebrationOverlay uses TweenSequence for glow pulse (fade-in 40%, fade-out 60%)
  - Project celebration uses _hasReceivedInitialProgress flag to skip first emission
  - Confetti colors use warm palette (amber, coral, success green, amber-light, warning)
metrics:
  duration: 7 min
  completed: 2026-03-07
---

# Phase 7 Plan 3: Consistent Warm Empty States + Tiered Celebration Effects Summary

Reusable EmptyStateView with warm amber icons + per-view CONTEXT.md copy across all 8 views, plus 3-tier CelebrationOverlay (glow pulse, confetti infrastructure) for inbox zero and project complete milestones.

## What Was Built

### Task 1: EmptyStateView + All-View Migration

Created `lib/core/widgets/empty_state.dart` (84 lines) — a reusable `EmptyStateView` widget with:
- Warm amber icon at 48px, isDark-aware opacity (60% light / 70% dark)
- Title text (titleMedium, textSecondary/darkTextSecondary)
- Subtitle text (bodySmall, textHint/darkTextHint, center-aligned)

Replaced 7 private `_EmptyState` classes across all views with `EmptyStateView` using exact CONTEXT.md copy:

| View | Icon | Title | Subtitle |
|------|------|-------|----------|
| Inbox (task_list_page) | inbox_rounded | All clear! | Your inbox is empty. |
| Generic (task_list_page) | check_circle_outline_rounded | No tasks yet | Add a task below to get started. |
| Next Actions | playlist_play_rounded | No next actions | Time to review your projects. |
| Context View | label_outline_rounded | No tasks in this context | Tasks with this context will appear here. |
| Waiting For | hourglass_empty_rounded | Nothing waiting | Everything's in your hands. |
| Someday/Maybe | lightbulb_outline_rounded | No someday items | Capture ideas you're not ready to commit to. |
| Logbook | auto_stories_rounded | No completed tasks yet | Your accomplishments will appear here. |
| Project Detail | folder_open_rounded | No tasks in this project | Add tasks to get started. |

### Task 2: CelebrationOverlay + Tier 1/2 Integration

Created `lib/core/widgets/celebration_overlay.dart` (193 lines) — a reusable `CelebrationOverlay` widget with 3 tiers:

- **Subtle (tier 1):** Warm glow pulse at 5% opacity, 500ms — used by inbox zero
- **Medium (tier 2):** Warm glow pulse at 8% opacity, 700ms — used by project complete
- **Grand (tier 3):** Warm glow at 10% opacity + confetti burst via `ConfettiWidget` — infrastructure ready for Phase 8 weekly review

Implementation details:
- `TweenSequence` glow animation: fade-in (40% weight, easeIn) → fade-out (60% weight, easeOut)
- Confetti uses warm color palette: amber, coral, success green, amber-light, warning
- `IgnorePointer` on overlay to allow interaction with child beneath
- `MediaQuery.disableAnimations` check skips celebration when reduce-motion is active
- `onComplete` callback fires after tier-appropriate delay (800ms/1000ms/2500ms)

**Inbox zero upgrade:** Wrapped existing checkmark animation in `CelebrationOverlay(tier: subtle)`. Kept existing 2.5s auto-navigate behavior.

**Project complete celebration:** Added `ref.listen` on `projectProgressProvider` to detect transition from <100% to 100%. Uses `_hasReceivedInitialProgress` flag to skip first emission (prevents celebrating on page load when already complete). Celebration auto-dismisses via `onComplete` callback.

## Commits

| # | Hash | Message |
|---|------|---------|
| 1 | c621e0f | feat(07-03): create EmptyStateView and replace all per-view empty states |
| 2 | ff5102c | feat(07-03): add CelebrationOverlay with tiered celebrations |

## Deviations from Plan

None — plan executed exactly as written.

## Verification

- ✅ `grep -r "_EmptyState" lib/features/` — 0 results (all private classes removed)
- ✅ All 8 views import and use EmptyStateView with per-view icons/copy
- ✅ CelebrationOverlay widget exists with 3 tiers (subtle/medium/grand)
- ✅ Inbox zero uses CelebrationOverlay tier 1
- ✅ Project detail detects transition to 100% and triggers tier 2
- ✅ Confetti package imported and configured for tier 3
- ✅ Reduce-motion respected via MediaQuery.disableAnimations
- ✅ `lib/core/widgets/empty_state.dart` — 84 lines (≥40 min required)
- ✅ `lib/core/widgets/celebration_overlay.dart` — 193 lines (≥60 min required)

## Self-Check: PASSED

All created files exist, all commit hashes verified in git log.
