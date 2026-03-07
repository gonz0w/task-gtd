import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/daos/subtask_dao.dart';
import 'package:task_gtd/core/database/daos/task_dao.dart';
import 'package:task_gtd/core/database/tables/subtasks_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

part 'database.g.dart';

/// Main Drift database for TaskGTD.
///
/// Contains [Tasks] and [Subtasks] tables, both with CrdtColumns mixin
/// for CRDT-based conflict resolution.
@DriftDatabase(tables: [Tasks, Subtasks], daos: [TaskDao, SubtaskDao])
class TasksDatabase extends _$TasksDatabase {
  TasksDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
    );
  }
}
