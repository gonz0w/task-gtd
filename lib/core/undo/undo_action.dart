import 'package:task_gtd/features/tasks/data/task_repository.dart';

/// Base class for all undoable actions.
///
/// Each concrete subclass captures the state needed to reverse a specific
/// mutation. The [undo] method restores the previous state via the
/// repository reference captured at creation time.
abstract class UndoAction {
  /// Human-readable description of the action (e.g., "Deleted 'Buy groceries'").
  String get description;

  /// Reverses the action, restoring the previous state.
  Future<void> undo();
}

/// Undoes a soft-delete by setting deletedAt back to null (un-tombstoning).
class DeleteTaskUndo extends UndoAction {
  DeleteTaskUndo({
    required this.taskId,
    required this.taskTitle,
    required this.repository,
  });

  final String taskId;
  final String taskTitle;
  final TaskRepository repository;

  @override
  String get description => "Deleted '$taskTitle'";

  @override
  Future<void> undo() async {
    await repository.undeleteTask(taskId);
  }
}

/// Undoes a task completion by clearing completedAt and isCompleted.
class CompleteTaskUndo extends UndoAction {
  CompleteTaskUndo({
    required this.taskId,
    required this.taskTitle,
    required this.repository,
  });

  final String taskId;
  final String taskTitle;
  final TaskRepository repository;

  @override
  String get description => "Completed '$taskTitle'";

  @override
  Future<void> undo() async {
    await repository.uncompleteTask(taskId);
  }
}

/// Undoes a task move by restoring the previous status, projectId, and contextId.
class MoveTaskUndo extends UndoAction {
  MoveTaskUndo({
    required this.taskId,
    required this.taskTitle,
    required this.previousStatus,
    required this.repository,
    this.previousProjectId,
    this.previousContextId,
  });

  final String taskId;
  final String taskTitle;
  final String previousStatus;
  final String? previousProjectId;
  final String? previousContextId;
  final TaskRepository repository;

  @override
  String get description => "Moved '$taskTitle'";

  @override
  Future<void> undo() async {
    await repository.restoreTaskState(
      taskId,
      status: previousStatus,
      projectId: previousProjectId,
      contextId: previousContextId,
    );
  }
}

/// Wraps multiple [UndoAction]s into a single undo stack entry.
///
/// When undone, all actions are reversed in reverse order for correctness.
/// Critical for batch operations — without this, a 15-task batch delete
/// creates 15 undo entries and overflows the `maxDepth: 30` stack.
class BatchUndoAction extends UndoAction {
  BatchUndoAction({
    required this.actions,
    required this.batchDescription,
  });

  final List<UndoAction> actions;
  final String batchDescription;

  @override
  String get description => batchDescription;

  @override
  Future<void> undo() async {
    // Undo in reverse order for correctness
    for (final action in actions.reversed) {
      await action.undo();
    }
  }
}

/// Undoes a clarify routing by restoring the task to its previous state.
class ClarifyRouteUndo extends UndoAction {
  ClarifyRouteUndo({
    required this.taskId,
    required this.taskTitle,
    required this.previousStatus,
    required this.repository,
    this.previousProjectId,
    this.previousContextId,
    this.previousWaitingForPerson,
  });

  final String taskId;
  final String taskTitle;
  final String previousStatus;
  final String? previousProjectId;
  final String? previousContextId;
  final String? previousWaitingForPerson;
  final TaskRepository repository;

  @override
  String get description => "Routed '$taskTitle'";

  @override
  Future<void> undo() async {
    await repository.restoreTaskState(
      taskId,
      status: previousStatus,
      projectId: previousProjectId,
      contextId: previousContextId,
      waitingForPerson: previousWaitingForPerson,
    );
  }
}
