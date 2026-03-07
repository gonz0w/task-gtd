import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Creates the tasks database executor with background isolate and WAL mode.
///
/// Uses [NativeDatabase.createInBackground] to prevent UI jank.
/// Configures a read pool of 4 isolates for parallel read operations.
/// Database file is stored at `<appSupportDir>/databases/tasks.db`.
LazyDatabase openTasksDatabase() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(dir.path, 'databases'));
    await dbDir.create(recursive: true);
    final file = File(p.join(dbDir.path, 'tasks.db'));

    return NativeDatabase.createInBackground(
      file,
      // Use 4 read isolates for parallel reads (WAL mode enabled)
      readPool: 4,
    );
  });
}

/// Creates the settings database executor (placeholder for future use).
///
/// Separate database file for app preferences and local settings.
LazyDatabase openSettingsDatabase() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(dir.path, 'databases'));
    await dbDir.create(recursive: true);
    final file = File(p.join(dbDir.path, 'settings.db'));

    return NativeDatabase.createInBackground(file);
  });
}
