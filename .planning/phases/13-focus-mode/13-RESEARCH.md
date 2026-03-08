# Phase 13: Focus Mode - Research

**Researched:** 2026-03-08
**Domain:** Flutter desktop timer UI, ephemeral state management, task suggestion/filtering
**Confidence:** HIGH

## Summary

Focus Mode is an ephemeral, presentation-layer feature that combines a countdown timer with GTD-aware task suggestion. It requires no new database tables or data layer — all state lives in Riverpod providers and is discarded when the session ends. The core technical challenges are: (1) timer accuracy on desktop where `Timer.periodic` drifts under window throttling, (2) a CustomPainter-based circular timer ring, (3) reusing the Phase 11 filter logic with Eisenhower sorting for task suggestions, and (4) a multi-step wizard UI that takes over the main content area.

The existing codebase provides strong foundations: `engage_providers.dart` already has `applyEngageFilters()` for energy/time filtering, `Eisenhower.fromString()` provides sort priority, `window_manager` is already a dependency for window title updates, and the review wizard page demonstrates the exact pattern for a full-page takeover with step-based navigation. The `wakelock_plus` package needs to be added as a new dependency for screen wake lock.

**Primary recommendation:** Build focus mode as `lib/features/focus/` with domain/ and presentation/ layers only (no data/). Use absolute `DateTime endTime` for the timer, `CustomPainter` for the timer ring, and reuse `applyEngageFilters()` + Eisenhower sort for task suggestions. Route as a new shell branch or overlay that replaces the main content area.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Timer Presentation & Controls
- Timer is subtle/secondary — small ring or linear bar in the top bar/header area, focus is on the task content
- When paused: timer dims and gently pulses to indicate paused state, task content stays visible
- When time reaches 0:00: gentle visual transition, no jarring interruption — timer smoothly switches to count-up overtime mode
- Overtime: timer shows "+1:23" format with an "overtime" label, same color scheme — user works as long as they want
- "Did you finish?" prompt appears only when user clicks "End session", not at 0:00
- System notification when time reaches 0:00 if app is in background, visual transition if in foreground
- Pause/resume is a single toggle button (play/pause icon switch)
- "End session" button always visible alongside timer controls
- Extend timer mid-session: two buttons "+5m" and "+15m" — works both before 0:00 (adds time) and during overtime (resets to countdown from added amount)
- Duration presets: 15m, 25m, 45m, 1h, 2h — custom via slider with 5-minute snaps, range 5min to 3h
- Default duration always 25m (does not remember last used)
- Window title shows remaining countdown time so it's visible in taskbar when minimized
- Wake lock: keep screen awake during active focus session

#### Task Suggestion Flow
- Top pick + short list: app recommends #1 task, shows 3 alternatives below — user confirms or picks another
- Energy level asked at session start with smart default (pre-selected from time-of-day heuristic or last session), user can change
- Each suggestion has a "Not now" / skip button that cycles to the next suggestion
- Suggestion reasons shown: brief tag/label on each task explaining why it's suggested (e.g., "matches energy", "due soon", "fits remaining time")
- On task completion mid-session: brief celebration animation + stats ("Completed in 12 minutes"), then auto-suggest next best task
- No matching tasks fallback: drop filters and show all incomplete tasks, let user pick
- Skip-all fallback: same behavior — show all tasks
- Suggestions dynamically re-filter as time remaining decreases (tasks with estimates > remaining time drop off)
- Two entry points: "Start Focus Session" (gets suggestion flow) OR "Focus on this" from a specific task
- "Focus on this" entry: auto-sets duration from task's time estimate, uses task's energy level if set (otherwise asks)
- "Focus on this" appears as hover-reveal icon on task rows + context menu item

