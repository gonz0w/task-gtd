---
phase: 08-weekly-review-core
plan: 02
subsystem: review
tags: [project-health, review-aggregates, health-indicators, riverpod, freezed]
dependency_graph:
  requires: [project_providers, task_list_provider]
  provides: [project_health_providers, review_aggregate_providers]
  affects: [project_detail_page]
tech_stack:
  added: []
  patterns: [freezed-computed-getters, derived-riverpod-providers, keepAlive-notifier]
key_files:
  created:
    - lib/features/review/domain/project_health.dart
    - lib/features/review/domain/project_health.freezed.dart
    - lib/features/review/domain/review_aggregate_data.dart
    - lib/features/review/domain/review_aggregate_data.freezed.dart
    - lib/features/review/presentation/providers/project_health_providers.dart
    - lib/features/review/presentation/providers/project_health_providers.g.dart
    - lib/features/review/presentation/providers/review_aggregate_providers.dart
    - lib/features/review/presentation/providers/review_aggregate_providers.g.dart
  modified:
    - lib/features/projects/presentation/pages/project_detail_page.dart
decisions:
  - ProjectHealth computed from existing providers only (no new DB queries)
  - Healthy status hidden on project detail page for clean look (only stalled/needs_action shown)
  - ReviewAggregateData in separate domain file for clean separation
  - ReviewAggregates uses keepAlive Notifier pattern for persistent review data
metrics:
  duration: 5 min
  completed: 2026-03-07
---

# Phase 08 Plan 02: Project Health Indicators & Review Aggregates Summary

ProjectHealth Freezed model with computed healthStatus/progress getters; derived Riverpod providers for per-project and all-projects health; ReviewAggregates keepAlive provider for system-wide inbox/overdue/stale/waitingFor counts; coral+amber health badges on project detail page.

## What Was Built

### Task 1: ProjectHealth model, project health providers, and review aggregate providers
**Commit:** 53f47eb

- **ProjectHealth** Freezed model (`lib/features/review/domain/project_health.dart`): fields for projectId, projectName, hasNextAction, totalTasks, completedTasks, stalledDays, isRecentlyActive. Computed `healthStatus` getter returns 'needs_action'/'stalled'/'healthy'. Computed `progress` getter (0.0-1.0).
- **projectHealthProvider** (`project_health_providers.dart`): Stream provider that combines projectDetail, projectNextAction, and projectTasks to derive health per project. No new DB queries — entirely derived from existing Riverpod providers.
- **allProjectsHealthProvider**: Future provider that computes health for all projects, sorted by severity (needs_action first, stalled second, healthy last).
- **ReviewAggregateData** Freezed model (`review_aggregate_data.dart`): inboxCount, overdueCount, staleProjectCount, waitingForCount, oldestWaitingForDays.
- **ReviewAggregates** keepAlive Notifier (`review_aggregate_providers.dart`): Watches inboxCount, taskList (next_action section for overdue), allProjectsHealth, and taskList (waiting_for section) to compute system-wide health metrics.

### Task 2: Display project health indicators on project detail page
**Commit:** d4145de

- Added `_buildHealthIndicator` method to `_ProjectDetailPageState` that watches `projectHealthProvider(projectId)`.
- Health indicator placed below progress bar in the header section.
- **Healthy**: no indicator shown (clean look — only surfaces problems).
- **Needs action** (coral dot): "Needs next action" in `AppColors.warmCoral`.
- **Stalled** (amber dot): "Stalled ({days}d)" in `AppColors.warning`.
- Styled at 12px with colored dot (8px circle) + warm colored text. Subtle, informative but not dominant.
- Wrapped in `AsyncValue.when` for graceful loading/error handling.

## Verification Results

- `dart run build_runner build --delete-conflicting-outputs` — ✅ exits 0, generated all `.g.dart` and `.freezed.dart` files
- `dart analyze lib/features/review/` — ✅ 0 issues
- `dart analyze lib/features/projects/presentation/pages/project_detail_page.dart` — ✅ only pre-existing info-level lint (eol_at_end_of_file)
- `flutter build linux --debug` — ✅ builds successfully
- Generated files verified: `project_health_providers.g.dart`, `review_aggregate_providers.g.dart`, `project_health.freezed.dart`, `review_aggregate_data.freezed.dart`

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed omit_local_variable_types lint in review_aggregate_providers.dart**
- **Found during:** Task 1 verification
- **Issue:** `int oldestWaitingForDays = 0` triggered `omit_local_variable_types` lint
- **Fix:** Changed to `var oldestWaitingForDays = 0`
- **Files modified:** `lib/features/review/presentation/providers/review_aggregate_providers.dart`
- **Commit:** 53f47eb

**2. Design decision: ReviewAggregateData as separate domain file**
- **Plan suggested:** "in the same file or a separate domain file — agent's discretion"
- **Decision:** Created `review_aggregate_data.dart` as separate domain file for clean separation matching existing pattern (ReviewSessionModel has its own file)

**3. Design decision: Healthy status hidden on project detail page**
- **Plan suggested:** "Show a subtle green dot + 'Healthy' text in muted style (or omit entirely for clean look — agent's discretion)"
- **Decision:** Omit entirely for clean look — health indicators only surface problems, keeping the UI clean when projects are healthy

## Decisions Made

1. **No new DB queries**: All health data derived from existing Riverpod providers (projectDetail, projectNextAction, projectTasks, inboxCount, taskList)
2. **Healthy status hidden**: Clean look — only stalled/needs_action shown on project detail page
3. **ReviewAggregateData in separate file**: Follows existing pattern of one Freezed model per file
4. **stalledDays computed from completedAt/createdAt**: Uses most recent task activity date as proxy for project activity

## Self-Check: PASSED

All 9 files verified present. Both commits (53f47eb, d4145de) verified in git log.
