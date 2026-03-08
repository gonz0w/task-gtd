import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/providers/undo_providers.dart';
import 'package:task_gtd/core/undo/undo_action.dart';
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
/// Each method records a [ClarifyRouteUndo] before routing, then shows
/// an undo snackbar. The reactive [inboxTasks] stream automatically
/// removes the routed task and surfaces the next item for triage.
@riverpod
class ClarifyMutations extends _$ClarifyMutations {
  @override
  FutureOr<void> build() {
    // No state to maintain — mutations are fire-and-forget.
    // The inboxTasks stream provider handles reactive updates.
  }

  /// Helper to capture task state and record a [ClarifyRouteUndo].
  Future<TaskModel?> _captureAndRecord(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    final taskStream = repo.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null || !ref.mounted) return null;

    final undoSvc = ref.read(undoServiceProvider);
    final undoAction = ClarifyRouteUndo(
      taskId: taskId,
      taskTitle: task.title,
      previousStatus: task.status,
      previousProjectId: task.projectId,
      previousContextId: task.contextId,
      previousWaitingForPerson: task.waitingForPerson,
      repository: repo,
    );
    undoSvc.record(undoAction);

    return task;
  }

  /// Shows undo snackbar for the last recorded action.
  void _showUndoSnackBar(String actionDescription) {
    final undoSvc = ref.read(undoServiceProvider);
    showUndoSnackBar(actionDescription, undoSvc);
  }

  /// Routes a task to Next Action with a required context.
  ///
  /// Sets status='next_action' and assigns the context.
  Future<void> routeToNextAction(String taskId, String contextId) async {
    final task = await _captureAndRecord(taskId);
    if (task == null || !ref.mounted) return;

    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTask(
      task.copyWith(
        status: 'next_action',
        contextId: contextId,
      ),
    );
    if (!ref.mounted) return;
    _showUndoSnackBar("Routed '${task.title}' to Next Action");
  }

  /// Routes a task to a Project with a required context.
  ///
  /// Sets status='next_action', assigns the project and context.
  Future<void> routeToProject(
    String taskId,
    String projectId,
    String contextId,
  ) async {
    final task = await _captureAndRecord(taskId);
    if (task == null || !ref.mounted) return;

    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTask(
      task.copyWith(
        status: 'next_action',
        projectId: projectId,
        contextId: contextId,
      ),
    );
    if (!ref.mounted) return;
    _showUndoSnackBar("Routed '${task.title}' to Project");
  }

  /// Routes a task to Someday/Maybe.
  ///
  /// No context required for non-actionable items.
  Future<void> routeToSomeday(String taskId) async {
    final task = await _captureAndRecord(taskId);
    if (task == null || !ref.mounted) return;

    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTaskStatus(taskId, 'someday');
    if (!ref.mounted) return;
    _showUndoSnackBar("Routed '${task.title}' to Someday");
  }

  /// Routes a task to Reference.
  ///
  /// No context required — reference material is not actionable.
  Future<void> routeToReference(String taskId) async {
    final task = await _captureAndRecord(taskId);
    if (task == null || !ref.mounted) return;

    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTaskStatus(taskId, 'reference');
    if (!ref.mounted) return;
    _showUndoSnackBar("Routed '${task.title}' to Reference");
  }

  /// Routes a task to Waiting For with a person's name.
  ///
  /// Sets status='waiting_for', records the person and delegation date.
  Future<void> routeToWaitingFor(String taskId, String person) async {
    final task = await _captureAndRecord(taskId);
    if (task == null || !ref.mounted) return;

    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTask(
      task.copyWith(
        status: 'waiting_for',
        waitingForPerson: person,
        waitingForDate: DateTime.now(),
      ),
    );
    if (!ref.mounted) return;
    _showUndoSnackBar("Routed '${task.title}' to Waiting For");
  }

  /// Routes a task to Trash (soft-delete).
  Future<void> routeToTrash(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    final undoSvc = ref.read(undoServiceProvider);

    final taskStream = repo.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null || !ref.mounted) return;

    // Use DeleteTaskUndo for trash routing (it's a soft-delete)
    final undoAction = DeleteTaskUndo(
      taskId: taskId,
      taskTitle: task.title,
      repository: repo,
    );
    undoSvc.record(undoAction);

    await repo.deleteTask(taskId);
    if (!ref.mounted) return;
    showUndoSnackBar(undoAction.description, undoSvc);
  }

  /// Skips the current item, moving it to the end of the inbox queue.
  ///
  /// Increments sortOrder to max+1 so it appears last in the inbox.
  Future<void> skipItem(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    // Get all inbox tasks to find max sortOrder
    final inboxStream = repo.watchInboxTasks();
    final inboxList = await inboxStream.first;
    if (!ref.mounted) return;
    final maxSort = inboxList.fold<int>(
      0,
      (max, t) => t.sortOrder > max ? t.sortOrder : max,
    );

    final taskStream = repo.watchTaskById(taskId);
    final task = await taskStream.first;
    if (task == null || !ref.mounted) return;

    await repo.updateTask(
      task.copyWith(sortOrder: maxSort + 1),
    );
  }
}
