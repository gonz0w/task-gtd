import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_aggregate_data.freezed.dart';

/// Freezed domain model for system-wide review health metrics.
///
/// Aggregates counts from inbox, overdue tasks, stale projects,
/// and waiting-for items. Used by the review wizard sidebar badge
/// and future dashboard.
@freezed
abstract class ReviewAggregateData with _$ReviewAggregateData {
  const factory ReviewAggregateData({
    /// Number of tasks in the inbox.
    @Default(0) int inboxCount,

    /// Number of overdue tasks (dueDate < now, not completed).
    @Default(0) int overdueCount,

    /// Number of projects with healthStatus 'stalled' or 'needs_action'.
    @Default(0) int staleProjectCount,

    /// Number of waiting-for tasks.
    @Default(0) int waitingForCount,

    /// Days since the oldest waiting-for task was delegated.
    @Default(0) int oldestWaitingForDays,
  }) = _ReviewAggregateData;
}
