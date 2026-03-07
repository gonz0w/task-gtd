---
phase: quick-fix-01
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - lib/core/theme/app_theme.dart
  - lib/core/theme/colors.dart
  - lib/features/tasks/presentation/widgets/task_detail_panel.dart
  - lib/features/tasks/presentation/widgets/inline_add_task.dart
  - lib/features/shell/presentation/widgets/sidebar.dart
  - lib/features/shell/presentation/widgets/sidebar_item.dart
  - lib/features/shell/presentation/pages/shell_page.dart
  - lib/features/tasks/presentation/pages/task_list_page.dart
  - lib/core/database/daos/task_dao.dart
  - lib/features/tasks/data/task_repository.dart
  - lib/features/tasks/presentation/providers/task_list_provider.dart
autonomous: true
requirements: []

must_haves:
  truths:
    - "Dropdown menus are readable in dark mode (light text on dark background)"
    - "InlineAddTask text field accepts backspace without deleting the selected task"
    - "InlineAddTask has elegant, modern styling without old-school border"
    - "Sidebar Inbox count shows only inbox tasks, not all active tasks"
    - "Sidebar counts for all folders accurately reflect their actual task counts"
  artifacts:
    - path: "lib/core/theme/app_theme.dart"
      provides: "Dark theme dropdown/popupmenu theming"
      contains: "dropdownMenuTheme"
    - path: "lib/features/tasks/presentation/widgets/inline_add_task.dart"
      provides: "Elegant input with dark-mode-aware colors, no KeyboardListener"
    - path: "lib/core/database/daos/task_dao.dart"
      provides: "watchInboxCount method counting only status=inbox tasks"
      contains: "watchInboxCount"
  key_links:
    - from: "lib/features/shell/presentation/pages/shell_page.dart"
      to: "lib/features/tasks/presentation/providers/task_list_provider.dart"
      via: "inboxCountProvider"
      pattern: "inboxCountProvider"
    - from: "lib/features/tasks/presentation/widgets/task_detail_panel.dart"
      to: "lib/core/theme/app_theme.dart"
      via: "Theme.of(context) for dropdown colors"
      pattern: "theme\\.textTheme"
---

<objective>
Fix four UI bugs: dark mode dropdown readability, input field backspace interception, input field old-school styling, and sidebar count inaccuracy.

Purpose: Fix user-reported visual and functional bugs to make the app usable in dark mode and display accurate data.
Output: All four bugs resolved — dropdowns readable, backspace works, input elegant, counts accurate.
</objective>

<execution_context>
@/home/cam/.config/oc/get-shit-done/workflows/execute-plan.md
@/home/cam/.config/oc/get-shit-done/templates/summary.md
</execution_context>

<context>
@lib/core/theme/app_theme.dart
@lib/core/theme/colors.dart
@lib/features/tasks/presentation/widgets/task_detail_panel.dart
@lib/features/tasks/presentation/widgets/inline_add_task.dart
@lib/features/shell/presentation/pages/shell_page.dart
@lib/features/shell/presentation/widgets/sidebar.dart
@lib/features/shell/presentation/widgets/sidebar_item.dart
@lib/features/tasks/presentation/pages/task_list_page.dart
@lib/core/database/daos/task_dao.dart
@lib/features/tasks/data/task_repository.dart
@lib/features/tasks/presentation/providers/task_list_provider.dart
</context>

<tasks>

<task type="auto">
  <name>Task 1: Fix dark mode dropdown/popup readability and add theme-aware dropdown styling</name>
  <files>
    lib/core/theme/app_theme.dart
    lib/features/tasks/presentation/widgets/task_detail_panel.dart
    lib/features/shell/presentation/widgets/sidebar.dart
    lib/features/shell/presentation/widgets/sidebar_item.dart
    lib/features/tasks/presentation/pages/task_list_page.dart
  </files>
  <action>
**Root cause:** Dropdowns and many widgets hardcode `AppColors.textPrimary` (dark text for light mode) instead of using theme-aware colors. In dark mode, dark text on dark backgrounds is unreadable.