#### Single-Task View Layout
- Full screen takeover — focus mode replaces the main content area entirely
- Task context included: task title, subtask checklist, notes/description, project name, priority badge
- Sidebar collapsed but accessible — hidden by default, can be toggled open if needed
- Distinct visual feel: slightly darker/calmer background, reduced visual noise to signal "focus mode"
- Task swapping: user can swap to a different task freely mid-session, timer keeps running
- Task swap picker shows filtered suggestions (same energy + time-aware filtering)
- Inline notes: collapsible area below subtasks for editing the task's existing notes/description directly
- Session progress tracker: small counter showing tasks completed this session (e.g., "Task 2 of 3")
- "Focus on this" button on task rows: hover-reveal icon in normal task list
- Keyboard shortcuts deferred to Phase 15 (UX Polish)

#### Session Lifecycle
- Start flow: step-by-step wizard — Duration → Energy → Suggestions → Go
- Wizard supports back button to revise previous choices
- "Focus on this" entry bypasses wizard (auto-sets duration + energy from task)
- Finish prompt (on "End session"): three options — Complete / Not yet / Partially
  - Complete: marks task done
  - Not yet: leaves task as-is
  - Partially: leaves task as-is (subtasks already checked off during session)
- Only the current/last task gets the finish prompt — previous tasks were handled when user moved on
- Summary screen: rich summary — total time, tasks completed, tasks worked on, time per task, subtasks checked off, estimated vs actual time comparison
- Summary always shown (no skip/dismiss) when ending normally
- Summary has two buttons: "New Session" and "Back to Tasks"
- Navigation away during session: confirmation prompt ("You have an active focus session. End it?")
- If confirmed navigation away: session ends silently (no summary shown)
- Main entry point: FAB / action button in the toolbar area (not sidebar)

### Agent's Discretion
- Subtask check-off animation/feedback style in focus view
- Exact spacing, typography, and color values for the distinct focus theme
- Loading/transition animations between wizard steps
- Exact celebration animation on task completion
- Timer ring vs linear bar implementation choice
- Progress tracker visual design

### Deferred Ideas (OUT OF SCOPE)
- Keyboard shortcuts for focus mode — Phase 15 (UX Polish)
- Session history / persistence — v2.0
- Focus session statistics over time (streak tracking, total focus hours) — future phase
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| FOC-01 | User can start a time-boxed focus session by selecting a duration (15m, 25m, 45m, 1h, 2h, or custom) | Duration selection wizard step; custom slider with 5-min snaps; Riverpod state for session config; absolute endTime timer pattern |
| FOC-02 | Focus mode suggests tasks that fit the remaining time and match the user's current energy level, sorted by Eisenhower priority | Reuse `applyEngageFilters()` from engage_providers.dart; add Eisenhower sort; time-of-day energy heuristic; suggestion reason tags |
| FOC-03 | User sees a countdown timer during the focus session with pause/resume controls | Absolute endTime DateTime pattern; Timer.periodic for UI refresh only; CustomPainter circular ring; pause stores remaining duration; overtime count-up mode |
| FOC-04 | User can work in a single-task focused view showing only the current task, subtask checklist, and timer | Full-screen takeover pattern (like review wizard); reuse SubtaskList widget; reuse NotesEditor; project name via projectDetailProvider; distinct calmer theme |
| FOC-05 | User sees a completion summary at the end of a focus session showing tasks completed and time spent | Ephemeral session tracking model; summary page pattern from ReviewCompletionView; stats: total time, tasks completed/worked, per-task time, subtasks checked, estimated vs actual |
</phase_requirements>

## Standard Stack

### Core (Already in Project)
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| flutter_riverpod | ^3.2.1 | Ephemeral session state management | Already used project-wide; codegen pattern with @riverpod |
| riverpod_annotation | ^4.0.2 | Code generation for providers | Already used project-wide |
| window_manager | ^0.5.1 | Window title updates (timer countdown in taskbar) | Already a dependency; `windowManager.setTitle()` |
| flutter_local_notifications | ^19.0.0 | System notification at 0:00 when app backgrounded | Already a dependency; used by NotificationService |
| confetti | ^0.8.0 | Celebration animation on task completion | Already used in CelebrationOverlay |
| freezed_annotation | ^3.1.0 | Immutable domain models for session state | Already used project-wide |

