import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/sync/changeset_engine.dart';
import 'package:task_gtd/core/sync/file_transport.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/core/sync/sync_directory.dart';
import 'package:task_gtd/core/sync/sync_orchestrator.dart';
import 'package:task_gtd/core/sync/sync_state.dart';

/// End-to-end two-device sync integration tests.
///
/// Simulates two devices syncing through a shared filesystem directory
/// to verify the full CRDT sync pipeline: export → file write → file read
/// → import → merge with HLC-based conflict resolution.
void main() {
  late Directory tempSyncDir;
  late Directory tempStateDir;

  setUp(() {
    tempSyncDir = Directory.systemTemp.createTempSync('sync_integ_test_');
    tempStateDir = Directory.systemTemp.createTempSync('sync_integ_state_');
  });

  tearDown(() {
    tempSyncDir.deleteSync(recursive: true);
    tempStateDir.deleteSync(recursive: true);
  });

  /// Creates a fully wired device fixture with its own database, HLC, and orchestrator.
  _DeviceFixture createDevice(String nodeId) {
    final db = TasksDatabase(NativeDatabase.memory());
    final hlcService = HlcService(nodeId);
    final engine = ChangesetEngine(db, hlcService);
    final syncDir = SyncDirectory();
    syncDir.setForTesting(tempSyncDir);
    final transport = FileTransport(syncDir);
    final syncState = SyncState(nodeId);
    syncState.setFileForTesting(
      File(p.join(tempStateDir.path, 'sync_state_$nodeId.json')),
    );

    final orchestrator = SyncOrchestrator(
      changesetEngine: engine,
      fileTransport: transport,
      syncDirectory: syncDir,
      syncState: syncState,
      hlcService: hlcService,
      localNodeId: nodeId,
    );

    return _DeviceFixture(
      db: db,
      hlcService: hlcService,
      engine: engine,
      orchestrator: orchestrator,
      syncState: syncState,
    );
  }

  /// Inserts a task directly into a device's database.
  Future<void> insertTask(
    TasksDatabase db,
    HlcService hlcService, {
    required String id,
    String title = 'Test Task',
    String status = 'inbox',
    bool isCompleted = false,
    bool isDeleted = false,
    String? projectId,
  }) async {
    final hlc = hlcService.now();

    await db.customStatement(
      'INSERT INTO tasks (id, title, notes, notes_format, sort_order, '
      'is_completed, status, is_deleted, hlc, node_id, modified, '
      'eisenhower_quadrant${projectId != null ? ', project_id' : ''}) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?${projectId != null ? ', ?' : ''})',
      [
        id,
        title,
        '',
        'markdown',
        0,
        isCompleted ? 1 : 0,
        status,
        isDeleted ? 1 : 0,
        hlc,
        hlcService.nodeId,
        hlc,
        'q2',
        if (projectId != null) projectId,
      ],
    );
  }

  /// Updates a task's title in the database.
  Future<void> updateTaskTitle(
    TasksDatabase db,
    HlcService hlcService, {
    required String id,
    required String newTitle,
  }) async {
    final hlc = hlcService.now();
    await db.customStatement(
      'UPDATE tasks SET title = ?, modified = ?, hlc = ?, node_id = ? WHERE id = ?',
      [newTitle, hlc, hlc, hlcService.nodeId, id],
    );
  }

  /// Marks a task as completed in the database.
  Future<void> completeTask(
    TasksDatabase db,
    HlcService hlcService, {
    required String id,
  }) async {
    final hlc = hlcService.now();
    final now = DateTime.now().toIso8601String();
    await db.customStatement(
      'UPDATE tasks SET is_completed = 1, completed_at = ?, modified = ?, hlc = ?, node_id = ? WHERE id = ?',
      [now, hlc, hlc, hlcService.nodeId, id],
    );
  }

  /// Soft-deletes a task in the database.
  Future<void> softDeleteTask(
    TasksDatabase db,
    HlcService hlcService, {
    required String id,
  }) async {
    final hlc = hlcService.now();
    await db.customStatement(
      'UPDATE tasks SET is_deleted = 1, modified = ?, hlc = ?, node_id = ? WHERE id = ?',
      [hlc, hlc, hlcService.nodeId, id],
    );
  }

  /// Reads all tasks from a database.
  Future<List<QueryRow>> readAllTasks(TasksDatabase db) async {
    return db.customSelect('SELECT * FROM tasks ORDER BY id').get();
  }

  /// Reads a specific task by ID.
  Future<QueryRow?> readTaskById(TasksDatabase db, String id) async {
    final rows = await db
        .customSelect(
          'SELECT * FROM tasks WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  /// Inserts a project directly into a device's database.
  Future<void> insertProject(
    TasksDatabase db,
    HlcService hlcService, {
    required String id,
    required String name,
  }) async {
    final hlc = hlcService.now();
    await db.customStatement(
      'INSERT INTO projects (id, name, sort_order, is_deleted, '
      'hlc, node_id, modified) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [id, name, 0, 0, hlc, hlcService.nodeId, hlc],
    );
  }

  // ─── Test 1: Basic sync ─────────────────────────────────────

  group('Integration: Basic sync', () {
    test('device A creates task → device B receives it after sync', () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // Device A creates a task
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-001',
        title: 'Buy groceries',
      );

      // Device A exports → writes changeset file to shared sync folder
      await deviceA.orchestrator.exportChanges();

      // Device B imports → reads changeset file, merges into local DB
      final result = await deviceB.orchestrator.importChanges();

      // Verify device B received the task
      expect(result.rowsInserted, 1);
      final task = await readTaskById(deviceB.db, 'task-001');
      expect(task, isNotNull);
      expect(task!.data['title'], 'Buy groceries');

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });

  // ─── Test 2: Concurrent edits ───────────────────────────────

  group('Integration: Concurrent edits', () {
    test('both devices create tasks independently → both converge', () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // Device A creates "Task A"
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-a',
        title: 'Task A',
      );

      // Device B creates "Task B"
      await insertTask(
        deviceB.db,
        deviceB.hlcService,
        id: 'task-b',
        title: 'Task B',
      );

      // Both export
      await deviceA.orchestrator.exportChanges();
      await deviceB.orchestrator.exportChanges();

      // Both import each other's changes
      await deviceA.orchestrator.importChanges();
      await deviceB.orchestrator.importChanges();

      // Both devices should have both tasks
      final tasksA = await readAllTasks(deviceA.db);
      final tasksB = await readAllTasks(deviceB.db);

      expect(tasksA, hasLength(2));
      expect(tasksB, hasLength(2));

      final titlesA = tasksA.map((r) => r.data['title']).toSet();
      final titlesB = tasksB.map((r) => r.data['title']).toSet();

      expect(titlesA, {'Task A', 'Task B'});
      expect(titlesB, {'Task A', 'Task B'});

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });

  // ─── Test 3: Conflict resolution ────────────────────────────

  group('Integration: Conflict resolution', () {
    test('same task edited on both devices → later HLC wins', () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // 1. Create initial task on device A
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-conflict',
        title: 'Original title',
      );

      // 2. Sync to device B
      await deviceA.orchestrator.exportChanges();
      await deviceB.orchestrator.importChanges();

      // Verify B has the task
      final beforeB = await readTaskById(deviceB.db, 'task-conflict');
      expect(beforeB!.data['title'], 'Original title');

      // 3. Device A updates (T1 — happens first)
      await updateTaskTitle(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-conflict',
        newTitle: 'Updated by A',
      );

      // Small delay to ensure different HLC timestamp
      await Future.delayed(const Duration(milliseconds: 10));

      // 4. Device B updates (T2 — happens slightly later, so HLC > T1)
      await updateTaskTitle(
        deviceB.db,
        deviceB.hlcService,
        id: 'task-conflict',
        newTitle: 'Updated by B',
      );

      // 5. Both export
      await deviceA.orchestrator.exportChanges();
      await deviceB.orchestrator.exportChanges();

      // 6. Both import
      await deviceA.orchestrator.importChanges();
      await deviceB.orchestrator.importChanges();

      // 7. Both should have "Updated by B" (T2 > T1, later HLC wins)
      final taskA = await readTaskById(deviceA.db, 'task-conflict');
      final taskB = await readTaskById(deviceB.db, 'task-conflict');

      expect(taskA!.data['title'], 'Updated by B');
      expect(taskB!.data['title'], 'Updated by B');

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });

  // ─── Test 4: Offline scenario ───────────────────────────────

  group('Integration: Offline scenario', () {
    test('device B edits offline, then syncs → both converge', () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // 1. Device A creates 3 tasks
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-1',
        title: 'Task 1',
      );
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-2',
        title: 'Task 2',
      );
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-3',
        title: 'Task 3',
      );

      // 2. Sync to device B
      await deviceA.orchestrator.exportChanges();
      await deviceB.orchestrator.importChanges();

      // Verify B has all 3
      expect(await readAllTasks(deviceB.db), hasLength(3));

      // 3. Device A completes "Task 2" (while B is "offline")
      await completeTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-2',
      );

      // 4. Device B edits "Task 3" title (while A is "offline")
      await updateTaskTitle(
        deviceB.db,
        deviceB.hlcService,
        id: 'task-3',
        newTitle: 'Task 3 Updated',
      );

      // 5. Both export
      await deviceA.orchestrator.exportChanges();
      await deviceB.orchestrator.exportChanges();

      // 6. Both import
      await deviceA.orchestrator.importChanges();
      await deviceB.orchestrator.importChanges();

      // 7. Assert: Both devices see "Task 2" completed AND "Task 3" updated
      final taskA2 = await readTaskById(deviceA.db, 'task-2');
      final taskB2 = await readTaskById(deviceB.db, 'task-2');
      expect(taskA2!.data['is_completed'], 1);
      expect(taskB2!.data['is_completed'], 1);

      final taskA3 = await readTaskById(deviceA.db, 'task-3');
      final taskB3 = await readTaskById(deviceB.db, 'task-3');
      expect(taskA3!.data['title'], 'Task 3 Updated');
      expect(taskB3!.data['title'], 'Task 3 Updated');

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });

  // ─── Test 5: Delete propagation ─────────────────────────────

  group('Integration: Delete propagation', () {
    test('soft-delete on device A → propagates to device B', () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // 1. Device A creates a task, syncs to B
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-delete',
        title: 'Delete Me',
      );
      await deviceA.orchestrator.exportChanges();
      await deviceB.orchestrator.importChanges();

      // Verify B has it
      final beforeB = await readTaskById(deviceB.db, 'task-delete');
      expect(beforeB!.data['is_deleted'], 0);

      // 2. Device A soft-deletes the task
      await softDeleteTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-delete',
      );

      // 3. Export A, import B
      await deviceA.orchestrator.exportChanges();
      await deviceB.orchestrator.importChanges();

      // 4. Device B has isDeleted=true
      final afterB = await readTaskById(deviceB.db, 'task-delete');
      expect(afterB!.data['is_deleted'], 1);

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });

  // ─── Test 6: Multi-table sync ───────────────────────────────

  group('Integration: Multi-table sync', () {
    test('projects with tasks sync across devices with FK integrity',
        () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // 1. Device A creates a project
      await insertProject(
        deviceA.db,
        deviceA.hlcService,
        id: 'proj-website',
        name: 'Website Redesign',
      );

      // 2. Device A creates two tasks in that project
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-design',
        title: 'Design mockups',
        projectId: 'proj-website',
      );
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-code',
        title: 'Implement frontend',
        projectId: 'proj-website',
      );

      // 3. Sync to device B
      await deviceA.orchestrator.exportChanges();
      final result = await deviceB.orchestrator.importChanges();

      // Should have imported project + 2 tasks = 3 rows
      expect(result.rowsInserted, 3);

      // 4. Verify device B has the project
      final projects = await deviceB.db
          .customSelect('SELECT * FROM projects WHERE id = ?',
              variables: [Variable.withString('proj-website')])
          .get();
      expect(projects, hasLength(1));
      expect(projects.first.data['name'], 'Website Redesign');

      // 5. Verify device B has both tasks with correct project_id FK
      final tasks = await deviceB.db
          .customSelect(
            'SELECT * FROM tasks WHERE project_id = ? ORDER BY id',
            variables: [Variable.withString('proj-website')],
          )
          .get();
      expect(tasks, hasLength(2));

      final titles = tasks.map((r) => r.data['title']).toSet();
      expect(titles, {'Design mockups', 'Implement frontend'});

      // Verify FK integrity — both tasks reference existing project
      for (final task in tasks) {
        expect(task.data['project_id'], 'proj-website');
      }

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });
}

/// Groups all the pieces needed for a simulated sync device.
class _DeviceFixture {
  const _DeviceFixture({
    required this.db,
    required this.hlcService,
    required this.engine,
    required this.orchestrator,
    required this.syncState,
  });

  final TasksDatabase db;
  final HlcService hlcService;
  final ChangesetEngine engine;
  final SyncOrchestrator orchestrator;
  final SyncState syncState;
}