**A) Add DropdownMenu and PopupMenu theme to dark theme in `app_theme.dart`:**
In the `dark` getter's `base.copyWith(...)`, add:
```dart
dropdownMenuTheme: DropdownMenuThemeData(
  textStyle: TextStyle(color: AppColors.darkTextPrimary),
  menuStyle: MenuStyle(
    backgroundColor: WidgetStatePropertyAll(AppColors.darkSurface),
  ),
),
popupMenuTheme: PopupMenuThemeData(
  color: AppColors.darkSurface,
  textStyle: TextStyle(color: AppColors.darkTextPrimary),
),
```

**B) Fix `_EisenhowerField` in `task_detail_panel.dart` (~line 518):**
Change the hardcoded style on the DropdownButton from:
```dart
style: theme.textTheme.bodyMedium?.copyWith(
  color: AppColors.textPrimary,
),
```
to use theme-aware color:
```dart
style: theme.textTheme.bodyMedium,
```
(The theme already sets the correct text color for both light and dark modes via the textTheme overrides in app_theme.dart.)

**C) Fix sidebar hardcoded light-mode colors:**
In `sidebar.dart`:
- Line 100: Change `color: AppColors.sidebarBackground` to `color: AppColors.sidebarBg(context)` so the sidebar uses the dark variant in dark mode.
- In `_ContextsSubgroup` (line 369 and 377): Change `AppColors.textHint` to use `Theme.of(context).hintColor` or check `AppColors.isDark(context)` and use `AppColors.darkTextHint`.
- In `_AreaGroupWidget` (lines 764, 770): Same fix — use theme-aware hint colors.
- In `_CollapseToggle` (line 849): Change `AppColors.textSecondary` to theme-aware.
- In `_AddProjectHint`: Change `AppColors.textHint` usages to theme-aware.

In `sidebar_item.dart`:
- Line 71: Change `AppColors.sidebarSelected` to `AppColors.sidebarSel(context)` so selected background works in dark mode.
- Line 82: Change `AppColors.textSecondary` to use `AppColors.isDark(context) ? AppColors.darkTextSecondary : AppColors.textSecondary`.
- Line 96: Change `AppColors.textPrimary` to be theme-aware using `AppColors.isDark(context)`.
- Line 111: Change `AppColors.textSecondary` in count badge to theme-aware.

In `task_list_page.dart`:
- Line 55: Change `color: AppColors.textPrimary` to use theme-aware color (section header).
- Line 112: Change `color: AppColors.surface` in proxy decorator to theme-aware.
- Line 154: Change `color: AppColors.divider` on Divider to be theme-aware.

For all sidebar/sidebar_item hardcoded color references, use `AppColors.isDark(context)` ternary pattern:
```dart
color: AppColors.isDark(context) ? AppColors.darkTextPrimary : AppColors.textPrimary,
```
  </action>
  <verify>
Run `flutter analyze` — no errors. Launch app in dark mode, open Eisenhower dropdown in task detail panel — text should be readable (light text on dark background). Sidebar should use dark background colors. Settings page dropdown should be readable. Section headers should be light text in dark mode.
  </verify>
  <done>All dropdowns, popups, sidebar, and text elements display correct contrast text in both light and dark mode — no unreadable dark-on-dark text.</done>
</task>

<task type="auto">
  <name>Task 2: Fix InlineAddTask backspace issue and restyle with elegant modern input</name>
  <files>
    lib/features/tasks/presentation/widgets/inline_add_task.dart
    lib/features/shell/presentation/pages/shell_page.dart
  </files>
  <action>
**Root cause of backspace not working:** TWO problems conspire to break backspace.

**Problem 1:** The `KeyboardListener` wrapper in `inline_add_task.dart` (line 55) wraps the TextField with a SEPARATE FocusNode. This creates a competing focus node that can interfere with normal text editing. The KeyboardListener is unnecessary because the TextField already has `onSubmitted` which handles Enter.

