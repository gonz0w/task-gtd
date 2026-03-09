import 'package:freezed_annotation/freezed_annotation.dart';

part 'focus_task_record.freezed.dart';

/// Freezed model tracking a single task worked on during a focus session.
///
/// Records when the task was started/ended, whether it was completed,
/// and how many subtasks were checked off while it was active.
@freezed
abstract class FocusTaskRecord with _$FocusTaskRecord {
  const factory FocusTaskRecord({
    required String taskId,
    required String taskTitle,
    required DateTime startedAt,
    DateTime? endedAt,
    @Default(false) bool wasCompleted,
    @Default(0) int subtasksCheckedDuringFocus,
    int? estimatedMinutes,
  }) = _FocusTaskRecord;

  const FocusTaskRecord._();

  /// Actual duration spent on this task.
  ///
  /// If still active (no [endedAt]), computes from now.
  Duration get actualDuration {
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt);
  }
}
