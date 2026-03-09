import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_gtd/features/focus/domain/focus_task_record.dart';

part 'focus_session_model.freezed.dart';

/// Freezed domain model for focus session state.
///
/// Uses absolute [endTime] as the single source of truth for the timer.
/// Remaining time is always computed as `endTime - DateTime.now()`, never
/// decremented by a periodic timer. This avoids drift on desktop where
/// `Timer.periodic` is throttled when windows are unfocused/minimized.
@freezed
abstract class FocusSessionState with _$FocusSessionState {
  const factory FocusSessionState({
    required DateTime startTime,

    /// ABSOLUTE end time — the source of truth for remaining time.
    required DateTime endTime,
    required bool isPaused,

    /// Currently active task ID (null = no task selected).
    required String? currentTaskId,

    /// Energy level for the session: 'high', 'medium', or 'low'.
    required String energyLevel,

    /// Original selected duration for summary display.
    required int selectedDurationMinutes,

    /// History of tasks worked on during this session.
    required List<FocusTaskRecord> taskHistory,

    /// Stored when pausing: the remaining duration at pause time.
    /// Resume reconstructs endTime from `DateTime.now() + pausedRemaining`.
    Duration? pausedRemaining,

    /// Number of tasks marked as completed during this session.
    @Default(0) int tasksCompleted,

    /// Number of subtasks checked off during this session.
    @Default(0) int subtasksCheckedOff,
  }) = _FocusSessionState;

  const FocusSessionState._();

  /// Remaining time in the session.
  ///
  /// If paused, returns the stored [pausedRemaining] duration.
  /// Otherwise, computes from `endTime - DateTime.now()`.
  /// Negative values indicate overtime.
  Duration get remaining {
    if (isPaused) return pausedRemaining ?? Duration.zero;
    return endTime.difference(DateTime.now());
  }

  /// Whether the session is in overtime (timer past 0:00 and not paused).
  bool get isOvertime => !isPaused && remaining.isNegative;

  /// Formatted display time: "MM:SS" or "+MM:SS" for overtime.
  String get displayTime {
    final r = remaining;
    if (r.isNegative) {
      final overtime = r.abs();
      return '+${overtime.inMinutes}:${(overtime.inSeconds % 60).toString().padLeft(2, '0')}';
    }
    return '${r.inMinutes}:${(r.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  /// Progress fraction from 0.0 (just started) to 1.0 (time's up).
  ///
  /// Clamped to [0.0, 1.0] — overtime does not exceed 1.0.
  double get progress {
    final totalDuration = Duration(minutes: selectedDurationMinutes);
    if (totalDuration.inSeconds == 0) return 1;
    final elapsed = DateTime.now().difference(startTime);
    return (elapsed.inMilliseconds / totalDuration.inMilliseconds).clamp(0.0, 1.0);
  }
}
