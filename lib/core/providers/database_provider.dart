import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/core/database/connection/database_connection.dart';
import 'package:task_gtd/core/database/database.dart';

/// Provides the singleton [TasksDatabase] instance.
///
/// Kept alive for the app's lifetime since the database
/// should persist across navigation and state changes.
final databaseProvider = Provider<TasksDatabase>((ref) {
  final db = TasksDatabase(openTasksDatabase());
  ref.onDispose(db.close);
  return db;
});
