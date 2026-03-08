import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/focus/domain/focus_session_model.dart';
import 'package:task_gtd/features/focus/domain/focus_task_record.dart';
import 'package:task_gtd/features/focus/domain/task_suggestion_engine.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';

part 'focus_session_providers.g.dart';

/// Manages the complete focus session lifecycle.
///
/// State is `FocusSessionState?` — null means no active session.
/// Uses `keepAlive: true` to prevent auto-dispose during navigation so the
/// session survives sidebar switching.
@Riverpod(keepAlive: true)
class FocusSession extends _$FocusSession {
  @override
  FocusSessionState? build() => null;

  /// Starts a new focus session with the given duration and energy level.
  ///
  /// Optionally starts with an initial task already selected (for the
  /// "Focus on this" entry point).
  void start({
    required int durationMinutes,
    required String energyLevel,
    String? initialTaskId,
    String? initialTaskTitle,
    int? initialEstimatedMinutes,
  }) {
    final now = DateTime.now();
    final taskHistory = <FocusTaskRecord>[];

    if (initialTaskId != null) {
      taskHistory.add(FocusTaskRecord(
        taskId: initialTaskId,
        taskTitle: initialTaskTitle ?? '',
        startedAt: now,
        estimatedMinutes: initialEstimatedMinutes,
      ));
    }

    state = FocusSessionState(
      startTime: now,
      endTime: now.add(Duration(minutes: durationMinutes)),
      isPaused: false,
      currentTaskId: initialTaskId,
      energyLevel: energyLevel,
      selectedDurationMinutes: durationMinutes,
      taskHistory: taskHistory,
    );
  }

  /// Pauses the session, storing the remaining duration.
  ///
  /// In overtime, stores [Duration.zero] so the timer freezes at 0:00.
  void pause() {
    final s = state;
    if (s == null || s.isPaused) return;

    final remaining = s.endTime.difference(DateTime.now());
    state = s.copyWith(
      isPaused: true,
      pausedRemaining: remaining.isNegative ? Duration.zero : remaining,
    );
  }

  /// Resumes the session, reconstructing endTime from stored remaining.
  void resume() {
    final s = state;
    if (s == null || !s.isPaused) return;

    state = s.copyWith(
      isPaused: false,
      endTime: DateTime.now().add(s.pausedRemaining ?? Duration.zero),
      pausedRemaining: null,
    );
  }

  /// Extends the timer by [amount].
  ///
  /// - If paused: adds to pausedRemaining.
  /// - If overtime (past 0:00): resets to countdown from added amount.
  /// - If normal: adds time to endTime.
  void extendTimer(Duration amount) {
    final s = state;
    if (s == null) return;

    if (s.isPaused) {
      state = s.copyWith(
        pausedRemaining: (s.pausedRemaining ?? Duration.zero) + amount,
      );
    } else {
      final remaining = s.endTime.difference(DateTime.now());
      if (remaining.isNegative) {
        // Overtime: reset to countdown from added amount.
        state = s.copyWith(endTime: DateTime.now().add(amount));
      } else {
        // Before 0:00: add time.
        state = s.copyWith(endTime: s.endTime.add(amount));
      }
    }
  }

  /// Switches to a different task, closing the current task record.
  void selectTask(
    String taskId,
    String taskTitle, {
    int? estimatedMinutes,
  }) {
    final s = state;
    if (s == null) return;

    final now = DateTime.now();
    final updatedHistory = List<FocusTaskRecord>.of(s.taskHistory);

    // Close current task record if one is active.
    if (s.currentTaskId != null && updatedHistory.isNotEmpty) {
      final lastIndex = updatedHistory.length - 1;
      final lastRecord = updatedHistory[lastIndex];
      if (lastRecord.endedAt == null) {
        updatedHistory[lastIndex] = lastRecord.copyWith(endedAt: now);
      }
    }

    // Add new task record.
    updatedHistory.add(FocusTaskRecord(
      taskId: taskId,
      taskTitle: taskTitle,
      startedAt: now,
      estimatedMinutes: estimatedMinutes,
    ));

    state = s.copyWith(
      currentTaskId: taskId,
      taskHistory: updatedHistory,
    );
  }

  /// Marks the current task as completed.
  ///
  /// Closes the task record, increments completed count, and clears
  /// currentTaskId so the UI shows the next suggestion.
  void completeCurrentTask() {
    final s = state;
    if (s == null || s.currentTaskId == null) return;

    final now = DateTime.now();
    final updatedHistory = List<FocusTaskRecord>.of(s.taskHistory);

    // Close current task record as completed.
    if (updatedHistory.isNotEmpty) {
      final lastIndex = updatedHistory.length - 1;
      final lastRecord = updatedHistory[lastIndex];
      if (lastRecord.endedAt == null) {
        updatedHistory[lastIndex] = lastRecord.copyWith(
          endedAt: now,
          wasCompleted: true,
        );
      }
    }

    state = s.copyWith(
      currentTaskId: null,
      taskHistory: updatedHistory,
      tasksCompleted: s.tasksCompleted + 1,
    );
  }

  /// Increments the session-wide subtask checked-off counter.
  void incrementSubtaskCount() {
    final s = state;
    if (s == null) return;
    state = s.copyWith(subtasksCheckedOff: s.subtasksCheckedOff + 1);
  }

  /// Ends the session and returns the final state for the summary screen.
  ///
  /// Closes any active task record, captures the state, then sets state
  /// to null (session over).
  FocusSessionState? end() {
    final s = state;
    if (s == null) return null;

    final now = DateTime.now();
    final updatedHistory = List<FocusTaskRecord>.of(s.taskHistory);

    // Close current task record if still active.
    if (s.currentTaskId != null && updatedHistory.isNotEmpty) {
      final lastIndex = updatedHistory.length - 1;
      final lastRecord = updatedHistory[lastIndex];
      if (lastRecord.endedAt == null) {
        updatedHistory[lastIndex] = lastRecord.copyWith(endedAt: now);
      }
    }

    final finalState = s.copyWith(taskHistory: updatedHistory);
    state = null;
    return finalState;
  }
}

/// Whether a focus session is currently active.
///
/// Useful for navigation guards and conditional UI elements.
@riverpod
bool isSessionActive(Ref ref) {
  return ref.watch(focusSessionProvider) != null;
}

/// Provides task suggestions for the active focus session.
///
/// Watches the session state for energy level and remaining time,
/// and the next-action task list. Re-filters as time decreases so
/// tasks with estimates exceeding remaining time drop off dynamically.
///
/// Respects the energy-aware filtering toggle from settings. When
/// disabled, the energy filter is bypassed and all energy levels are shown.
///
/// Returns empty list if no session is active.
@riverpod
List<SuggestedTask> focusSuggestions(Ref ref) {
  final session = ref.watch(focusSessionProvider);
  if (session == null) return [];

  final tasksAsync = ref.watch(nextActionTasksProvider);
  final tasks = tasksAsync.asData?.value;
  if (tasks == null || tasks.isEmpty) return [];

  // Check energy-aware filtering setting. When off, pass null energy
  // to bypass energy filtering while still filtering by time.
  final energyAware =
      ref.watch(focusEnergyAwareFilteringProvider).asData?.value ?? true;
  final effectiveEnergy = energyAware ? session.energyLevel : null;

  return suggestTasks(
    allNextActions: tasks,
    energyLevel: effectiveEnergy,
    remainingTime: session.remaining,
  );
}
