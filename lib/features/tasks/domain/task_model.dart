import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_model.freezed.dart';

/// Freezed domain model for a Task.
///
/// Maps between the Drift `Task` data class and application logic.
/// Subtask counts are computed via left-join, not stored on the task row.
@freezed
abstract class TaskModel with _$TaskModel {
  const factory TaskModel({
    required String id,
    required String title,
    required DateTime createdAt,
    @Default('') String notes,
    @Default('markdown') String notesFormat,
    DateTime? dueDate,
    DateTime? deferDate,
    @Default(0) int sortOrder,
    @Default(false) bool isCompleted,
    DateTime? completedAt,

    /// Optional FK to parent project.
    String? projectId,

    /// Optional FK to GTD context.
    String? contextId,

    /// GTD status: inbox, next_action, someday, waiting_for, reference, trash.
    @Default('inbox') String status,

    /// Person the task is delegated to (for waiting_for status).
    String? waitingForPerson,

    /// Date the task was delegated (for waiting_for status).
    DateTime? waitingForDate,

    /// RRULE string (RFC 5545) for recurring tasks.
    String? recurrenceRule,

    /// Recurrence type: 'fixed' or 'after_completion'.
    String? recurrenceType,

    /// Eisenhower quadrant: q1 (Do First), q2 (Schedule), q3 (Delegate),
    /// q4 (Drop). Defaults to Q2.
    @Default('q2') String eisenhowerQuadrant,

    /// Energy level required: 'high', 'medium', 'low'. Null = unset.
    String? energyLevel,

    /// Estimated time in minutes. Null = unset.
    int? estimatedMinutes,

    /// Subtask summary (computed, not stored on task row).
    @Default(0) int subtaskCount,

    /// Completed subtask count (computed, not stored on task row).
    @Default(0) int subtaskCompleted,
  }) = _TaskModel;
}
