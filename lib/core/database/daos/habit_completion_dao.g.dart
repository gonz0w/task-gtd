// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_completion_dao.dart';

// ignore_for_file: type=lint
mixin _$HabitCompletionDaoMixin on DatabaseAccessor<TasksDatabase> {
  $AreasTable get areas => attachedDatabase.areas;
  $ProjectsTable get projects => attachedDatabase.projects;
  $ContextsTable get contexts => attachedDatabase.contexts;
  $TasksTable get tasks => attachedDatabase.tasks;
  $HabitsTable get habits => attachedDatabase.habits;
  $HabitCompletionsTable get habitCompletions =>
      attachedDatabase.habitCompletions;
  HabitCompletionDaoManager get managers => HabitCompletionDaoManager(this);
}

class HabitCompletionDaoManager {
  final _$HabitCompletionDaoMixin _db;
  HabitCompletionDaoManager(this._db);
  $$AreasTableTableManager get areas =>
      $$AreasTableTableManager(_db.attachedDatabase, _db.areas);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db.attachedDatabase, _db.projects);
  $$ContextsTableTableManager get contexts =>
      $$ContextsTableTableManager(_db.attachedDatabase, _db.contexts);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
  $$HabitsTableTableManager get habits =>
      $$HabitsTableTableManager(_db.attachedDatabase, _db.habits);
  $$HabitCompletionsTableTableManager get habitCompletions =>
      $$HabitCompletionsTableTableManager(
        _db.attachedDatabase,
        _db.habitCompletions,
      );
}
