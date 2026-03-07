import 'package:drift/drift.dart';
import 'package:task_gtd/core/database/database.dart';
import 'package:task_gtd/core/database/tables/areas_table.dart';
import 'package:task_gtd/core/database/tables/projects_table.dart';

part 'area_dao.g.dart';

/// Data access object for area CRUD operations.
///
/// All reads filter out `isDeleted = true` (CRDT tombstones).
/// All deletes are soft-deletes — never `DELETE FROM`.
@DriftAccessor(tables: [Areas, Projects])
class AreaDao extends DatabaseAccessor<TasksDatabase> with _$AreaDaoMixin {
  AreaDao(super.db);

  /// Watches all non-deleted areas, ordered by sortOrder.
  Stream<List<Area>> watchAllAreas() {
    return (select(areas)
          ..where((a) => a.isDeleted.equals(false))
          ..orderBy([(a) => OrderingTerm.asc(a.sortOrder)]))
        .watch();
  }

  /// Inserts a new area.
  Future<void> insertArea(AreasCompanion companion) {
    return into(areas).insert(companion);
  }

  /// Updates an area by its [id].
  Future<void> updateArea(String id, AreasCompanion companion) {
    return (update(areas)..where((a) => a.id.equals(id)))
        .write(companion);
  }

  /// Soft-deletes an area by setting isDeleted = true (CRDT tombstone).
  Future<void> softDeleteArea(String id) {
    return (update(areas)..where((a) => a.id.equals(id))).write(
      const AreasCompanion(isDeleted: Value(true)),
    );
  }

  /// Watches an area with its projects (for dashboard view).
  Stream<AreaWithProjects> watchAreaWithProjects(String areaId) {
    final areaQuery = select(areas)
      ..where((a) => a.id.equals(areaId) & a.isDeleted.equals(false));

    final projectsQuery = select(projects)
      ..where(
        (p) => p.areaId.equals(areaId) & p.isDeleted.equals(false),
      )
      ..orderBy([(p) => OrderingTerm.asc(p.sortOrder)]);

    return areaQuery.watchSingleOrNull().asyncExpand((area) {
      if (area == null) {
        return Stream.value(
          AreaWithProjects(area: null, projects: []),
        );
      }
      return projectsQuery.watch().map((projectList) {
        return AreaWithProjects(area: area, projects: projectList);
      });
    });
  }
}

/// Holds an [Area] with its child projects.
class AreaWithProjects {
  AreaWithProjects({
    required this.area,
    required this.projects,
  });

  final Area? area;
  final List<Project> projects;
}