**Problem 2:** In `shell_page.dart` (line 558), there's a global `CallbackShortcuts` binding for `LogicalKeyboardKey.backspace` that calls `_deleteSelectedTask()`. This captures backspace keystrokes EVEN when a TextField has focus, preventing text editing. The same issue likely affects the `LogicalKeyboardKey.keyM` binding (line 566) — typing 'm' in any text field would trigger the move picker.

**Fix A — `inline_add_task.dart`:**
1. Remove the `KeyboardListener` wrapper entirely (lines 55-61 and closing bracket). The `onSubmitted` callback on the TextField (line 80) already handles Enter.
2. Make the text style theme-aware: change `color: AppColors.textPrimary` (line 78) to:
   ```dart
   color: AppColors.isDark(context) ? AppColors.darkTextPrimary : AppColors.textPrimary,
   ```
3. Make the hint style theme-aware: change `color: AppColors.textHint` (line 69) to:
   ```dart
   color: AppColors.isDark(context) ? AppColors.darkTextHint : AppColors.textHint,
   ```
4. Restyle for elegant modern look — replace the plain Padding+Row with a subtle, modern input appearance:
   - Add a subtle hover/focus background effect using a Container with rounded corners and a very light fill (e.g., `AppColors.surface` with low opacity, or `surfaceVariant` from theme)
   - Remove the `+` icon and use a clean hint text like "Enter a new task..." with a slightly larger, more breathable padding
   - OR keep the `+` icon but give the whole row a rounded container with `border: InputBorder.none`, padding of 12h/10v, and a background fill of `theme.colorScheme.surfaceContainerLow` (Material 3 surface variant)
   - The goal: looks like a modern, subtle input row — not a raw TextField with a plus icon. Use rounded corners (borderRadius: 12), light background fill, no border stroke. Example styling:
   ```dart
   Container(
     margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
     decoration: BoxDecoration(
       color: Theme.of(context).colorScheme.surfaceContainerLow,
       borderRadius: BorderRadius.circular(12),
     ),
     child: Row(
       children: [
         Icon(Icons.add_rounded, size: 20, color: hintColor),
         const SizedBox(width: 8),
         Expanded(
           child: TextField(
             // ... with border: InputBorder.none, no extra decoration
           ),
         ),
       ],
     ),
   )
   ```

**Fix B — `shell_page.dart`:**
Guard the destructive keyboard shortcuts (backspace, delete, 'm') so they only fire when NO text field has focus. Wrap the conditions to check `FocusManager.instance.primaryFocus` is not inside a text editing widget:

Add a helper method to `_ShellPageState`:
```dart
/// Returns true if primary focus is on an editable text field.
bool _isEditingText() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null) return false;
  // Check if the focus is on an EditableText (TextField internals)
  return focus.context?.widget is EditableText ||
      focus.context?.findAncestorWidgetOfExactType<EditableText>() != null;
}
```

Then update these bindings:
- Line 553 (delete key): Add `if (!_isEditingText() && selectedTaskId != null)`
- Line 558 (backspace key): Add `if (!_isEditingText() && selectedTaskId != null)`
- Line 566 (keyM): Add `if (!_isEditingText() && selectedTaskId != null)`

This ensures keyboard shortcuts don't hijack typing in text fields.
  </action>
  <verify>
Run `flutter analyze` — no errors. Launch app, click the inline add task input:
1. Type text — it appears normally
2. Press backspace — it deletes characters (does NOT delete the selected task)
3. Type 'm' — it types the letter 'm' (does NOT open move picker)
4. Press Enter — task is created
5. In dark mode — text is readable (light text on dark input)
6. Input row has rounded, modern appearance without old-school border
  </verify>
  <done>InlineAddTask accepts backspace/delete/m keys normally during text editing, displays elegantly with modern styling, and is readable in dark mode.</done>
</task>

