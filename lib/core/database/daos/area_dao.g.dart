// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'area_dao.dart';

// ignore_for_file: type=lint
mixin _$AreaDaoMixin on DatabaseAccessor<TasksDatabase> {
  $AreasTable get areas => attachedDatabase.areas;
  $ProjectsTable get projects => attachedDatabase.projects;
  AreaDaoManager get managers => AreaDaoManager(this);
}

class AreaDaoManager {
  final _$AreaDaoMixin _db;
  AreaDaoManager(this._db);
  $$AreasTableTableManager get areas =>
      $$AreasTableTableManager(_db.attachedDatabase, _db.areas);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db.attachedDatabase, _db.projects);
}
