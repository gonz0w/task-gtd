---
phase: 02-gtd-pipeline
plan: 03
subsystem: capture
tags: [chrono_dart, hotkey_manager, nlp-dates, quick-capture, modal-dialog, riverpod]

# Dependency graph
requires:
  - phase: 01-foundation-data-model
    provides: Task model, TaskRepository, database layer
  - phase: 02-gtd-pipeline (plan 01)
    provides: Extended task model with status/projectId/contextId fields
provides:
  - Quick capture dialog with inline NLP date detection
  - DateParser wrapper for chrono_dart date extraction
  - CaptureMutations Riverpod provider for inbox task creation
  - Global hotkey (Ctrl+N) for system-wide capture
  - FloatingCaptureManager for window focus management
affects: [clarify, organize, shell]

# Tech tracking
tech-stack:
  added: [chrono_dart ^2.0.2, hotkey_manager ^0.2.3, intl ^0.19.0]
  patterns: [inline NLP date detection on text change, system-wide hotkey with fallback, floating window management]

key-files:
  created:
    - lib/features/capture/domain/date_parser.dart
    - lib/features/capture/presentation/widgets/quick_capture_dialog.dart
    - lib/features/capture/presentation/providers/capture_providers.dart
    - lib/features/capture/presentation/widgets/floating_capture_window.dart
  modified:
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/main.dart

key-decisions:
  - "chrono_dart index field returns num via ParsedResult interface — cast to int for Dart type safety"
  - "Floating capture v1 uses window_manager bring-to-front rather than separate OS window"
  - "Graceful fallback to in-app shortcuts if system-wide hotkey registration fails"

patterns-established:
  - "DateParser.parse() static method pattern for NLP extraction"
  - "CaptureMutations notifier for fire-and-forget task creation"
  - "System hotkey + CallbackShortcuts dual approach for shortcuts"

requirements-completed: [CAP-01, CAP-02, CAP-03, CAP-04]

# Metrics
duration: 10min
completed: 2026-03-07
---

# Phase 2 Plan 3: Quick Capture Summary

**Todoist-style quick capture dialog with chrono_dart NLP date detection, global Ctrl+N hotkey, and floating window management — tasks land in Inbox in under 3 seconds**

## Performance

- **Duration:** 10 min
- **Started:** 2026-03-07T13:33:59Z
- **Completed:** 2026-03-07T13:44:53Z
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments
- Quick capture dialog with large autofocused title, inline NLP date chip, collapsible optional fields, Enter-to-submit with immediate dismiss
- DateParser wrapper around chrono_dart extracting relative and absolute dates with cleaned title and position indices for highlighting
- System-wide Ctrl+N hotkey via hotkey_manager with in-app Ctrl+Shift+N fallback
- FloatingCaptureManager for bringing app to front on hotkey, restoring window state after capture
- FAB button as visual affordance for capture

## Task Commits

Each task was committed atomically:

1. **Task 1: Build quick capture dialog with inline NLP date detection** - `6fab643` (feat)
2. **Task 2: Register global hotkey and wire capture to shell** - `85d9335` (feat)

## Files Created/Modified
- `lib/features/capture/domain/date_parser.dart` - NLP date extraction wrapper around chrono_dart
- `lib/features/capture/presentation/widgets/quick_capture_dialog.dart` - Zero-friction capture modal with inline date detection
- `lib/features/capture/presentation/providers/capture_providers.dart` - CaptureMutations Riverpod notifier
- `lib/features/capture/presentation/providers/capture_providers.g.dart` - Generated Riverpod provider code
- `lib/features/capture/presentation/widgets/floating_capture_window.dart` - Window focus management for hotkey capture
- `lib/features/shell/presentation/pages/shell_page.dart` - Added global hotkey registration, FAB, in-app shortcuts
- `lib/main.dart` - Hotkey unregisterAll for hot reload safety

## Decisions Made
- **chrono_dart num→int cast:** The `ParsedResult` interface declares `num get index` even though the implementation uses `int` — explicit cast required for type safety
- **Floating capture v1:** True floating window (separate OS window) requires platform-specific code beyond window_manager; v1 brings app to front instead, documented as v2 enhancement
- **Graceful hotkey fallback:** System hotkey registration can fail (Linux requires keybinder-3.0); falls back to in-app shortcuts with a logged warning rather than crashing

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Regenerated stale freezed codegen for TaskModel**
- **Found during:** Task 1 (flutter analyze)
- **Issue:** `task_model.freezed.dart` was stale — task_model.dart had been extended with new fields (projectId, contextId, status, etc.) in plan 02-01 but the freezed file wasn't regenerated
- **Fix:** Ran `build_runner build --delete-conflicting-outputs` which regenerated the freezed file with all new fields
- **Files modified:** lib/features/tasks/domain/task_model.freezed.dart
- **Verification:** `flutter analyze` passes with no errors
- **Committed in:** Pre-existing issue resolved during build_runner run (not committed separately as the generated file was already tracked)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Necessary to resolve build error from stale codegen. No scope creep.

## Review Findings

Review skipped — autonomous plan, will review at phase completion.

## Issues Encountered
None — all libraries resolved correctly, hotkey_manager and chrono_dart APIs worked as documented.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- Capture system complete, ready for inbox clarify workflow (Plan 04)
- Quick capture dialog can be triggered from any screen via Ctrl+N or FAB
- Tasks captured to Inbox with optional NLP-parsed due dates

---
*Phase: 02-gtd-pipeline*
*Completed: 2026-03-07*