<task type="auto">
  <name>Task 3: Fix sidebar count accuracy — Inbox shows only inbox tasks, all counts correct</name>
  <files>
    lib/core/database/daos/task_dao.dart
    lib/features/tasks/data/task_repository.dart
    lib/features/tasks/presentation/providers/task_list_provider.dart
    lib/features/shell/presentation/pages/shell_page.dart
  </files>
  <action>
**Root cause:** `watchTaskCount()` in the DAO counts ALL non-deleted, non-completed, non-deferred tasks regardless of status. But it's used as `inboxCount` in the sidebar. If a user has 1 inbox task but 2 other tasks (next_action, someday, etc.), the badge shows 3.

**Fix A — Add `watchInboxCount()` to `task_dao.dart`:**
Add a new method that only counts tasks with status='inbox':
```dart
/// Watches the count of inbox tasks only — used for Inbox sidebar badge.
Stream<int> watchInboxCount() {
  final countExpr = tasks.id.count();

  final query = selectOnly(tasks)
    ..addColumns([countExpr])
    ..where(tasks.isDeleted.equals(false))
    ..where(tasks.isCompleted.equals(false))
    ..where(tasks.status.equals('inbox'));

  return query.watchSingle().map((row) => row.read(countExpr) ?? 0);
}
```

**Fix B — Expose `watchInboxCount()` in `task_repository.dart`:**
Add:
```dart
/// Watches the count of inbox-only tasks (for sidebar Inbox badge).
Stream<int> watchInboxCount() => _taskDao.watchInboxCount();
```

**Fix C — Add `inboxCountProvider` in `task_list_provider.dart`:**
Add a new provider:
```dart
/// Watches the count of inbox tasks only — for sidebar Inbox badge.
@riverpod
Stream<int> inboxCount(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchInboxCount();
}
```

**Fix D — Update `shell_page.dart` to use `inboxCountProvider`:**
Change the inbox count watcher (line 455) from:
```dart
final inboxCount = ref.watch(taskCountProvider).when(
```
to:
```dart
final inboxCount = ref.watch(inboxCountProvider).when(
```
The `taskCountProvider` can remain for other uses but the sidebar Inbox badge must use the inbox-specific count.

After running codegen (`dart run build_runner build`), the `.g.dart` file for `task_list_provider` will be regenerated to include `inboxCountProvider`.

**Note:** The `somedayCount` and `waitingForCount` providers in `section_providers.dart` are already correct — they filter by status via `watchSomedayTasks()` and `watchWaitingForTasks()` and count the returned list. No changes needed for those.
  </action>
  <verify>
Run `dart run build_runner build --delete-conflicting-outputs` to regenerate providers. Run `flutter analyze` — no errors. Launch app, create 1 inbox task — sidebar Inbox badge shows "1". Route a task to Next Action — Inbox count decreases. Route a task to Someday — Someday count increases by 1, Inbox decreases by 1. All sidebar counts match actual task counts in each section.
  </verify>
  <done>Sidebar Inbox badge accurately counts only inbox tasks. Someday and Waiting For counts remain accurate. Adding/removing/routing tasks updates all badges correctly in real-time.</done>
</task>

</tasks>

<verification>
1. `flutter analyze` passes with no errors
2. Dark mode: All dropdowns (Eisenhower, settings) show light text on dark backgrounds
3. Dark mode: Sidebar uses dark background, text is readable
4. InlineAddTask: Backspace deletes text characters, does not trigger task deletion
5. InlineAddTask: Typing 'm' enters the letter, does not open move picker
6. InlineAddTask: Enter creates task, field clears, focus returns for rapid entry
7. InlineAddTask: Modern rounded styling, no old-school border
8. Sidebar counts: Inbox shows only inbox tasks, not all active tasks
9. All sidebar section counts update correctly when tasks are routed between sections
</verification>

<success_criteria>
- All four user-reported bugs resolved
- No regressions in light mode
- Dark mode fully usable with readable text everywhere
- Build succeeds, analyzer passes
</success_criteria>

<output>
After completion, create `.planning/quick/1-fix-dark-mode-dropdown-readability-input/1-SUMMARY.md`
</output>