### New Dependencies
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| wakelock_plus | ^4.2.0 | Keep screen awake during focus session | Enable on session start, disable on session end. Supports macOS and Linux desktop. Simple API: `WakelockPlus.enable()` / `WakelockPlus.disable()` |

### No External Dependencies Needed
| Capability | Build With | Why Not External |
|------------|------------|-----------------|
| Circular timer ring | CustomPainter + canvas.drawArc | ~50 lines of code; no package worth the dependency for a single arc |
| Timer countdown | DateTime.now() + Timer.periodic(1s) | Built-in Dart; absolute endTime pattern avoids drift |
| Wizard step UI | AnimatedSwitcher + Riverpod state | ReviewWizardPage already demonstrates this pattern |
| Task suggestion sorting | List.sort + Eisenhower.sortPriority | Trivial sort, no external needed |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| CustomPainter for timer | circular_countdown_timer package | Adds dependency for something trivially implementable; less control over styling |
| wakelock_plus | Manual platform channels | wakelock_plus is well-maintained, supports both targets, trivial API |
| Riverpod ephemeral state | flutter_bloc | Project is Riverpod throughout; mixing state management would be inconsistent |

**Installation:**
```bash
flutter pub add wakelock_plus
```

## Architecture Patterns

### Recommended Feature Structure
```
lib/features/focus/
├── domain/
│   ├── focus_session_model.dart       # Freezed: session config + running state
│   ├── focus_task_record.dart         # Freezed: per-task tracking (start time, end time, subtasks done)
│   └── task_suggestion_engine.dart    # Pure function: filter + sort + reason tagging
├── presentation/
│   ├── pages/
│   │   └── focus_session_page.dart    # Full-screen takeover page
│   ├── providers/
│   │   ├── focus_session_providers.dart  # Riverpod: session state, timer, suggestions
│   │   └── focus_session_providers.g.dart
│   └── widgets/
│       ├── focus_wizard.dart          # Duration → Energy → Suggestions → Go
│       ├── focus_timer_ring.dart      # CustomPainter circular timer
│       ├── focus_task_view.dart       # Single-task focused view
│       ├── focus_suggestion_card.dart # Task suggestion with reason tag
│       ├── focus_summary_view.dart    # Session completion summary
│       └── focus_timer_controls.dart  # Play/pause, +5m, +15m, End session
```

No `data/` directory. Sessions are entirely ephemeral — Riverpod state only.

### Pattern 1: Absolute EndTime Timer (CRITICAL)
**What:** Timer uses `DateTime endTime` instead of decrementing a counter. Display computed as `endTime - DateTime.now()` on each tick.
**When to use:** Always, for the focus timer. This is the single most important technical decision.
**Why:** Desktop window managers throttle `Timer.periodic` when windows are unfocused/minimized. macOS App Nap can pause timers entirely. A periodic countdown would drift or freeze. Absolute endTime is immune to drift because it's recalculated from system clock on every UI refresh tick.

```dart
// Focus session state model
@freezed
abstract class FocusSessionState with _$FocusSessionState {
  const factory FocusSessionState({
    required DateTime startTime,
    required DateTime endTime,        // ABSOLUTE — the source of truth
    required bool isPaused,
    Duration? pausedRemaining,        // Stored when pausing
    required String? currentTaskId,
    required String energyLevel,
    required List<FocusTaskRecord> taskHistory,
  }) = _FocusSessionState;
}

// Timer display calculation (runs in Timer.periodic(1 second) callback)
Duration get remaining {
  if (isPaused) return pausedRemaining ?? Duration.zero;
  final diff = endTime.difference(DateTime.now());
  return diff.isNegative ? diff : diff; // Negative = overtime
}

String get displayTime {
  final r = remaining;
  if (r.isNegative) {
    // Overtime: "+1:23"
    final overtime = r.abs();
    return '+${overtime.inMinutes}:${(overtime.inSeconds % 60).toString().padLeft(2, '0')}';
  }
  return '${r.inMinutes}:${(r.inSeconds % 60).toString().padLeft(2, '0')}';
}
```

