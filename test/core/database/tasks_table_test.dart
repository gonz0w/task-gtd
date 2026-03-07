import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_gtd/core/database/database.dart';

/// Schema validation tests for Tasks and Subtasks tables.
///
/// Verifies:
/// - All expected columns exist on Tasks table
/// - All expected columns exist on Subtasks table
/// - CRDT columns (isDeleted, hlc, nodeId, modified) exist on both tables
/// - Primary keys are text (UUIDv7), not integer auto-increment
void main() {
  late TasksDatabase db;

  setUp(() {
    // Use in-memory database for tests
    db = TasksDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Tasks table schema', () {
    test('has all expected core columns', () {
      final table = db.tasks;

      // Core task columns
      expect(table.id, isA<GeneratedColumn<String>>());
      expect(table.title, isA<GeneratedColumn<String>>());
      expect(table.notes, isA<GeneratedColumn<String>>());
      expect(table.notesFormat, isA<GeneratedColumn<String>>());
      expect(table.dueDate, isA<GeneratedColumn<DateTime>>());
      expect(table.deferDate, isA<GeneratedColumn<DateTime>>());
      expect(table.sortOrder, isA<GeneratedColumn<int>>());
      expect(table.isCompleted, isA<GeneratedColumn<bool>>());
      expect(table.completedAt, isA<GeneratedColumn<DateTime>>());
      expect(table.createdAt, isA<GeneratedColumn<DateTime>>());
    });

    test('has CRDT columns from CrdtColumns mixin', () {
      final table = db.tasks;

      // CRDT columns added by CrdtColumns mixin
      expect(table.isDeleted, isA<GeneratedColumn<bool>>());
      expect(table.hlc, isA<GeneratedColumn<String>>());
      expect(table.nodeId, isA<GeneratedColumn<String>>());
      expect(table.modified, isA<GeneratedColumn<String>>());
    });

    test('primary key is text (UUIDv7), not integer auto-increment', () {
      final table = db.tasks;

      // The id column should be a text column (for UUIDv7)
      expect(table.id, isA<GeneratedColumn<String>>());

      // Primary key should be the id column
      expect(table.$primaryKey, contains(table.id));
    });

    test('can insert and read a task with all fields', () async {
      final now = DateTime.now();
      final hlcValue = now.toIso8601String();

      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'test-task-001',
              title: 'Test Task',
              notes: const Value('Some notes'),
              notesFormat: const Value('markdown'),
              dueDate: Value(now.add(const Duration(days: 1))),
              deferDate: Value(now.add(const Duration(hours: 2))),
              sortOrder: const Value(5),
              hlc: hlcValue,
              nodeId: 'test-node',
              modified: hlcValue,
            ),
          );

      final tasks = await db.select(db.tasks).get();
      expect(tasks, hasLength(1));

      final task = tasks.first;
      expect(task.id, 'test-task-001');
      expect(task.title, 'Test Task');
      expect(task.notes, 'Some notes');
      expect(task.notesFormat, 'markdown');
      expect(task.dueDate, isNotNull);
      expect(task.deferDate, isNotNull);
      expect(task.sortOrder, 5);
      expect(task.isCompleted, false);
      expect(task.completedAt, isNull);
      expect(task.createdAt, isNotNull);

      // CRDT columns
      expect(task.isDeleted, false);
      expect(task.hlc, hlcValue);
      expect(task.nodeId, 'test-node');
      expect(task.modified, hlcValue);
    });

    test('defaults are correct', () async {
      final hlcValue = DateTime.now().toIso8601String();

      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'test-defaults',
              title: 'Defaults Test',
              hlc: hlcValue,
              nodeId: 'local',
              modified: hlcValue,
            ),
          );

      final tasks = await db.select(db.tasks).get();
      final task = tasks.first;

      expect(task.notes, ''); // default empty string
      expect(task.notesFormat, 'markdown'); // default markdown
      expect(task.sortOrder, 0); // default 0
      expect(task.isCompleted, false); // default false
      expect(task.isDeleted, false); // default false
      expect(task.dueDate, isNull); // nullable, no default
      expect(task.deferDate, isNull); // nullable, no default
      expect(task.completedAt, isNull); // nullable, no default
    });
  });

  group('Subtasks table schema', () {
    test('has all expected core columns', () {
      final table = db.subtasks;

      // Core subtask columns
      expect(table.id, isA<GeneratedColumn<String>>());
      expect(table.taskId, isA<GeneratedColumn<String>>());
      expect(table.title, isA<GeneratedColumn<String>>());
      expect(table.dueDate, isA<GeneratedColumn<DateTime>>());
      expect(table.isCompleted, isA<GeneratedColumn<bool>>());
      expect(table.sortOrder, isA<GeneratedColumn<int>>());
      expect(table.createdAt, isA<GeneratedColumn<DateTime>>());
    });

    test('has CRDT columns from CrdtColumns mixin', () {
      final table = db.subtasks;

      // CRDT columns added by CrdtColumns mixin
      expect(table.isDeleted, isA<GeneratedColumn<bool>>());
      expect(table.hlc, isA<GeneratedColumn<String>>());
      expect(table.nodeId, isA<GeneratedColumn<String>>());
      expect(table.modified, isA<GeneratedColumn<String>>());
    });

    test('primary key is text (UUIDv7), not integer auto-increment', () {
      final table = db.subtasks;

      // The id column should be a text column (for UUIDv7)
      expect(table.id, isA<GeneratedColumn<String>>());

      // Primary key should be the id column
      expect(table.$primaryKey, contains(table.id));
    });

    test('can insert and read a subtask with all fields', () async {
      final now = DateTime.now();
      final hlcValue = now.toIso8601String();

      // Insert parent task first (foreign key constraint)
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'parent-task-001',
              title: 'Parent Task',
              hlc: hlcValue,
              nodeId: 'test-node',
              modified: hlcValue,
            ),
          );

      // Insert subtask
      await db.into(db.subtasks).insert(
            SubtasksCompanion.insert(
              id: 'test-subtask-001',
              taskId: 'parent-task-001',
              title: 'Test Subtask',
              dueDate: Value(now.add(const Duration(days: 2))),
              sortOrder: const Value(3),
              hlc: hlcValue,
              nodeId: 'test-node',
              modified: hlcValue,
            ),
          );

      final subtasks = await db.select(db.subtasks).get();
      expect(subtasks, hasLength(1));

      final subtask = subtasks.first;
      expect(subtask.id, 'test-subtask-001');
      expect(subtask.taskId, 'parent-task-001');
      expect(subtask.title, 'Test Subtask');
      expect(subtask.dueDate, isNotNull);
      expect(subtask.isCompleted, false);
      expect(subtask.sortOrder, 3);
      expect(subtask.createdAt, isNotNull);

      // CRDT columns
      expect(subtask.isDeleted, false);
      expect(subtask.hlc, hlcValue);
      expect(subtask.nodeId, 'test-node');
      expect(subtask.modified, hlcValue);
    });

    test('subtask defaults are correct', () async {
      final hlcValue = DateTime.now().toIso8601String();

      // Insert parent task first
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'parent-task-defaults',
              title: 'Parent',
              hlc: hlcValue,
              nodeId: 'local',
              modified: hlcValue,
            ),
          );

      await db.into(db.subtasks).insert(
            SubtasksCompanion.insert(
              id: 'subtask-defaults',
              taskId: 'parent-task-defaults',
              title: 'Subtask Defaults',
              hlc: hlcValue,
              nodeId: 'local',
              modified: hlcValue,
            ),
          );

      final subtasks = await db.select(db.subtasks).get();
      final subtask = subtasks.first;

      expect(subtask.isCompleted, false); // default false
      expect(subtask.sortOrder, 0); // default 0
      expect(subtask.isDeleted, false); // default false
      expect(subtask.dueDate, isNull); // nullable, no default
    });
  });
}
