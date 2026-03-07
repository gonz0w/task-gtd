import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/notifications/notification_service.dart';
import 'package:task_gtd/features/settings/presentation/providers/settings_providers.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'notification_providers.g.dart';

/// Provides the [NotificationService] singleton.
///
/// Kept alive across the app lifecycle to maintain notification scheduling.
@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) {
  return NotificationService();
}

/// Watches tasks with due dates and the reminder offset setting,
/// rescheduling all notifications when either changes.
///
/// Kept alive to ensure notifications are always up-to-date.
@Riverpod(keepAlive: true)
class NotificationScheduler extends _$NotificationScheduler {
  @override
  Future<void> build() async {
    final service = ref.watch(notificationServiceProvider);
    if (!service.isInitialized) return;

    final repo = ref.watch(taskRepositoryProvider);
    final settingsRepo = ref.watch(settingsRepositoryProvider);

    // Watch tasks with due dates.
    final tasks = await repo.watchTasks().first;
    final tasksWithDueDates =
        tasks.where((t) => t.dueDate != null && !t.isCompleted).toList();

    // Watch reminder offset setting.
    final offset = await settingsRepo.watchReminderOffset().first;

    await service.rescheduleAllReminders(tasksWithDueDates, offset);

    // Re-watch for changes — when tasks or offset change, this provider
    // will rebuild and reschedule.
    ref.listen<AsyncValue<List<TaskModel>>>(
      _taskStreamProvider,
      (_, __) => ref.invalidateSelf(),
    );

    ref.listen<AsyncValue<Duration>>(
      _reminderOffsetStreamProvider,
      (_, __) => ref.invalidateSelf(),
    );
  }
}

/// Internal stream provider for task list changes.
@riverpod
Stream<List<TaskModel>> _taskStream(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasks();
}

/// Internal stream provider for reminder offset changes.
@riverpod
Stream<Duration> _reminderOffsetStream(Ref ref) {
  final settingsRepo = ref.watch(settingsRepositoryProvider);
  return settingsRepo.watchReminderOffset();
}
