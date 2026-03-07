---
phase: 02-gtd-pipeline
plan: 05
subsystem: tasks
tags: [rrule, recurrence, recurring-tasks, rfc5545, natural-language]

requires:
  - phase: 02-gtd-pipeline/01
    provides: Tasks table with recurrenceRule and recurrenceType columns, TaskDao, SubtaskDao
  - phase: 01-foundation-data-model/04
    provides: TaskDetailPanel, TaskDetailMutations, task detail editing pattern

provides:
  - RecurrenceType enum with DB string conversion
  - RecurrenceDisplay helper (RRULE → human-readable text)
  - RecurrenceEngine with calculateNextOccurrence (fixed + afterCompletion modes)
  - Natural language recurrence parser (e.g., "every Monday" → RRULE)
  - completeRecurringTask in TaskRepository (auto-creates next instance with subtask reset)
  - RecurrencePicker widget with NL input, structured frequency/interval/day picker, type toggle, preview
  - Recurrence indicator in task rows (repeat icon + schedule text)
  - Repeat section in task detail panel

affects: [02-06, 02-07]

tech-stack:
  added: [rrule ^0.2.18]
  patterns: [RRULE-based recurrence with RFC 5545, natural language to structured rule conversion, auto-instance creation on task completion]

key-files:
  created:
    - lib/features/tasks/domain/recurrence_model.dart
    - lib/features/tasks/domain/recurrence_engine.dart
    - lib/features/tasks/presentation/widgets/recurrence_picker.dart
  modified:
    - pubspec.yaml
    - lib/features/tasks/data/task_repository.dart
    - lib/features/tasks/presentation/providers/task_list_provider.dart
    - lib/features/tasks/presentation/providers/task_detail_provider.dart
    - lib/features/tasks/presentation/widgets/task_row.dart
    - lib/features/tasks/presentation/widgets/task_detail_panel.dart

key-decisions:
  - "Used rrule package's class-based Frequency (not enum) — required if/else pattern instead of switch expressions for exhaustiveness"
  - "RecurrenceEngine.parseNaturalLanguage is regex-based for common patterns, not full NLP — handles 'every Monday', 'every 2 weeks', 'daily', 'first of month', etc."
  - "After-completion mode uses simple interval addition from completion time rather than RRULE instance generation"
  - "Recurrence picker uses AnimatedSize for expand/collapse in detail panel — consistent with existing panel patterns"

patterns-established:
  - "RRULE string as canonical recurrence representation — stored in DB, displayed via RecurrenceDisplay helper"
  - "Auto-instance creation pattern: complete task → engine calculates next date → new task with same fields + reset subtasks"
  - "Natural language → structured picker sync: NL input auto-fills structured picker controls"

requirements-completed: [TSK-04]

duration: 11min
completed: 2026-03-07
---

# Phase 2 Plan 05: Recurring Tasks Engine Summary

**RRULE-based recurring tasks with fixed/after-completion modes, natural language parser, structured picker UI, auto-instance creation on completion with subtask reset, and visible schedule indicators in task rows**

## Performance

- **Duration:** 11 min
- **Started:** 2026-03-07T13:47:58Z
- **Completed:** 2026-03-07T13:59:22Z
- **Tasks:** 2
- **Files modified:** 10

## Accomplishments
- Complete recurrence engine supporting both fixed-schedule and after-completion modes via RFC 5545 RRULE strings
- Natural language parser converts common expressions ("every Monday", "every 2 weeks", "daily", "first of month") to RRULE strings
- Task completion auto-creates next recurring instance with correct due date and all subtasks reset (unchecked)
- Structured recurrence picker with frequency selector, interval input, weekly day chips, monthly day picker, type toggle, and next-3-dates preview
- Recurrence indicator in task rows showing repeat icon with human-readable schedule text
- Repeat section wired into task detail panel as expandable editor

## Task Commits

Each task was committed atomically:

1. **Task 1: Create recurrence model, engine, and integrate with task completion** - `fcd5e1e` (feat)
2. **Task 2: Build recurrence picker UI and schedule display in task rows** - `b2c761e` (feat)

## Files Created/Modified
- `lib/features/tasks/domain/recurrence_model.dart` — RecurrenceType enum + RecurrenceDisplay RRULE→text helper
- `lib/features/tasks/domain/recurrence_engine.dart` — calculateNextOccurrence, parseNaturalLanguage, previewOccurrences
- `lib/features/tasks/presentation/widgets/recurrence_picker.dart` — Full recurrence picker widget with NL input, structured controls, type toggle, preview
- `lib/features/tasks/data/task_repository.dart` — completeRecurringTask (creates next instance + copies subtasks)
- `lib/features/tasks/presentation/providers/task_list_provider.dart` — completeTask now detects recurring tasks
- `lib/features/tasks/presentation/providers/task_detail_provider.dart` — updateRecurrence method added
- `lib/features/tasks/presentation/widgets/task_row.dart` — Recurrence indicator (repeat icon + schedule text)
- `lib/features/tasks/presentation/widgets/task_detail_panel.dart` — Repeat section with expandable picker
- `pubspec.yaml` — Added rrule ^0.2.18 dependency

## Decisions Made
- **rrule Frequency class**: The rrule package uses a class-based Frequency (not Dart enum), requiring if/else chains instead of switch expressions for exhaustiveness checking.
- **NL parser scope**: Regex-based parser handles common patterns from CONTEXT.md ("every Monday", "first of month", "every 2 weeks"). Not a full NLP system — covers GTD common cases.
- **After-completion calculation**: Uses simple interval addition from DateTime.now() rather than RRULE instance generation, since the reference point is "now" not a calendar anchor.
- **Expandable picker**: RecurrencePicker is embedded in task detail panel as a collapsible section using AnimatedSize, consistent with existing panel UI patterns.

## Deviations from Plan

None — plan executed exactly as written.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- Recurring task completion flow ready for integration with Logbook (Plan 02-06) — completed recurring tasks go to logbook, new instances appear in active lists
- Recurrence picker available for drag-and-drop and project detail views (Plan 02-07)
- All 30 existing database tests pass — zero regressions

---
*Phase: 02-gtd-pipeline*
*Completed: 2026-03-07*
