import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/daos/area_dao.dart';
import 'package:task_gtd/core/database/daos/context_dao.dart';
import 'package:task_gtd/core/database/daos/habit_completion_dao.dart';
import 'package:task_gtd/core/database/daos/habit_dao.dart';
import 'package:task_gtd/core/database/daos/project_dao.dart';
import 'package:task_gtd/core/database/daos/review_dao.dart';
import 'package:task_gtd/core/database/daos/search_dao.dart';
import 'package:task_gtd/core/database/daos/settings_dao.dart';
import 'package:task_gtd/core/database/daos/subtask_dao.dart';
import 'package:task_gtd/core/database/daos/tag_dao.dart';
import 'package:task_gtd/core/database/daos/task_dao.dart';
import 'package:task_gtd/core/database/tables/areas_table.dart';
import 'package:task_gtd/core/database/tables/contexts_table.dart';
import 'package:task_gtd/core/database/tables/habit_completions_table.dart';
import 'package:task_gtd/core/database/tables/habits_table.dart';
import 'package:task_gtd/core/database/tables/projects_table.dart';
import 'package:task_gtd/core/database/tables/reviews_table.dart';
import 'package:task_gtd/core/database/tables/settings_table.dart';
import 'package:task_gtd/core/database/tables/subtasks_table.dart';
import 'package:task_gtd/core/database/tables/tags_table.dart';
import 'package:task_gtd/core/database/tables/task_tags_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

part 'database.g.dart';

/// Main Drift database for TaskGTD.
///
/// Contains all GTD entity tables with CrdtColumns mixin
/// for CRDT-based conflict resolution, plus device-local settings
/// and review sessions.
@DriftDatabase(
  tables: [
    Tasks,
    Subtasks,
    Projects,
    Areas,
    Contexts,
    Tags,
    TaskTags,
    Settings,
    ReviewSessions,
    Habits,
    HabitCompletions,
  ],
  daos: [
    TaskDao,
    SubtaskDao,
    ProjectDao,
    AreaDao,
    ContextDao,
    TagDao,
    SearchDao,
    SettingsDao,
    ReviewDao,
    HabitDao,
    HabitCompletionDao,
  ],
)
class TasksDatabase extends _$TasksDatabase {
  TasksDatabase(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          // Create all new GTD entity tables.
          await m.createTable(areas);
          await m.createTable(projects);
          await m.createTable(contexts);
          await m.createTable(tags);
          await m.createTable(taskTags);

          // Add new columns to the existing tasks table.
          await m.addColumn(tasks, tasks.projectId);
          await m.addColumn(tasks, tasks.contextId);
          await m.addColumn(tasks, tasks.status);
          await m.addColumn(tasks, tasks.waitingForPerson);
          await m.addColumn(tasks, tasks.waitingForDate);
          await m.addColumn(tasks, tasks.recurrenceRule);
          await m.addColumn(tasks, tasks.recurrenceType);
        }
        if (from < 3) {
          // Add pinnedNextActionId column to projects table.
          await m.addColumn(projects, projects.pinnedNextActionId);
        }
        if (from < 4) {
          // Add Eisenhower quadrant column to tasks table.
          await m.addColumn(tasks, tasks.eisenhowerQuadrant);
        }
        if (from < 5) {
          // Add device-local settings key-value table.
          await m.createTable(settings);
        }
        if (from < 6) {
          // Add device-local review sessions table.
          await m.createTable(reviewSessions);
        }
        if (from < 7) {
          // Add energy level and time estimate columns to tasks table.
          await m.addColumn(tasks, tasks.energyLevel);
          await m.addColumn(tasks, tasks.estimatedMinutes);
        }
        if (from < 8) {
          // Add habit tracking tables.
          await m.createTable(habits);
          await m.createTable(habitCompletions);
        }
      },
    );
  }
}