### Pattern 2: Pause/Resume via Stored Remaining Duration
**What:** When pausing, snapshot `endTime - DateTime.now()` as `pausedRemaining`. When resuming, set new `endTime = DateTime.now() + pausedRemaining`.
**Why:** Pausing can't just stop the periodic timer — endTime would keep advancing. Must store the remaining duration and reconstruct endTime on resume.

```dart
void pause() {
  final remaining = state.endTime.difference(DateTime.now());
  state = state.copyWith(
    isPaused: true,
    pausedRemaining: remaining.isNegative ? Duration.zero : remaining,
  );
}

void resume() {
  final remaining = state.pausedRemaining ?? Duration.zero;
  state = state.copyWith(
    isPaused: false,
    endTime: DateTime.now().add(remaining),
    pausedRemaining: null,
  );
}
```

### Pattern 3: Extend Timer (+5m / +15m)
**What:** Adding time adjusts `endTime` forward. During overtime, sets a new countdown from the added amount.
**Why:** CONTEXT.md specifies extend works both before 0:00 (adds time) and during overtime (resets to countdown).

```dart
void extendTimer(Duration amount) {
  if (state.isPaused) {
    state = state.copyWith(
      pausedRemaining: (state.pausedRemaining ?? Duration.zero) + amount,
    );
  } else {
    final remaining = state.endTime.difference(DateTime.now());
    if (remaining.isNegative) {
      // Overtime: reset to countdown from added amount
      state = state.copyWith(endTime: DateTime.now().add(amount));
    } else {
      // Before 0:00: add time
      state = state.copyWith(endTime: state.endTime.add(amount));
    }
  }
}
```

### Pattern 4: Task Suggestion Engine (Reuses Phase 11)
**What:** Filter tasks by energy + time + context using existing `applyEngageFilters()`, then sort by Eisenhower priority, then attach reason tags.
**Why:** Phase 11 already built the filter logic. Focus mode just adds Eisenhower sort and dynamic time-based re-filtering.

```dart
/// Pure function: suggest tasks for focus mode.
List<SuggestedTask> suggestTasks({
  required List<TaskModel> allNextActions,
  required String energyLevel,
  required Duration remainingTime,
}) {
  // Step 1: Energy filter (reuse engage filter logic)
  final energyFiltered = applyEngageFilters(
    tasks: allNextActions,
    energyFilter: energyLevel,
    timeFilter: remainingTime.inMinutes,
  );

  // Step 2: Sort by Eisenhower priority (Q1 first)
  energyFiltered.sort((a, b) {
    final aQ = Eisenhower.fromString(a.eisenhowerQuadrant).sortPriority;
    final bQ = Eisenhower.fromString(b.eisenhowerQuadrant).sortPriority;
    return aQ.compareTo(bQ);
  });

  // Step 3: Attach suggestion reasons
  return energyFiltered.map((task) => SuggestedTask(
    task: task,
    reasons: _buildReasons(task, energyLevel, remainingTime),
  )).toList();
}

List<String> _buildReasons(TaskModel task, String energy, Duration remaining) {
  final reasons = <String>[];
  if (task.energyLevel == energy) reasons.add('matches energy');
  if (task.estimatedMinutes != null && task.estimatedMinutes! <= remaining.inMinutes) {
    reasons.add('fits remaining time');
  }
  if (task.dueDate != null) {
    final daysUntilDue = task.dueDate!.difference(DateTime.now()).inDays;
    if (daysUntilDue <= 1) reasons.add('due soon');
  }
  final q = Eisenhower.fromString(task.eisenhowerQuadrant);
  if (q == Eisenhower.doFirst) reasons.add('high priority');
  return reasons;
}
```

### Pattern 5: Full-Screen Takeover (Like Review Wizard)
**What:** Focus mode page replaces the main content area as a shell branch. Sidebar can be collapsed but not removed.
**Why:** ReviewWizardPage already demonstrates this exact pattern — full-page content within the shell, with its own navigation logic.

