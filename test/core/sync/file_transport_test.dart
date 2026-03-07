import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:task_gtd/core/sync/file_transport.dart';
import 'package:task_gtd/core/sync/sync_directory.dart';

void main() {
  late Directory tempDir;
  late SyncDirectory syncDirectory;
  late FileTransport transport;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('file_transport_test_');
    syncDirectory = SyncDirectory();
    syncDirectory.setForTesting(tempDir);
    transport = FileTransport(syncDirectory);
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  /// Helper to create a valid changeset JSON string.
  String makeChangesetJson({
    String nodeId = 'device-a',
    String title = 'Test Task',
  }) {
    return jsonEncode({
      'version': 1,
      'nodeId': nodeId,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': {
        'tasks': [
          {'id': 'task-1', 'title': title},
        ],
      },
    });
  }

  group('FileTransport writeChangeset', () {
    test('creates correctly numbered files starting from 1', () async {
      final json = makeChangesetJson();

      final file1 = await transport.writeChangeset('device-a', json);
      final file2 = await transport.writeChangeset('device-a', json);
      final file3 = await transport.writeChangeset('device-a', json);

      expect(p.basename(file1.path), 'changeset_000001.json');
      expect(p.basename(file2.path), 'changeset_000002.json');
      expect(p.basename(file3.path), 'changeset_000003.json');
    });

    test('writes to device-specific subdirectory', () async {
      final json = makeChangesetJson();
      final file = await transport.writeChangeset('device-a', json);

      final relativePath = p.relative(file.path, from: tempDir.path);
      expect(relativePath, startsWith('device-a'));
    });

    test('file contains valid JSON', () async {
      final json = makeChangesetJson(title: 'My Task');
      final file = await transport.writeChangeset('device-a', json);

      final content = await file.readAsString();
      final decoded = jsonDecode(content) as Map<String, dynamic>;
      expect(decoded['version'], 1);
      expect(decoded['nodeId'], 'device-a');

      final tables = decoded['tables'] as Map<String, dynamic>;
      final tasks = tables['tasks'] as List;
      expect(tasks.first['title'], 'My Task');
    });

    test('atomic write produces complete file (no temp file remains)', () async {
      final json = makeChangesetJson();
      await transport.writeChangeset('device-a', json);

      final deviceDir = Directory(p.join(tempDir.path, 'device-a'));
      final files = deviceDir.listSync();

      // No temp files should remain
      final tempFiles = files.where(
        (f) => p.basename(f.path).startsWith('.tmp_'),
      );
      expect(tempFiles, isEmpty);

      // Exactly one changeset file
      final changesetFiles = files.where(
        (f) => p.basename(f.path).startsWith('changeset_'),
      );
      expect(changesetFiles, hasLength(1));
    });
  });

  group('FileTransport readNewChangesets', () {
    test('returns files in sequence order', () async {
      final json1 = makeChangesetJson(title: 'First');
      final json2 = makeChangesetJson(title: 'Second');
      final json3 = makeChangesetJson(title: 'Third');

      await transport.writeChangeset('device-b', json1);
      await transport.writeChangeset('device-b', json2);
      await transport.writeChangeset('device-b', json3);

      final changesets = await transport.readNewChangesets('device-b');

      expect(changesets, hasLength(3));
      expect(changesets[0].sequence, 1);
      expect(changesets[1].sequence, 2);
      expect(changesets[2].sequence, 3);

      // Verify content order
      final decoded1 = jsonDecode(changesets[0].content) as Map<String, dynamic>;
      final decoded3 = jsonDecode(changesets[2].content) as Map<String, dynamic>;
      final tasks1 = (decoded1['tables'] as Map<String, dynamic>)['tasks'] as List;
      final tasks3 = (decoded3['tables'] as Map<String, dynamic>)['tasks'] as List;
      expect(tasks1.first['title'], 'First');
      expect(tasks3.first['title'], 'Third');
    });

    test('afterSequence filters correctly', () async {
      final json = makeChangesetJson();

      await transport.writeChangeset('device-b', json);
      await transport.writeChangeset('device-b', json);
      await transport.writeChangeset('device-b', json);
      await transport.writeChangeset('device-b', json);

      final changesets = await transport.readNewChangesets(
        'device-b',
        afterSequence: 2,
      );

      expect(changesets, hasLength(2));
      expect(changesets[0].sequence, 3);
      expect(changesets[1].sequence, 4);
    });

    test('returns empty list for nonexistent device', () async {
      final changesets = await transport.readNewChangesets('nonexistent');

      // getDeviceDir creates the directory, so it exists but is empty
      expect(changesets, isEmpty);
    });

    test('skips non-changeset files', () async {
      final json = makeChangesetJson();
      await transport.writeChangeset('device-b', json);

      // Create a non-changeset file in the same directory
      final deviceDir = Directory(p.join(tempDir.path, 'device-b'));
      File(p.join(deviceDir.path, 'other_file.txt'))
          .writeAsStringSync('not a changeset');

      final changesets = await transport.readNewChangesets('device-b');

      expect(changesets, hasLength(1));
      expect(changesets.first.nodeId, 'device-b');
    });

    test('skips empty files gracefully', () async {
      final json = makeChangesetJson();
      await transport.writeChangeset('device-b', json);

      // Create an empty changeset file
      final deviceDir = Directory(p.join(tempDir.path, 'device-b'));
      File(p.join(deviceDir.path, 'changeset_000002.json'))
          .writeAsStringSync('');

      final changesets = await transport.readNewChangesets('device-b');

      // Only the valid changeset should be returned
      expect(changesets, hasLength(1));
      expect(changesets.first.sequence, 1);
    });

    test('all changeset files have correct nodeId', () async {
      final json = makeChangesetJson();
      await transport.writeChangeset('device-b', json);
      await transport.writeChangeset('device-b', json);

      final changesets = await transport.readNewChangesets('device-b');

      for (final cs in changesets) {
        expect(cs.nodeId, 'device-b');
      }
    });
  });

  group('SyncDirectory', () {
    test('listRemoteNodeIds excludes local node', () async {
      // Create directories for multiple devices
      Directory(p.join(tempDir.path, 'device-a')).createSync();
      Directory(p.join(tempDir.path, 'device-b')).createSync();
      Directory(p.join(tempDir.path, 'device-c')).createSync();

      final remoteIds = await syncDirectory.listRemoteNodeIds('device-a');

      expect(remoteIds, hasLength(2));
      expect(remoteIds, contains('device-b'));
      expect(remoteIds, contains('device-c'));
      expect(remoteIds, isNot(contains('device-a')));
    });

    test('getDeviceDir creates directory if not exists', () async {
      final deviceDir = await syncDirectory.getDeviceDir('new-device');

      expect(deviceDir.existsSync(), true);
      expect(p.basename(deviceDir.path), 'new-device');
    });
  });
}
