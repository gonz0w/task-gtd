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

    /// Subtask summary (computed, not stored on task row).
    @Default(0) int subtaskCount,

    /// Completed subtask count (computed, not stored on task row).
    @Default(0) int subtaskCompleted,
  }) = _TaskModel;
}