The existing router pattern uses `StatefulShellRoute.indexedStack` with branch indices. Focus mode should be added as a new branch (index 16).

### Pattern 6: Riverpod Codegen (Project Convention)
**What:** All providers use `@riverpod` annotation with code generation (`.g.dart` files).
**Why:** Every feature in the project follows this pattern. `engage_providers.dart`, `habit_providers.dart`, `review_providers.dart` all use `part 'X.g.dart'` with `@riverpod` annotations.

```dart
// Provider pattern used project-wide:
@riverpod
class FocusSession extends _$FocusSession {
  @override
  FocusSessionState? build() => null; // No active session initially

  void start({...}) { ... }
  void pause() { ... }
  void resume() { ... }
  void end() { ... }
}
```

### Anti-Patterns to Avoid
- **Timer.periodic for countdown logic:** NEVER decrement a counter in a periodic callback. Desktop throttling WILL cause drift. The periodic timer is ONLY for triggering UI rebuilds.
- **Auto-completing tasks at timer end:** CONTEXT.md explicitly forbids this. Only prompt on "End session" click.
- **Persisting session state:** Sessions are ephemeral. Don't write to database. Don't persist to settings. Riverpod state only.
- **Blocking focus mode exit:** Navigation away should prompt, but if confirmed, end silently (no summary).
- **Separate data layer:** No repository, no DAO, no database table. This feature reads tasks via existing providers and manages session state in Riverpod only.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Screen wake lock | Platform channel per OS | `wakelock_plus` package | Handles macOS + Linux differences; well-tested; simple API |
| Window title updates | Custom platform code | `windowManager.setTitle()` (already dep) | Already in pubspec.yaml; one-liner API |
| System notifications | Custom notification code | `NotificationService` (already exists) | Reuse existing notification infrastructure from Phase 5 |
| Circular progress arc | External timer widget package | CustomPainter `canvas.drawArc()` | ~50 lines; full styling control; no dependency needed |
| Task filtering | New filter implementation | `applyEngageFilters()` from engage_providers.dart | Already built and tested in Phase 11 |
| Celebration effects | Custom particle system | `CelebrationOverlay` (already exists) | Reuse existing celebration infrastructure from Phase 7 |
| Subtask checklist | Rebuild from scratch | `SubtaskList` widget + `subtaskListProvider` | Already exists with check-off, reorder, animations |
| Notes editing | Rebuild editor | `NotesEditor` widget (flutter_quill) | Already exists in task detail panel |

**Key insight:** This phase has unusually high reuse potential. The filter logic, celebration overlay, notification service, subtask list, notes editor, and window manager are all pre-existing. The genuinely new work is: timer state management, CustomPainter ring, suggestion engine with reason tags, wizard flow, and the focused task view layout.

## Common Pitfalls

### Pitfall 1: Timer Drift on Desktop
**What goes wrong:** Timer.periodic(1s) callback fires late or not at all when window is minimized or unfocused. macOS App Nap aggressively throttles background timers. Linux compositors may do the same.
**Why it happens:** Desktop OS power management deprioritizes background app timers.
**How to avoid:** Use absolute `DateTime endTime`. Display = `endTime - DateTime.now()`. Timer.periodic only triggers `setState()/ref.notifyListeners()`.
**Warning signs:** Timer appears to "jump" or freeze when alt-tabbing away and back.

### Pitfall 2: Auto-Completing Tasks at 0:00
**What goes wrong:** Timer ends and task auto-completes, but user hadn't finished.
**Why it happens:** Natural assumption that timer end = task end.
**How to avoid:** NEVER auto-complete. Timer smoothly transitions to overtime count-up at 0:00. "Did you finish?" only appears when user clicks "End session".
**Warning signs:** Any code path that calls completeTask from a timer callback.

