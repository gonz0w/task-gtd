import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/review/domain/review_aggregate_data.dart';
import 'package:task_gtd/features/review/presentation/providers/project_health_providers.dart';
import 'package:task_gtd/features/tasks/presentation/providers/task_list_provider.dart';

part 'review_aggregate_providers.g.dart';

/// Provides system-wide review health metrics.
///
/// Watches inbox count, overdue tasks, project health, and waiting-for
/// tasks to compute aggregate health data. Uses `keepAlive: true` so
/// review data persists across navigation.
@Riverpod(keepAlive: true)
class ReviewAggregates extends _$ReviewAggregates {
  @override
  Future<ReviewAggregateData> build() async {
    // Inbox count
    final inbox = await ref.watch(inboxCountProvider.future);

    // All tasks for overdue computation
    final allTasks =
        await ref.watch(taskListProvider(section: 'next_action').future);
    final now = DateTime.now();
    final overdueCount = allTasks
        .where((t) =>
            !t.isCompleted &&
            t.dueDate != null &&
            t.dueDate!.isBefore(now))
        .length;

    // Stale projects from health provider
    final projectsHealth = await ref.watch(allProjectsHealthProvider.future);
    final staleProjectCount = projectsHealth
        .where((h) =>
            h.healthStatus == 'stalled' ||
            h.healthStatus == 'needs_action')
        .length;

    // Waiting-for tasks
    final waitingForTasks =
        await ref.watch(taskListProvider(section: 'waiting_for').future);
    final waitingForCount = waitingForTasks.length;

    // Oldest waiting-for days
    var oldestWaitingForDays = 0;
    for (final task in waitingForTasks) {
      final waitDate = task.waitingForDate ?? task.createdAt;
      final days = now.difference(waitDate).inDays;
      if (days > oldestWaitingForDays) {
        oldestWaitingForDays = days;
      }
    }

    return ReviewAggregateData(
      inboxCount: inbox,
      overdueCount: overdueCount,
      staleProjectCount: staleProjectCount,
      waitingForCount: waitingForCount,
      oldestWaitingForDays: oldestWaitingForDays,
    );
  }
}
