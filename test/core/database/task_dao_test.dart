import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';

/// DAO CRUD tests for TaskDao and SubtaskDao.
///
/// Verifies:
/// - Insert a task → watch returns it
/// - Soft-delete a task → watch no longer returns it (but row still exists)
/// - Complete a task → isCompleted=true, completedAt is set
/// - Task with future deferDate is filtered out of default query
/// - Task with past deferDate is included in default query
/// - Subtask CRUD (insert, complete, soft-delete)
/// - Subtask count/completed count is correct
void main() {
  late TasksDatabase db;
  late HlcService hlcService;

  setUp(() {
    db = TasksDatabase(NativeDatabase.memory());
    hlcService = HlcService('test-node');
  });

  tearDown(() async {
    await db.close();
  });

  /// Helper to create a task with minimal required fields.
  Future<void> insertTestTask({
    required String id,
    String title = 'Test Task',
    DateTime? dueDate,
    DateTime? deferDate,
    bool isCompleted = false,
  }) async {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    await db.taskDao.insertTask(
      TasksCompanion.insert(
        id: id,
        title: title,
        dueDate: dueDate != null ? Value(dueDate) : const Value.absent(),
        deferDate:
            deferDate != null ? Value(deferDate) : const Value.absent(),
        hlc: hlcValue,
        nodeId: 'test-node',
        modified: hlcValue,
      ),
    );

    // If the task should be completed, update it after insert
    if (isCompleted) {
      await db.taskDao.completeTask(id, hlcService);
    }
  }

  /// Helper to create a subtask with minimal required fields.
  Future<void> insertTestSubtask({
    required String id,
    required String taskId,
    String title = 'Test Subtask',
    DateTime? dueDate,
  }) async {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    await db.subtaskDao.insertSubtask(
      SubtasksCompanion.insert(
        id: id,
        taskId: taskId,
        title: title,
        dueDate: dueDate != null ? Value(dueDate) : const Value.absent(),
        hlc: hlcValue,
        nodeId: 'test-node',
        modified: hlcValue,
      ),
    );
  }

  group('TaskDao CRUD', () {
    test('insert a task → watch returns it', () async {
      await insertTestTask(id: 'task-001', title: 'My First Task');

      final tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, hasLength(1));
      expect(tasks.first.task.id, 'task-001');
      expect(tasks.first.task.title, 'My First Task');
    });

    test('soft-delete a task → watch no longer returns it', () async {
      await insertTestTask(id: 'task-del', title: 'Delete Me');

      // Verify it exists first
      var tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, hasLength(1));

      // Soft-delete
      await db.taskDao.softDeleteTask('task-del', hlcService);

      // Watch should no longer return it
      tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, isEmpty);

      // But the row still exists in the database (CRDT tombstone)
      final allRows = await db.select(db.tasks).get();
      expect(allRows, hasLength(1));
      expect(allRows.first.isDeleted, true);
    });

    test('complete a task → isCompleted=true, completedAt is set', () async {
      await insertTestTask(id: 'task-complete', title: 'Complete Me');

      // Complete the task
      await db.taskDao.completeTask('task-complete', hlcService);

      // Read directly (watchAllTasks filters completed tasks)
      final allRows = await db.select(db.tasks).get();
      expect(allRows, hasLength(1));

      final task = allRows.first;
      expect(task.isCompleted, true);
      expect(task.completedAt, isNotNull);
    });

    test('uncomplete a task → isCompleted=false, completedAt is null',
        () async {
      await insertTestTask(id: 'task-uncomplete', title: 'Uncomplete Me');
      await db.taskDao.completeTask('task-uncomplete', hlcService);

      // Verify it's completed
      var allRows = await db.select(db.tasks).get();
      expect(allRows.first.isCompleted, true);

      // Uncomplete
      await db.taskDao.uncompleteTask('task-uncomplete', hlcService);

      allRows = await db.select(db.tasks).get();
      expect(allRows.first.isCompleted, false);
      expect(allRows.first.completedAt, isNull);
    });

    test('task with future deferDate is filtered out of default query',
        () async {
      await insertTestTask(
        id: 'task-future-defer',
        title: 'Future Deferred',
        deferDate: DateTime.now().add(const Duration(days: 7)),
      );

      final tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, isEmpty,
          reason: 'Tasks with future deferDate should be hidden');
    });

    test('task with past deferDate is included in default query', () async {
      await insertTestTask(
        id: 'task-past-defer',
        title: 'Past Deferred',
        deferDate: DateTime.now().subtract(const Duration(days: 1)),
      );

      final tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, hasLength(1),
          reason: 'Tasks with past deferDate should be visible');
      expect(tasks.first.task.title, 'Past Deferred');
    });

    test('task with null deferDate is included in default query', () async {
      await insertTestTask(
        id: 'task-no-defer',
        title: 'No Defer Date',
      );

      final tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, hasLength(1),
          reason: 'Tasks without deferDate should be visible');
    });

    test('watchTaskById returns the correct task', () async {
      await insertTestTask(id: 'task-by-id', title: 'Find Me');

      final task = await db.taskDao.watchTaskById('task-by-id').first;
      expect(task, isNotNull);
      expect(task!.id, 'task-by-id');
      expect(task.title, 'Find Me');
    });

    test('watchTaskById returns null for soft-deleted task', () async {
      await insertTestTask(id: 'task-del-watch', title: 'Ghost Task');
      await db.taskDao.softDeleteTask('task-del-watch', hlcService);

      final task = await db.taskDao.watchTaskById('task-del-watch').first;
      expect(task, isNull);
    });

    test('watchTaskCount returns correct count', () async {
      await insertTestTask(id: 'task-count-1', title: 'Task 1');
      await insertTestTask(id: 'task-count-2', title: 'Task 2');
      await insertTestTask(id: 'task-count-3', title: 'Task 3');

      final count = await db.taskDao.watchTaskCount().first;
      expect(count, 3);
    });

    test('watchTaskCount excludes deleted and completed tasks', () async {
      await insertTestTask(id: 'tc-active', title: 'Active');
      await insertTestTask(id: 'tc-deleted', title: 'Deleted');
      await insertTestTask(id: 'tc-completed', title: 'Completed');

      await db.taskDao.softDeleteTask('tc-deleted', hlcService);
      await db.taskDao.completeTask('tc-completed', hlcService);

      final count = await db.taskDao.watchTaskCount().first;
      expect(count, 1, reason: 'Only active tasks should be counted');
    });
  });

  group('SubtaskDao CRUD', () {
    test('insert a subtask → watch returns it', () async {
      await insertTestTask(id: 'parent-task', title: 'Parent');
      await insertTestSubtask(
        id: 'sub-001',
        taskId: 'parent-task',
        title: 'My Subtask',
      );

      final subtasks =
          await db.subtaskDao.watchSubtasksByTaskId('parent-task').first;
      expect(subtasks, hasLength(1));
      expect(subtasks.first.id, 'sub-001');
      expect(subtasks.first.title, 'My Subtask');
    });

    test('complete a subtask → isCompleted=true', () async {
      await insertTestTask(id: 'parent-complete', title: 'Parent');
      await insertTestSubtask(
        id: 'sub-complete',
        taskId: 'parent-complete',
        title: 'Complete Me',
      );

      await db.subtaskDao.completeSubtask('sub-complete');

      final subtasks =
          await db.subtaskDao.watchSubtasksByTaskId('parent-complete').first;
      expect(subtasks.first.isCompleted, true);
    });

    test('uncomplete a subtask → isCompleted=false', () async {
      await insertTestTask(id: 'parent-uncomplete', title: 'Parent');
      await insertTestSubtask(
        id: 'sub-uncomplete',
        taskId: 'parent-uncomplete',
        title: 'Toggle Me',
      );

      await db.subtaskDao.completeSubtask('sub-uncomplete');
      await db.subtaskDao.uncompleteSubtask('sub-uncomplete');

      final subtasks = await db.subtaskDao
          .watchSubtasksByTaskId('parent-uncomplete')
          .first;
      expect(subtasks.first.isCompleted, false);
    });

    test('soft-delete a subtask → watch no longer returns it', () async {
      await insertTestTask(id: 'parent-del', title: 'Parent');
      await insertTestSubtask(
        id: 'sub-del',
        taskId: 'parent-del',
        title: 'Delete Me',
      );

      // Verify it exists
      var subtasks =
          await db.subtaskDao.watchSubtasksByTaskId('parent-del').first;
      expect(subtasks, hasLength(1));

      // Soft-delete
      await db.subtaskDao.softDeleteSubtask('sub-del');

      // Watch should no longer return it
      subtasks =
          await db.subtaskDao.watchSubtasksByTaskId('parent-del').first;
      expect(subtasks, isEmpty);

      // But the row still exists in the database (CRDT tombstone)
      final allRows = await db.select(db.subtasks).get();
      expect(allRows, hasLength(1));
      expect(allRows.first.isDeleted, true);
    });

    test('subtasks are ordered by sortOrder', () async {
      await insertTestTask(id: 'parent-order', title: 'Parent');

      // Insert in reverse order
      for (var i = 3; i >= 1; i--) {
        final hlcValue = DateTime.now().toIso8601String();
        await db.subtaskDao.insertSubtask(
          SubtasksCompanion.insert(
            id: 'sub-order-$i',
            taskId: 'parent-order',
            title: 'Subtask $i',
            sortOrder: Value(i),
            hlc: hlcValue,
            nodeId: 'test-node',
            modified: hlcValue,
          ),
        );
      }

      final subtasks =
          await db.subtaskDao.watchSubtasksByTaskId('parent-order').first;
      expect(subtasks, hasLength(3));
      expect(subtasks[0].title, 'Subtask 1');
      expect(subtasks[1].title, 'Subtask 2');
      expect(subtasks[2].title, 'Subtask 3');
    });

    test('reorderSubtasks updates sortOrder correctly', () async {
      await insertTestTask(id: 'parent-reorder', title: 'Parent');

      for (var i = 1; i <= 3; i++) {
        await insertTestSubtask(
          id: 'sub-reorder-$i',
          taskId: 'parent-reorder',
          title: 'Subtask $i',
        );
      }

      // Reorder: 3, 1, 2
      await db.subtaskDao.reorderSubtasks([
        'sub-reorder-3',
        'sub-reorder-1',
        'sub-reorder-2',
      ]);

      final subtasks = await db.subtaskDao
          .watchSubtasksByTaskId('parent-reorder')
          .first;
      expect(subtasks[0].id, 'sub-reorder-3');
      expect(subtasks[1].id, 'sub-reorder-1');
      expect(subtasks[2].id, 'sub-reorder-2');
    });
  });

  group('Subtask counts in watchAllTasks', () {
    test('subtask count and completed count are correct', () async {
      await insertTestTask(id: 'parent-counts', title: 'Parent');

      // Add 3 subtasks, complete 2
      await insertTestSubtask(
        id: 'sub-c-1',
        taskId: 'parent-counts',
        title: 'Sub 1',
      );
      await insertTestSubtask(
        id: 'sub-c-2',
        taskId: 'parent-counts',
        title: 'Sub 2',
      );
      await insertTestSubtask(
        id: 'sub-c-3',
        taskId: 'parent-counts',
        title: 'Sub 3',
      );

      await db.subtaskDao.completeSubtask('sub-c-1');
      await db.subtaskDao.completeSubtask('sub-c-2');

      final tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, hasLength(1));
      expect(tasks.first.subtaskCount, 3);
      expect(tasks.first.subtaskCompleted, 2);
    });

    test('soft-deleted subtasks are not counted', () async {
      await insertTestTask(id: 'parent-del-count', title: 'Parent');

      await insertTestSubtask(
        id: 'sub-dc-1',
        taskId: 'parent-del-count',
        title: 'Active Sub',
      );
      await insertTestSubtask(
        id: 'sub-dc-2',
        taskId: 'parent-del-count',
        title: 'Deleted Sub',
      );

      await db.subtaskDao.softDeleteSubtask('sub-dc-2');

      final tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, hasLength(1));
      expect(tasks.first.subtaskCount, 1,
          reason: 'Deleted subtasks should not be counted');
      expect(tasks.first.subtaskCompleted, 0);
    });

    test('task with no subtasks has zero counts', () async {
      await insertTestTask(id: 'parent-no-subs', title: 'No Subs');

      final tasks = await db.taskDao.watchAllTasks().first;
      expect(tasks, hasLength(1));
      expect(tasks.first.subtaskCount, 0);
      expect(tasks.first.subtaskCompleted, 0);
    });
  });
}
