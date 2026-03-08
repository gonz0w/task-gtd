---
phase: quick-04
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - lib/core/database/daos/task_dao.dart
  - lib/features/tasks/data/task_repository.dart
  - lib/features/tasks/presentation/providers/task_list_provider.dart
autonomous: true
requirements: [QUICK-04]

must_haves:
  truths:
    - "Navigating to Today view shows tasks due today"
    - "Navigating to Upcoming view shows tasks with future due dates"
    - "Other section views (Inbox, Someday, Waiting For) continue working unchanged"
  artifacts:
    - path: "lib/core/database/daos/task_dao.dart"
      provides: "watchTodayTasks and watchUpcomingTasks DAO methods"
      contains: "watchTodayTasks"
    - path: "lib/features/tasks/data/task_repository.dart"
      provides: "watchTodayTasks and watchUpcomingTasks repository methods"
      contains: "watchTodayTasks"
    - path: "lib/features/tasks/presentation/providers/task_list_provider.dart"
      provides: "Section-aware routing for today/upcoming in taskList provider"
      contains: "today"
  key_links:
    - from: "lib/features/tasks/presentation/providers/task_list_provider.dart"
      to: "lib/features/tasks/data/task_repository.dart"
      via: "taskList provider routes 'today' and 'upcoming' sections to dedicated repo methods"
      pattern: "watchTodayTasks|watchUpcomingTasks"
    - from: "lib/features/tasks/data/task_repository.dart"
      to: "lib/core/database/daos/task_dao.dart"
      via: "repository delegates to DAO date-based queries"
      pattern: "watchTodayTasks|watchUpcomingTasks"
---

<objective>
Fix Today and Upcoming views showing empty task lists by adding date-based query methods.

Purpose: The TaskListPage passes section names ('today', 'upcoming') to watchAllTasks which filters by task status — but no tasks ever have status='today' or status='upcoming'. These views need date-based filtering (due date), not status-based filtering.

Output: Working Today (due today) and Upcoming (future due dates) views showing correct tasks.
</objective>

<execution_context>
@/home/cam/.config/oc/get-shit-done/workflows/execute-plan.md
@/home/cam/.config/oc/get-shit-done/templates/summary.md
</execution_context>

<context>
@.planning/PROJECT.md
@.planning/STATE.md
@lib/core/database/daos/task_dao.dart
@lib/features/tasks/data/task_repository.dart
@lib/features/tasks/presentation/providers/task_list_provider.dart
@lib/features/tasks/presentation/pages/task_list_page.dart
</context>

<tasks>

<task type="auto">
  <name>Task 1: Add date-based DAO query methods for Today and Upcoming</name>
  <files>lib/core/database/daos/task_dao.dart</files>
  <action>
Add two new methods to TaskDao:

1. `watchTodayTasks()` — Returns tasks where:
   - `isDeleted = false`, `isCompleted = false`
   - `dueDate` is today (>= start of today AND < start of tomorrow)
   - NOT deferred (deferDate is null OR deferDate <= now)
   - Ordered by `eisenhowerQuadrant ASC, sortOrder ASC`
   - Uses left outer join on subtasks for subtask counts (same pattern as watchAllTasks)

2. `watchUpcomingTasks()` — Returns tasks where:
   - `isDeleted = false`, `isCompleted = false`
   - `dueDate` is NOT null AND `dueDate > end of today` (future due dates only — excludes today's tasks)
   - NOT deferred (deferDate is null OR deferDate <= now)
   - Ordered by `dueDate ASC, eisenhowerQuadrant ASC` (soonest first)
   - Uses left outer join on subtasks for subtask counts (same pattern as watchAllTasks)

For date boundary calculation:
```dart
final now = DateTime.now();
final startOfToday = DateTime(now.year, now.month, now.day);
final startOfTomorrow = startOfToday.add(const Duration(days: 1));
```

Use the existing `_mapRowsToTaskWithSubtaskCounts` helper for row mapping (same as watchNextActionTasks, watchTasksByContext).
  </action>
  <verify>Run `dart analyze lib/core/database/daos/task_dao.dart` — no errors.</verify>
  <done>TaskDao has watchTodayTasks() and watchUpcomingTasks() methods that filter by due date ranges.</done>
</task>

<task type="auto">
  <name>Task 2: Wire repository and provider to route today/upcoming to date-based queries</name>
  <files>
    lib/features/tasks/data/task_repository.dart
    lib/features/tasks/presentation/providers/task_list_provider.dart
  </files>
  <action>
**In task_repository.dart:**

Add two new methods that delegate to the DAO:

```dart
/// Watches tasks due today.
Stream<List<TaskModel>> watchTodayTasks() {
  return _taskDao.watchTodayTasks().map(
    (rows) => rows.map(_toModel).toList(),
  );
}

/// Watches tasks with future due dates (upcoming).
Stream<List<TaskModel>> watchUpcomingTasks() {
  return _taskDao.watchUpcomingTasks().map(
    (rows) => rows.map(_toModel).toList(),
  );
}
```

**In task_list_provider.dart:**

Modify the `taskList` provider to route 'today' and 'upcoming' sections to the dedicated repository methods instead of passing them as status filters to `watchTasks(section:)`.

Change the provider body from:
```dart
final repo = ref.watch(taskRepositoryProvider);
return repo.watchTasks(section: section);
```

To:
```dart
final repo = ref.watch(taskRepositoryProvider);
switch (section) {
  case 'today':
    return repo.watchTodayTasks();
  case 'upcoming':
    return repo.watchUpcomingTasks();
  default:
    return repo.watchTasks(section: section);
}
```

This preserves all existing status-based section filtering (inbox, next_action, someday, waiting_for) while routing the two date-based views to their dedicated queries.

After modifying, run `dart run build_runner build --delete-conflicting-outputs` to regenerate the .g.dart files if needed (though the provider signature hasn't changed, so codegen shouldn't need re-running — but verify).
  </action>
  <verify>
Run `dart analyze lib/features/tasks/data/task_repository.dart lib/features/tasks/presentation/providers/task_list_provider.dart` — no errors.
Run the app (`flutter run -d linux`) and verify:
- Navigate to Today — shows tasks with today's due date (or empty state if none due today)
- Navigate to Upcoming — shows tasks with future due dates
- Navigate to Inbox — still shows inbox tasks correctly
  </verify>
  <done>Today view shows tasks due today, Upcoming view shows tasks with future due dates, all other section views unchanged.</done>
</task>

</tasks>

<verification>
1. `dart analyze lib/core/database/daos/task_dao.dart lib/features/tasks/data/task_repository.dart lib/features/tasks/presentation/providers/task_list_provider.dart` passes with no errors
2. Today view shows tasks due today (verified by creating a task with today's due date)
3. Upcoming view shows tasks with future due dates (verified by creating a task with tomorrow's due date)
4. Inbox/Someday/Waiting For views still work correctly (no regression)
</verification>

<success_criteria>
- Today view displays tasks where dueDate matches today's date
- Upcoming view displays tasks where dueDate is in the future
- Both views show empty state when no tasks match, not erroneously always empty
- Existing status-based section views (inbox, someday, waiting_for) are unaffected
</success_criteria>

<output>
After completion, create `.planning/quick/4-fix-scheduled-tasks-view-showing-empty-l/4-SUMMARY.md`
</output>
