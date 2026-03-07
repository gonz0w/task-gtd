import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/contexts_table.dart';
import 'package:task_gtd/core/database/tables/projects_table.dart';
import 'package:task_gtd/core/database/tables/subtasks_table.dart';
import 'package:task_gtd/core/database/tables/tags_table.dart';
import 'package:task_gtd/core/database/tables/tasks_table.dart';

part 'search_dao.g.dart';

/// Data access object for cross-entity keyword search.
///
/// Executes a UNION ALL SQL query across tasks, subtasks, projects,
/// contexts, and tags tables. Returns raw maps suitable for mapping
/// to [SearchResultModel] in the repository layer.
///
/// Filters out CRDT tombstones (`isDeleted = true`).
/// Case-insensitive matching via `LOWER()`.
@DriftAccessor(tables: [Tasks, Subtasks, Projects, Contexts, Tags])
class SearchDao extends DatabaseAccessor<TasksDatabase>
    with _$SearchDaoMixin {
  SearchDao(super.db);

  /// Searches all entity tables for rows matching [query].
  ///
  /// Uses a UNION ALL query with LOWER() for case-insensitive
  /// `%query%` matching. Results are ordered by:
  ///   1. Exact title match first (case-insensitive)
  ///   2. Entity type priority: task > project > context > tag > subtask
  ///
  /// Returns a list of maps with keys:
  ///   entityType, entityId, title, snippet, parentId
  Future<List<Map<String, dynamic>>> searchAll(String query) async {
    final lowerQuery = query.toLowerCase();
    final likePattern = '%$lowerQuery%';

    final results = await customSelect(
      '''
      SELECT
        'task' AS entity_type,
        t.id AS entity_id,
        t.title AS title,
        CASE
          WHEN LOWER(t.notes) LIKE ? THEN SUBSTR(t.notes, MAX(1, INSTR(LOWER(t.notes), ?) - 40), 80)
          ELSE ''
        END AS snippet,
        t.project_id AS parent_id
      FROM tasks t
      WHERE t.is_deleted = 0
        AND (LOWER(t.title) LIKE ? OR LOWER(t.notes) LIKE ?)

      UNION ALL

      SELECT
        'subtask' AS entity_type,
        s.id AS entity_id,
        s.title AS title,
        '' AS snippet,
        s.task_id AS parent_id
      FROM subtasks s
      WHERE s.is_deleted = 0
        AND LOWER(s.title) LIKE ?

      UNION ALL

      SELECT
        'project' AS entity_type,
        p.id AS entity_id,
        p.name AS title,
        '' AS snippet,
        NULL AS parent_id
      FROM projects p
      WHERE p.is_deleted = 0
        AND LOWER(p.name) LIKE ?

      UNION ALL

      SELECT
        'context' AS entity_type,
        c.id AS entity_id,
        c.name AS title,
        '' AS snippet,
        NULL AS parent_id
      FROM contexts c
      WHERE c.is_deleted = 0
        AND LOWER(c.name) LIKE ?

      UNION ALL

      SELECT
        'tag' AS entity_type,
        tg.id AS entity_id,
        tg.name AS title,
        '' AS snippet,
        NULL AS parent_id
      FROM tags tg
      WHERE tg.is_deleted = 0
        AND LOWER(tg.name) LIKE ?

      ORDER BY
        CASE WHEN LOWER(title) = ? THEN 0 ELSE 1 END,
        CASE entity_type
          WHEN 'task' THEN 0
          WHEN 'project' THEN 1
          WHEN 'context' THEN 2
          WHEN 'tag' THEN 3
          WHEN 'subtask' THEN 4
        END
      LIMIT 50
      ''',
      variables: [
        Variable.withString(likePattern), // notes LIKE
        Variable.withString(lowerQuery), // INSTR for snippet offset
        Variable.withString(likePattern), // title LIKE
        Variable.withString(likePattern), // notes LIKE
        Variable.withString(likePattern), // subtask title LIKE
        Variable.withString(likePattern), // project name LIKE
        Variable.withString(likePattern), // context name LIKE
        Variable.withString(likePattern), // tag name LIKE
        Variable.withString(lowerQuery), // exact match comparison
      ],
    ).get();

    return results.map((row) {
      return {
        'entityType': row.data['entity_type'] as String,
        'entityId': row.data['entity_id'] as String,
        'title': row.data['title'] as String,
        'snippet': (row.data['snippet'] as String?) ?? '',
        'parentId': row.data['parent_id'] as String?,
      };
    }).toList();
  }
}