### Pitfall 3: Wake Lock Not Released
**What goes wrong:** Screen stays awake after focus session ends if wake lock isn't properly disabled.
**Why it happens:** Missing cleanup on session end, navigation away, or app close.
**How to avoid:** Disable wake lock in: (1) end session handler, (2) navigation away confirmation, (3) widget dispose method. Use a try/finally or dispose pattern.
**Warning signs:** Screen never turns off after using focus mode.

### Pitfall 4: Window Title Not Restored
**What goes wrong:** Window title stays as "25:00 - TaskGTD" after session ends.
**Why it happens:** Missing cleanup — title update runs on timer tick but restoration forgotten.
**How to avoid:** Restore title in the same places as wake lock cleanup. Store original title or use a constant "TaskGTD" to restore.
**Warning signs:** Taskbar permanently shows countdown after session ends.

### Pitfall 5: Stale Suggestions After Time Passes
**What goes wrong:** Task list still shows 2-hour tasks when only 10 minutes remain.
**Why it happens:** Suggestions computed once at session start and never re-filtered.
**How to avoid:** CONTEXT.md requires dynamic re-filtering as time decreases. Watch remaining time in the suggestion provider and re-filter when time crosses thresholds (e.g., every 5 minutes).
**Warning signs:** Long tasks appearing in suggestions when little time remains.

### Pitfall 6: Session State Lost on Navigation
**What goes wrong:** User accidentally navigates away and loses their session.
**Why it happens:** Shell branch navigation replaces the focus page.
**How to avoid:** Intercept navigation with a confirmation dialog ("You have an active focus session. End it?"). Use `WillPopScope` or router redirect guard. CONTEXT.md specifies: if confirmed, session ends silently (no summary).
**Warning signs:** No confirmation prompt when clicking sidebar items during a session.

### Pitfall 7: Pause State Leaking to Timer Display
**What goes wrong:** Timer shows negative/wrong value after pause/resume because endTime wasn't recalculated.
**Why it happens:** Resume without updating endTime from pausedRemaining.
**How to avoid:** On resume: `endTime = DateTime.now() + pausedRemaining`. On pause: `pausedRemaining = endTime - DateTime.now()`.
**Warning signs:** Timer jumps forward after resuming from a long pause.

## Code Examples

### CustomPainter Circular Timer Ring
```dart
/// Paints a circular progress arc for the focus timer.
///
/// [progress] is 0.0 (empty) to 1.0 (full). Values > 1.0 in overtime
/// show a full ring with overtime indicator styling.
class TimerRingPainter extends CustomPainter {
  const TimerRingPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    this.strokeWidth = 4.0,
    this.isOvertime = false,
  });

  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;
  final bool isOvertime;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - strokeWidth;

    // Background track
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.141592653589793 * progress.clamp(0.0, 1.0);
    final startAngle = -3.141592653589793 / 2; // Start from top

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.isOvertime != isOvertime;
}
```

### Window Title Update Pattern
```dart
// Source: window_manager package docs (Context7)
// Already a dependency: window_manager ^0.5.1

import 'package:window_manager/window_manager.dart';

// Update window title every tick:
void _updateWindowTitle(Duration remaining) {
  final minutes = remaining.inMinutes;
  final seconds = remaining.inSeconds % 60;
  final timeStr = '${minutes}:${seconds.toString().padLeft(2, '0')}';
  windowManager.setTitle('$timeStr - TaskGTD');
}

// Restore on session end:
void _restoreWindowTitle() {
  windowManager.setTitle('TaskGTD');
}
```

### Wake Lock Enable/Disable
```dart
// Source: wakelock_plus package docs (Context7)
import 'package:wakelock_plus/wakelock_plus.dart';

// On session start:
WakelockPlus.enable();

// On session end (and dispose):
WakelockPlus.disable();
```

### System Notification at 0:00
```dart
// Reuse existing NotificationService for timer completion notification.
// This fires when remaining crosses zero while app is backgrounded.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Simple immediate notification (not scheduled — trigger from timer callback):
await _plugin.show(
  'focus_timer_complete'.hashCode,
  'Focus session time is up',
  'You can continue working or end the session',
  notificationDetails,
);
```

