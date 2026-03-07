import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'clarify_providers.g.dart';

/// Provides a reactive stream of inbox tasks for the clarify workflow.
///
/// Watches [TaskRepository.watchInboxTasks] which returns tasks with
/// status='inbox', sorted by sortOrder. The clarify page displays the
/// first item for triage.
@riverpod
Stream<List<TaskModel>> inboxTasks(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchInboxTasks();
}

/// Notifier for clarify workflow mutations (routing tasks to GTD destinations).
///
/// Each method updates the task's status and required metadata, then the
/// reactive [inboxTasks] stream automatically removes the routed task and
/// surfaces the next item for triage.
@riverpod
class ClarifyMutations extends _$ClarifyMutations {
  @override
  FutureOr<void> build() {
    // No state to maintain — mutations are fire-and-forget.
    // The inboxTasks stream provider handles reactive updates.
  }

  /// Routes a task to Next Action with a required context.
  ///
  /// Sets status='next_action' and assigns the context.
  Future<void> routeToNextAction(String taskId, String contextId) async {
    final repo = ref.read(taskRepositoryProvider);
    final taskStream = repo.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null) return;

    await repo.updateTask(
      task.copyWith(
        status: 'next_action',
        contextId: contextId,
      ),
    );
  }

  /// Routes a task to a Project with a required context.
  ///
  /// Sets status='next_action', assigns the project and context.
  Future<void> routeToProject(
    String taskId,
    String projectId,
    String contextId,
  ) async {
    final repo = ref.read(taskRepositoryProvider);
    final taskStream = repo.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null) return;

    await repo.updateTask(
      task.copyWith(
        status: 'next_action',
        projectId: projectId,
        contextId: contextId,
      ),
    );
  }

  /// Routes a task to Someday/Maybe.
  ///
  /// No context required for non-actionable items.
  Future<void> routeToSomeday(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTaskStatus(taskId, 'someday');
  }

  /// Routes a task to Reference.
  ///
  /// No context required — reference material is not actionable.
  Future<void> routeToReference(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTaskStatus(taskId, 'reference');
  }

  /// Routes a task to Waiting For with a person's name.
  ///
  /// Sets status='waiting_for', records the person and delegation date.
  Future<void> routeToWaitingFor(String taskId, String person) async {
    final repo = ref.read(taskRepositoryProvider);
    final taskStream = repo.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null) return;

    await repo.updateTask(
      task.copyWith(
        status: 'waiting_for',
        waitingForPerson: person,
        waitingForDate: DateTime.now(),
      ),
    );
  }

  /// Routes a task to Trash (soft-delete).
  Future<void> routeToTrash(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.deleteTask(taskId);
  }

  /// Skips the current item, moving it to the end of the inbox queue.
  ///
  /// Increments sortOrder to max+1 so it appears last in the inbox.
  Future<void> skipItem(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    // Get all inbox tasks to find max sortOrder
    final inboxStream = repo.watchInboxTasks();
    final inboxList = await inboxStream.first;
    final maxSort = inboxList.fold<int>(
      0,
      (max, t) => t.sortOrder > max ? t.sortOrder : max,
    );

    final taskStream = repo.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null) return;

    await repo.updateTask(
      task.copyWith(sortOrder: maxSort + 1),
    );
  }
}
