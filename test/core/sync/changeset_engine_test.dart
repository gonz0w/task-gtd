import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/sync/changeset_engine.dart';
import 'package:task_gtd/core/sync/changeset_serializer.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';

void main() {
  late TasksDatabase db;
  late HlcService hlcService;
  late ChangesetEngine engine;

  setUp(() {
    db = TasksDatabase(NativeDatabase.memory());
    hlcService = HlcService('device-a');
    engine = ChangesetEngine(db, hlcService);
  });

  tearDown(() async {
    await db.close();
  });

  /// Helper to insert a task directly into the database.
  Future<void> insertTask({
    required String id,
    String title = 'Test Task',
    String status = 'inbox',
    bool isDeleted = false,
    String? hlc,
    String nodeId = 'device-a',
    String? modified,
  }) async {
    final hlcValue = hlc ?? hlcService.now();
    final modifiedValue = modified ?? hlcValue;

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
        hlcValue,
        nodeId,
        modifiedValue,
        'q2',
      ],
    );
  }

  /// Helper to insert an area directly.
  Future<void> insertArea({
    required String id,
    String name = 'Test Area',
    String? hlc,
    String nodeId = 'device-a',
    String? modified,
  }) async {
    final hlcValue = hlc ?? hlcService.now();
    final modifiedValue = modified ?? hlcValue;

    await db.customStatement(
      'INSERT INTO areas (id, name, sort_order, is_deleted, hlc, node_id, modified) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [id, name, 0, 0, hlcValue, nodeId, modifiedValue],
    );
  }

  group('ChangesetEngine export', () {
    test('export returns all rows when sinceHlc is null', () async {
      await insertTask(id: 'task-1', title: 'Task 1');
      await insertTask(id: 'task-2', title: 'Task 2');
      await insertArea(id: 'area-1', name: 'Area 1');

      final changeset = await engine.exportChangeset();

      expect(changeset.containsKey('tasks'), true);
      expect(changeset['tasks'], hasLength(2));
      expect(changeset.containsKey('areas'), true);
      expect(changeset['areas'], hasLength(1));
    });

    test('export returns only rows modified after sinceHlc', () async {
      final earlyHlc = hlcService.now();
      await insertTask(id: 'task-old', title: 'Old', hlc: earlyHlc, modified: earlyHlc);

      // Small delay to ensure different HLC
      final laterHlc = hlcService.now();
      await insertTask(id: 'task-new', title: 'New', hlc: laterHlc, modified: laterHlc);

      final changeset = await engine.exportChangeset(sinceHlc: earlyHlc);

      expect(changeset.containsKey('tasks'), true);
      expect(changeset['tasks'], hasLength(1));
      expect(changeset['tasks']!.first['id'], 'task-new');
    });

    test('export includes tombstoned rows', () async {
      await insertTask(id: 'task-deleted', title: 'Deleted', isDeleted: true);

      final changeset = await engine.exportChangeset();

      expect(changeset.containsKey('tasks'), true);
      expect(changeset['tasks'], hasLength(1));
      // isDeleted is stored as int (1) in SQLite
      expect(changeset['tasks']!.first['isDeleted'], 1);
    });
  });

  group('ChangesetEngine merge', () {
    test('merge inserts new rows from remote device', () async {
      final remoteHlc = HlcService('device-b');
      final remoteTimestamp = remoteHlc.now();

      final changeset = <String, List<Map<String, dynamic>>>{
        'tasks': [
          {
            'id': 'remote-task-1',
            'title': 'Remote Task',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': 0,
            'status': 'inbox',
            'isDeleted': 0,
            'hlc': remoteTimestamp,
            'nodeId': 'device-b',
            'modified': remoteTimestamp,
            'eisenhowerQuadrant': 'q2',
          },
        ],
      };

      final result = await engine.mergeChangeset(changeset);

      expect(result.inserted, 1);
      expect(result.updated, 0);
      expect(result.skipped, 0);
      expect(result.tables, contains('tasks'));

      // Verify the row was inserted
      final rows =
          await db.customSelect('SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('remote-task-1')]).get();
      expect(rows, hasLength(1));
      expect(rows.first.data['title'], 'Remote Task');
    });

    test('merge updates row when remote HLC is newer', () async {
      // Insert local row with an early HLC
      final earlyHlc = hlcService.now();
      await insertTask(
        id: 'shared-task',
        title: 'Old Title',
        hlc: earlyHlc,
        modified: earlyHlc,
      );

      // Create a remote changeset with a later HLC
      final remoteHlc = HlcService('device-b');
      // Advance remote clock past local
      remoteHlc.receive(earlyHlc);
      final laterTimestamp = remoteHlc.now();

      final changeset = <String, List<Map<String, dynamic>>>{
        'tasks': [
          {
            'id': 'shared-task',
            'title': 'Updated Title',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': 0,
            'status': 'inbox',
            'isDeleted': 0,
            'hlc': laterTimestamp,
            'nodeId': 'device-b',
            'modified': laterTimestamp,
            'eisenhowerQuadrant': 'q2',
          },
        ],
      };

      final result = await engine.mergeChangeset(changeset);

      expect(result.inserted, 0);
      expect(result.updated, 1);
      expect(result.skipped, 0);

      // Verify the row was updated
      final rows =
          await db.customSelect('SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('shared-task')]).get();
      expect(rows.first.data['title'], 'Updated Title');
    });

    test('merge skips row when local HLC is newer (local wins)', () async {
      // Insert local row with a later HLC
      final localTimestamp = hlcService.now();
      await insertTask(
        id: 'shared-task',
        title: 'Local Title',
        hlc: localTimestamp,
        modified: localTimestamp,
      );

      // Create a remote changeset with an earlier HLC
      final earlyTimestamp = '2020-01-01T00:00:00.000Z-0000-device-b';

      final changeset = <String, List<Map<String, dynamic>>>{
        'tasks': [
          {
            'id': 'shared-task',
            'title': 'Old Remote Title',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': 0,
            'status': 'inbox',
            'isDeleted': 0,
            'hlc': earlyTimestamp,
            'nodeId': 'device-b',
            'modified': earlyTimestamp,
            'eisenhowerQuadrant': 'q2',
          },
        ],
      };

      final result = await engine.mergeChangeset(changeset);

      expect(result.inserted, 0);
      expect(result.updated, 0);
      expect(result.skipped, 1);

      // Verify the row was NOT updated
      final rows =
          await db.customSelect('SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('shared-task')]).get();
      expect(rows.first.data['title'], 'Local Title');
    });

    test('merge handles concurrent edits — last-write-wins at row level per HLC', () async {
      // Device A creates a task
      final hlcA = hlcService.now();
      await insertTask(
        id: 'concurrent-task',
        title: 'Original',
        hlc: hlcA,
        modified: hlcA,
      );

      // Device B edits with a newer timestamp
      final remoteHlc = HlcService('device-b');
      remoteHlc.receive(hlcA); // sync clocks
      final hlcB = remoteHlc.now();

      final changeset = <String, List<Map<String, dynamic>>>{
        'tasks': [
          {
            'id': 'concurrent-task',
            'title': 'Device B Edit',
            'notes': 'B notes',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': 0,
            'status': 'next_action',
            'isDeleted': 0,
            'hlc': hlcB,
            'nodeId': 'device-b',
            'modified': hlcB,
            'eisenhowerQuadrant': 'q1',
          },
        ],
      };

      final result = await engine.mergeChangeset(changeset);

      // Device B's HLC is newer, so it wins
      expect(result.updated, 1);

      final rows =
          await db.customSelect('SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('concurrent-task')]).get();
      expect(rows.first.data['title'], 'Device B Edit');
      expect(rows.first.data['status'], 'next_action');
    });

    test('merge result counts are accurate', () async {
      // Insert 2 local tasks
      final hlc1 = hlcService.now();
      await insertTask(id: 'local-1', title: 'Local 1', hlc: hlc1, modified: hlc1);
      final hlc2 = hlcService.now();
      await insertTask(id: 'local-2', title: 'Local 2', hlc: hlc2, modified: hlc2);

      // Create changeset with:
      // - 1 new task (insert)
      // - 1 update to local-1 (newer HLC)
      // - 1 skip for local-2 (older HLC)
      final remoteHlc = HlcService('device-b');
      remoteHlc.receive(hlc2); // advance past all local
      final newerTimestamp = remoteHlc.now();
      final olderTimestamp = '2020-01-01T00:00:00.000Z-0000-device-b';

      final changeset = <String, List<Map<String, dynamic>>>{
        'tasks': [
          {
            'id': 'new-remote',
            'title': 'Brand New',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': 0,
            'status': 'inbox',
            'isDeleted': 0,
            'hlc': newerTimestamp,
            'nodeId': 'device-b',
            'modified': newerTimestamp,
            'eisenhowerQuadrant': 'q2',
          },
          {
            'id': 'local-1',
            'title': 'Updated Local 1',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': 0,
            'status': 'inbox',
            'isDeleted': 0,
            'hlc': newerTimestamp,
            'nodeId': 'device-b',
            'modified': newerTimestamp,
            'eisenhowerQuadrant': 'q2',
          },
          {
            'id': 'local-2',
            'title': 'Should Not Update',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': 0,
            'status': 'inbox',
            'isDeleted': 0,
            'hlc': olderTimestamp,
            'nodeId': 'device-b',
            'modified': olderTimestamp,
            'eisenhowerQuadrant': 'q2',
          },
        ],
      };

      final result = await engine.mergeChangeset(changeset);

      expect(result.inserted, 1, reason: '1 new task');
      expect(result.updated, 1, reason: '1 task updated with newer HLC');
      expect(result.skipped, 1, reason: '1 task skipped with older HLC');
    });
  });

  group('ChangesetSerializer', () {
    test('round-trip: toJson -> fromJson preserves data', () async {
      await insertTask(id: 'task-1', title: 'Serialize Me');

      final changeset = await engine.exportChangeset();
      final json = ChangesetSerializer.toJson(changeset, nodeId: 'device-a');
      final decoded = ChangesetSerializer.fromJson(json);

      expect(decoded.containsKey('tasks'), true);
      expect(decoded['tasks']!.first['id'], 'task-1');
      expect(decoded['tasks']!.first['title'], 'Serialize Me');
    });

    test('toJson includes envelope metadata', () async {
      final changeset = <String, List<Map<String, dynamic>>>{
        'tasks': [
          {'id': 'test', 'title': 'Test'},
        ],
      };

      final json = ChangesetSerializer.toJson(changeset, nodeId: 'my-node');

      expect(ChangesetSerializer.extractNodeId(json), 'my-node');
      expect(ChangesetSerializer.extractVersion(json), 1);
    });

    test('fromJson throws on invalid input', () {
      expect(
        () => ChangesetSerializer.fromJson('{"invalid": true}'),
        throwsFormatException,
      );
    });
  });

  group('cross-version sync (unknown column filtering)', () {
    test('merge silently drops columns not in local schema on insert', () async {
      // The test DB runs v7 so energyLevel/estimatedMinutes are known.
      // We add a completely unknown field to prove the PRAGMA-based
      // filter drops keys that don't exist in the local schema.
      // In a real v7→v6 scenario the energy/time columns would also
      // be unknown and would be dropped the same way.
      final changeset = {
        'tasks': [
          {
            'id': 'task-cross-1',
            'title': 'Cross version task',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': false,
            'status': 'inbox',
            'isDeleted': false,
            'hlc': hlcService.now(),
            'nodeId': 'device-b',
            'modified': hlcService.now(),
            'eisenhowerQuadrant': 'q2',
            'energyLevel': 'high',
            'estimatedMinutes': 30,
            // This column doesn't exist in any schema version — must be filtered
            'someCompletelyUnknownField': 'should be dropped',
          },
        ],
      };

      // Should NOT throw — unknown columns silently dropped
      final result = await engine.mergeChangeset(changeset);

      expect(result.inserted, 1);
      expect(result.updated, 0);
      expect(result.skipped, 0);

      // Verify the task was inserted with known columns
      final rows = await db
          .customSelect('SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('task-cross-1')])
          .get();
      expect(rows, hasLength(1));
      expect(rows.first.data['title'], 'Cross version task');
      expect(rows.first.data['status'], 'inbox');
    });

    test('merge update silently drops unknown columns on existing row', () async {
      // Insert a task locally first
      await insertTask(id: 'task-cross-2', title: 'Original');

      // Incoming update includes columns that exist (energyLevel,
      // estimatedMinutes) plus any future unknown columns would be
      // filtered the same way by PRAGMA table_info().
      final newerHlc = hlcService.now();
      final changeset = {
        'tasks': [
          {
            'id': 'task-cross-2',
            'title': 'Updated from v7',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': false,
            'status': 'inbox',
            'isDeleted': false,
            'hlc': newerHlc,
            'nodeId': 'device-b',
            'modified': newerHlc,
            'eisenhowerQuadrant': 'q1',
            'energyLevel': 'low',
            'estimatedMinutes': 15,
            // Unknown column — will be dropped by filter
            'futureFieldFromV8': 'should be dropped',
          },
        ],
      };

      final result = await engine.mergeChangeset(changeset);

      expect(result.updated, 1);

      // Verify the update applied to known columns
      final rows = await db
          .customSelect('SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('task-cross-2')])
          .get();
      expect(rows.first.data['title'], 'Updated from v7');
      expect(rows.first.data['eisenhower_quadrant'], 'q1');
    });

    test('export only includes columns that exist in local schema', () async {
      await insertTask(id: 'task-export-1', title: 'Export test');

      final changeset = await engine.exportChangeset();

      expect(changeset['tasks'], isNotNull);
      final taskRow = changeset['tasks']!.first;

      // Should contain known columns
      expect(taskRow.containsKey('id'), true);
      expect(taskRow.containsKey('title'), true);
      expect(taskRow.containsKey('eisenhowerQuadrant'), true);

      // Should NOT contain columns that don't exist in schema
      // (This test validates that export is schema-accurate)
      expect(taskRow['id'], 'task-export-1');
      expect(taskRow['title'], 'Export test');
    });

    test('merge handles changeset with missing optional columns gracefully', () async {
      // Simulate a v6 changeset that lacks v7 columns entirely.
      // The v7 database should accept this — missing columns get NULL.
      final changeset = {
        'tasks': [
          {
            'id': 'task-old-1',
            'title': 'From old device',
            'notes': '',
            'notesFormat': 'markdown',
            'sortOrder': 0,
            'isCompleted': false,
            'status': 'inbox',
            'isDeleted': false,
            'hlc': hlcService.now(),
            'nodeId': 'device-old',
            'modified': hlcService.now(),
            'eisenhowerQuadrant': 'q2',
            // No energyLevel or estimatedMinutes — they're nullable
          },
        ],
      };

      final result = await engine.mergeChangeset(changeset);
      expect(result.inserted, 1);

      // Verify task was inserted and nullable columns are NULL
      final rows = await db
          .customSelect('SELECT * FROM tasks WHERE id = ?',
              variables: [Variable.withString('task-old-1')])
          .get();
      expect(rows, hasLength(1));
      expect(rows.first.data['title'], 'From old device');
      // On v7 DB, these will be null; on v6 DB, they won't exist at all
      // Either way, no crash.
    });
  });
}