### Energy Time-of-Day Heuristic
```dart
/// Returns a smart default energy level based on time of day.
///
/// Morning (6-12): High energy — most people peak in the morning
/// Afternoon (12-17): Medium energy — post-lunch dip
/// Evening (17-22): Low energy — winding down
/// Night (22-6): Low energy — late night
String defaultEnergyForTimeOfDay() {
  final hour = DateTime.now().hour;
  if (hour >= 6 && hour < 12) return 'high';
  if (hour >= 12 && hour < 17) return 'medium';
  return 'low';
}
```

### Router Integration Pattern
```dart
// Add focus mode as a new shell branch (index 16) in app_router.dart:
// 16: Focus
StatefulShellBranch(
  routes: [
    GoRoute(
      path: '/focus',
      pageBuilder: (context, state) => _fadeThroughOrNone(
        context: context,
        state: state,
        child: const FocusSessionPage(),
      ),
    ),
  ],
),
```

## Existing Codebase Integration Points

### Filter Logic Reuse (engage_providers.dart:245-274)
The `applyEngageFilters()` function at `lib/features/engage/presentation/providers/engage_providers.dart:245` accepts a task list, energy filter string, and time filter int. It returns the filtered list. Focus mode should call this directly, then sort by Eisenhower.

### Task Data Available on TaskModel
From `lib/features/tasks/domain/task_model.dart`:
- `energyLevel` (String?: 'high'/'medium'/'low'/null) — for energy matching
- `estimatedMinutes` (int?: minutes/null) — for time fitting
- `eisenhowerQuadrant` (String: 'q1'/'q2'/'q3'/'q4') — for priority sort
- `contextId` (String?) — for context matching
- `subtaskCount` / `subtaskCompleted` (int) — for progress display
- `dueDate` (DateTime?) — for "due soon" reason tag
- `notes` (String) — for inline notes display
- `projectId` (String?) — for project name lookup

### Eisenhower Sort Priority (eisenhower.dart:14-42)
`Eisenhower.fromString(task.eisenhowerQuadrant).sortPriority` returns 0-3 (Q1=0, Q2=1, Q3=2, Q4=3). Use this for sorting suggestions.

### EnergyLevel Enum (energy_level.dart)
`EnergyLevel.fromString()` returns null for unknown values. Has `dbValue`, `label`, `shortLabel`, `icon`, `color`, `darkColor` for display.

### Subtask Providers (subtask_provider.dart)
`subtaskListProvider(taskId)` watches subtasks for a task. `SubtaskMutations` handles toggle/add/delete. Reuse these in the focused task view.

### Task Detail Provider (task_detail_provider.dart)
`taskDetailProvider(taskId)` watches a single task. Use for the focused task view.

### Next Actions Provider (engage_providers.dart)
`nextActionTasksProvider` provides all next-action tasks (pre-sorted by Eisenhower in SQL). This is the source for focus mode suggestions.

### Celebration Overlay (celebration_overlay.dart)
`CelebrationOverlay(tier: CelebrationTier.subtle, child: ...)` wraps content with confetti/glow effects. Use `subtle` tier for task completion in focus mode.

### Notification Service (notification_service.dart)
Existing `NotificationService` with `_plugin.show()` for immediate notifications. Reuse for the 0:00 background notification.

### Review Wizard Pattern (review_wizard_page.dart)
Full-page wizard with step navigation, keyboard handling, AnimatedSwitcher with FadeThroughTransition, completion view with stats. This is the template for the focus wizard and summary view.

### Router Structure (app_router.dart)
`StatefulShellRoute.indexedStack` with branches. Currently 16 branches (0-15). Focus mode adds branch 16. `_fadeThroughOrNone` helper for accessible page transitions.

