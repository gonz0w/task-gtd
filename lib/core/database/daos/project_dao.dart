import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/projects_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

part 'project_dao.g.dart';

/// Data access object for project CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Projects, Tasks])
class ProjectDao extends DatabaseAccessor<TasksDatabase>
    with _$ProjectDaoMixin {
  ProjectDao(super.db);

  /// Watches all non-deleted projects with task count and completed count.
  ///
  /// Left-joins tasks to compute progress per project.
  Stream<List<ProjectWithTaskCounts>> watchAllProjects() {
    final totalCount = tasks.id.count();
    final completedCount = tasks.isCompleted
        .caseMatch(when: {const Constant(true): const Constant(1)})
        .sum();

    final query = select(projects).join([
      leftOuterJoin(
        tasks,
        tasks.projectId.equalsExp(projects.id) &
            tasks.isDeleted.equals(false),
      ),
    ])
      ..where(projects.isDeleted.equals(false))
      ..addColumns([totalCount, completedCount])
      ..groupBy([projects.id])
      ..orderBy([OrderingTerm.asc(projects.sortOrder)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return ProjectWithTaskCounts(
          project: row.readTable(projects),
          taskCount: row.read(totalCount) ?? 0,
          taskCompleted: row.read(completedCount) ?? 0,
        );
      }).toList();
    });
  }

  /// Watches a single project by its [id].
  Stream<Project?> watchProjectById(String id) {
    return (select(projects)
          ..where(
            (p) => p.id.equals(id) & p.isDeleted.equals(false),
          ))
        .watchSingleOrNull();
  }

  /// Inserts a new project.
  Future<void> insertProject(ProjectsCompanion companion) {
    return into(projects).insert(companion);
  }

  /// Updates a project by its [id].
  Future<void> updateProject(String id, ProjectsCompanion companion) {
    return (update(projects)..where((p) => p.id.equals(id)))
        .write(companion);
  }

  /// Soft-deletes a project by setting isDeleted = true (CRDT tombstone).
  Future<void> softDeleteProject(String id) {
    return (update(projects)..where((p) => p.id.equals(id))).write(
      const ProjectsCompanion(isDeleted: Value(true)),
    );
  }

  /// Watches project progress (total and completed task counts).
  Stream<ProjectProgress> watchProjectProgress(String projectId) {
    final totalCount = tasks.id.count();
    final completedCount = tasks.isCompleted
        .caseMatch(when: {const Constant(true): const Constant(1)})
        .sum();

    final query = selectOnly(tasks)
      ..addColumns([totalCount, completedCount])
      ..where(tasks.projectId.equals(projectId))
      ..where(tasks.isDeleted.equals(false));

    return query.watchSingle().map((row) {
      return ProjectProgress(
        total: row.read(totalCount) ?? 0,
        completed: row.read(completedCount) ?? 0,
      );
    });
  }

  /// Watches the Next Action task for a project.
  ///
  /// Per CONTEXT.md: first incomplete task auto-selected as Next Action.
  /// If the project has a `pinnedNextActionId` and that task is still
  /// incomplete, use it instead. If the pinned task is completed or
  /// deleted, fall back to auto-detection.
  Stream<Task?> watchNextAction(String projectId) {
    // First, watch the project to get the pinned ID
    final projectQuery = select(projects)
      ..where(
        (p) => p.id.equals(projectId) & p.isDeleted.equals(false),
      );

    return projectQuery.watchSingleOrNull().asyncExpand((project) {
      if (project == null) return Stream.value(null);

      final pinnedId = project.pinnedNextActionId;

      if (pinnedId != null) {
        // Check if pinned task is still valid (incomplete, not deleted)
        final pinnedQuery = select(tasks)
          ..where(
            (t) =>
                t.id.equals(pinnedId) &
                t.isCompleted.equals(false) &
                t.isDeleted.equals(false),
          );

        return pinnedQuery.watchSingleOrNull().asyncExpand((pinnedTask) {
          if (pinnedTask != null) {
            return Stream.value(pinnedTask);
          }
          // Pinned task completed/deleted — fall back to auto-detect
          return _watchAutoNextAction(projectId);
        });
      }

      // No pin — auto-detect first incomplete task by sortOrder
      return _watchAutoNextAction(projectId);
    });
  }

  /// Auto-detects the next action: first incomplete task by sortOrder.
  Stream<Task?> _watchAutoNextAction(String projectId) {
    return (select(tasks)
          ..where(
            (t) =>
                t.projectId.equals(projectId) &
                t.isCompleted.equals(false) &
                t.isDeleted.equals(false),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Pins a task as the Next Action for a project.
  Future<void> pinNextAction(String projectId, String taskId) {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return (update(projects)..where((p) => p.id.equals(projectId))).write(
      ProjectsCompanion(
        pinnedNextActionId: Value(taskId),
        modified: Value(hlcValue),
      ),
    );
  }

  /// Clears the pinned Next Action for a project (resumes auto-detect).
  Future<void> unpinNextAction(String projectId) {
    final now = DateTime.now();
    final hlcValue = now.toIso8601String();

    return (update(projects)..where((p) => p.id.equals(projectId))).write(
      ProjectsCompanion(
        pinnedNextActionId: const Value(null),
        modified: Value(hlcValue),
      ),
    );
  }
}

/// Holds a [Project] row with computed task counts.
class ProjectWithTaskCounts {
  ProjectWithTaskCounts({
    required this.project,
    required this.taskCount,
    required this.taskCompleted,
  });

  final Project project;
  final int taskCount;
  final int taskCompleted;
}

/// Holds project progress (total and completed task counts).
class ProjectProgress {
  ProjectProgress({
    required this.total,
    required this.completed,
  });

  final int total;
  final int completed;
}
