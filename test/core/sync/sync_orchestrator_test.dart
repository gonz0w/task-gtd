import 'dart:convert';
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

void main() {
  late Directory tempDir;
  late Directory stateDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('sync_orch_test_');
    stateDir = Directory.systemTemp.createTempSync('sync_state_test_');
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
    stateDir.deleteSync(recursive: true);
  });

  /// Creates a fully wired SyncOrchestrator for a simulated device.
  _DeviceFixture createDevice(String nodeId) {
    final db = TasksDatabase(NativeDatabase.memory());
    final hlcService = HlcService(nodeId);
    final engine = ChangesetEngine(db, hlcService);
    final syncDir = SyncDirectory();
    syncDir.setForTesting(tempDir);
    final transport = FileTransport(syncDir);
    final syncState = SyncState(nodeId);
    syncState.setFileForTesting(
      File(p.join(stateDir.path, 'sync_state_$nodeId.json')),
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

  /// Helper to insert a task directly into a device's database.
  Future<void> insertTask(
    TasksDatabase db,
    HlcService hlcService, {
    required String id,
    String title = 'Test Task',
    String status = 'inbox',
    bool isDeleted = false,
  }) async {
    final hlc = hlcService.now();

    await db.customStatement(
      'INSERT INTO tasks (id, title, notes, notes_format, sort_order, '
      'is_completed, status, is_deleted, hlc, node_id, modified, '
      'eisenhower_quadrant) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        title,
        '',
        'markdown',
        0,
        0,
        status,
        isDeleted ? 1 : 0,
        hlc,
        hlcService.nodeId,
        hlc,
        'q2',
      ],
    );
  }

  group('SyncOrchestrator round-trip', () {
    test(
      'device A exports changeset → device B imports and merges → data matches',
      () async {
        final deviceA = createDevice('device-a');
        final deviceB = createDevice('device-b');

        // Device A creates a task
        await insertTask(
          deviceA.db,
          deviceA.hlcService,
          id: 'task-shared-1',
          title: 'Created on Device A',
        );

        // Device A exports
        await deviceA.orchestrator.exportChanges();

        // Verify a changeset file was written
        final deviceADir = Directory(p.join(tempDir.path, 'device-a'));
        final files = deviceADir.listSync();
        expect(files.length, 1);

        // Device B imports
        final result = await deviceB.orchestrator.importChanges();

        expect(result.nodesProcessed, 1);
        expect(result.changesetsProcessed, 1);
        expect(result.rowsInserted, 1);
        expect(result.rowsUpdated, 0);
        expect(result.rowsSkipped, 0);

        // Verify the task exists in Device B's database
        final rows = await deviceB.db
            .customSelect(
              'SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('task-shared-1')],
            )
            .get();
        expect(rows, hasLength(1));
        expect(rows.first.data['title'], 'Created on Device A');

        // Clean up
        await deviceA.db.close();
        await deviceB.db.close();
        deviceA.orchestrator.dispose();
        deviceB.orchestrator.dispose();
      },
    );
  });

  group('SyncOrchestrator import', () {
    test('import skips already-processed sequences', () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // Device A exports 2 changesets
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-1',
        title: 'Task 1',
      );
      await deviceA.orchestrator.exportChanges();

      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-2',
        title: 'Task 2',
      );
      await deviceA.orchestrator.exportChanges();

      // Device B imports all
      final result1 = await deviceB.orchestrator.importChanges();
      expect(result1.changesetsProcessed, 2);
      expect(result1.rowsInserted, 2);

      // Device A exports a 3rd changeset
      await insertTask(
        deviceA.db,
        deviceA.hlcService,
        id: 'task-3',
        title: 'Task 3',
      );
      await deviceA.orchestrator.exportChanges();

      // Device B imports again — should only get the new one
      final result2 = await deviceB.orchestrator.importChanges();
      expect(result2.changesetsProcessed, 1);
      expect(result2.rowsInserted, 1);

      // Verify all 3 tasks exist
      final rows = await deviceB.db
          .customSelect('SELECT * FROM tasks ORDER BY id')
          .get();
      expect(rows, hasLength(3));

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });

  group('SyncOrchestrator concurrency', () {
    test('concurrent sync calls do not overlap', () async {
      final deviceA = createDevice('device-a');
      final deviceB = createDevice('device-b');

      // Device A creates tasks and exports
      for (var i = 0; i < 5; i++) {
        await insertTask(
          deviceA.db,
          deviceA.hlcService,
          id: 'task-$i',
          title: 'Task $i',
        );
        await deviceA.orchestrator.exportChanges();
      }

      // Device B fires 3 concurrent imports
      final results = await Future.wait([
        deviceB.orchestrator.importChanges(),
        deviceB.orchestrator.importChanges(),
        deviceB.orchestrator.importChanges(),
      ]);

      // The first import gets all 5, subsequent imports get nothing
      // (because the lock serializes them and the first one processes all)
      final totalChangesets =
          results.fold<int>(0, (sum, r) => sum + r.changesetsProcessed);
      final totalInserted =
          results.fold<int>(0, (sum, r) => sum + r.rowsInserted);

      // All 5 changesets should be processed exactly once
      expect(totalChangesets, 5);
      expect(totalInserted, 5);

      // Verify all tasks exist
      final rows = await deviceB.db
          .customSelect('SELECT * FROM tasks')
          .get();
      expect(rows, hasLength(5));

      // Clean up
      await deviceA.db.close();
      await deviceB.db.close();
      deviceA.orchestrator.dispose();
      deviceB.orchestrator.dispose();
    });
  });

  group('SyncOrchestrator export', () {
    test('export with no changes produces no file', () async {
      final device = createDevice('device-a');

      await device.orchestrator.exportChanges();

      // No device directory should have been created with changeset files
      final deviceDir = Directory(p.join(tempDir.path, 'device-a'));
      if (deviceDir.existsSync()) {
        final changesetFiles = deviceDir
            .listSync()
            .where((f) =>
                f is File && p.basename(f.path).startsWith('changeset_'))
            .toList();
        expect(changesetFiles, isEmpty);
      }

      // Status should be synced (not error)
      expect(device.orchestrator.status.value, SyncStatus.synced);

      // Clean up
      await device.db.close();
      device.orchestrator.dispose();
    });

    test('export writes valid JSON changeset file', () async {
      final device = createDevice('device-a');

      await insertTask(
        device.db,
        device.hlcService,
        id: 'task-export-1',
        title: 'Export Me',
      );

      await device.orchestrator.exportChanges();

      final deviceDir = Directory(p.join(tempDir.path, 'device-a'));
      final files = deviceDir
          .listSync()
          .whereType<File>()
          .where((f) => p.basename(f.path).startsWith('changeset_'))
          .toList();
      expect(files, hasLength(1));

      // Verify the file contains valid JSON with our task
      final content = files.first.readAsStringSync();
      final decoded = jsonDecode(content) as Map<String, dynamic>;
      expect(decoded['version'], 1);
      expect(decoded['nodeId'], 'device-a');

      final tables = decoded['tables'] as Map<String, dynamic>;
      final tasks = tables['tasks'] as List;
      expect(tasks.first['id'], 'task-export-1');
      expect(tasks.first['title'], 'Export Me');

      // Clean up
      await device.db.close();
      device.orchestrator.dispose();
    });
  });

  group('SyncOrchestrator status', () {
    test('status transitions from idle → syncing → synced', () async {
      final device = createDevice('device-a');
      final statuses = <SyncStatus>[];

      device.orchestrator.status.addListener(() {
        statuses.add(device.orchestrator.status.value);
      });

      await insertTask(
        device.db,
        device.hlcService,
        id: 'task-status-1',
        title: 'Status Test',
      );

      await device.orchestrator.exportChanges();

      // Should have gone through syncing → synced
      expect(statuses, contains(SyncStatus.syncing));
      expect(statuses.last, SyncStatus.synced);

      // Clean up
      await device.db.close();
      device.orchestrator.dispose();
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