### Shell Page Layout (shell_page.dart)
`ShellPage` manages sidebar collapse, keyboard shortcuts, and navigation. Focus mode needs to:
1. Optionally collapse sidebar on session start
2. Guard navigation during active session (confirmation dialog)
3. Add "Start Focus" button to toolbar/FAB area

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Timer.periodic countdown | Absolute endTime + periodic refresh | Desktop timer best practice | Eliminates drift on desktop; required per roadmap P5 |
| External timer widget packages | CustomPainter drawArc | Flutter convention | Full style control, no dependency overhead |
| withOpacity() for colors | withValues(alpha:) | Dart 3.x deprecation | Project convention per 10-03 decision |
| Riverpod legacy syntax | @riverpod code generation | Project convention | All providers use codegen pattern |

**Deprecated/outdated:**
- `withOpacity()`: Use `withValues(alpha:)` per project convention (10-03 decision)
- `activeColor` on Switch: Use `activeThumbColor` per 11-02 decision
- `asData?.value?.length`: Use `asData?.value.length` per 11-03 decision

## Open Questions

1. **Navigation guard implementation**
   - What we know: CONTEXT.md says navigation away should prompt "You have an active focus session. End it?"
   - What's unclear: GoRouter's exact mechanism for intercepting branch navigation. `WillPopScope` works for back button but not sidebar clicks.
   - Recommendation: Use a Riverpod provider `isSessionActiveProvider` that the ShellPage checks before calling `goBranch()`. If active, show confirmation dialog first. This is the cleanest approach given the indexedStack architecture.

2. **FAB/Action Button Placement**
   - What we know: CONTEXT.md says "FAB / action button in the toolbar area (not sidebar)"
   - What's unclear: The current app has no FAB (removed in quick task 2). The toolbar is the SearchBarWidget area.
   - Recommendation: Add a "Focus" icon button to the right side of the SearchBarWidget, next to any existing toolbar actions. Alternatively, add it to the sidebar header area. During build, the exact placement will become clear.

3. **Timer tick rate in overtime**
   - What we know: During countdown, 1-second ticks are standard. During overtime, timer keeps counting up.
   - What's unclear: Whether 1-second ticks should continue indefinitely in overtime (resource usage).
   - Recommendation: Continue 1-second ticks in overtime. The Timer.periodic is lightweight (single callback). If the user is in a 2+ hour overtime, it's still only one callback/second. No concern.

## Sources

### Primary (HIGH confidence)
- `/websites/flutter_dev` (Context7) — CustomPainter, drawArc, Canvas API patterns
- `/websites/pub_dev_packages_window_manager` (Context7) — setTitle API, window management
- `/fluttercommunity/wakelock_plus` (Context7) — enable/disable/toggle API, platform support

### Secondary (HIGH confidence — codebase investigation)
- `lib/features/engage/presentation/providers/engage_providers.dart` — filter logic, applyEngageFilters()
- `lib/features/review/presentation/pages/review_wizard_page.dart` — wizard pattern, completion view
- `lib/features/tasks/domain/task_model.dart` — available task fields for filtering
- `lib/features/engage/domain/eisenhower.dart` — sort priority values
- `lib/core/routing/app_router.dart` — router branch structure
- `lib/features/shell/presentation/pages/shell_page.dart` — shell layout, navigation guards
- `lib/core/notifications/notification_service.dart` — notification infrastructure
- `lib/core/widgets/celebration_overlay.dart` — celebration effects

### Tertiary (MEDIUM confidence)
- Desktop timer drift behavior: well-documented in macOS App Nap documentation and Flutter desktop issue tracker. Roadmap P5 note confirms this as known issue.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new libraries except wakelock_plus; all patterns verified against existing codebase and Context7
- Architecture: HIGH — mirrors existing patterns (review wizard, engage filters, Riverpod codegen)
- Pitfalls: HIGH — timer drift is well-documented; other pitfalls derive from explicit CONTEXT.md constraints
- Integration points: HIGH — all reusable code verified by reading actual source files

**Research date:** 2026-03-08
**Valid until:** 2026-04-08 (stable — no fast-moving dependencies)
