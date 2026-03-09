# Phase 15: UX Polish - Research

**Researched:** 2026-03-08
**Domain:** Flutter desktop inline editing, context menus, multi-select, batch operations, keyboard shortcut discovery
**Confidence:** HIGH

## Summary

Phase 15 adds four UX polish features to the existing feature-complete TaskGTD app: inline task editing (double-click/F2 to edit title in-place), expanded right-click context menus with cascading submenus, multi-select with batch operations (Ctrl/Cmd+click, Shift+click), and a keyboard shortcuts reference panel ("?" key).

The codebase already has strong foundations for all four features. The main `TaskRow` widget (`lib/features/tasks/presentation/widgets/task_row.dart`) already handles `onSecondaryTapDown` with `showMenu`, providing a right-click context menu with Edit, Move To, Focus, and Delete actions. The undo system (`lib/core/undo/`) has a clean `UndoAction` abstract class with `UndoService` managing a `Queue<UndoAction>` with `maxDepth: 30`. A keyboard shortcuts cheat sheet already exists as a dialog (`ShortcutCheatSheet`). The `CallbackShortcuts` widget in `ShellPage` handles all current keyboard shortcuts. NLP token parsing (energy, time, tags, contexts) is available via `InlineTokenDetector`.

The primary risks are: (1) batch operations creating 15+ individual undo entries instead of one (the `BatchUndoAction` pattern must be implemented), (2) Flutter's `showMenu` vs `MenuAnchor` API decision for cascading submenus, and (3) managing selection state across all views that display `TaskRow`.

**Primary recommendation:** Keep `showMenu` for context menus (already working, proven in codebase), add cascading submenus via post-frame callbacks (existing pattern in Move To). Implement `BatchUndoAction` as an `UndoAction` subclass wrapping `List<UndoAction>`. Build inline editing as an internal state mode within `TaskRow` itself. Add multi-select state as a new `SelectedTaskIds` Riverpod provider in `ShellPage`.

<user_constraints>

## User Constraints

These decisions from CONTEXT.md are **locked** — the planner MUST follow them exactly.

### Inline Editing
- **Gesture:** Double-click or F2 enters edit mode on any task row, in any view
- **Edit fields:** Title text field (with NLP token parsing) + Eisenhower priority tap-to-cycle only — no other inline fields
- **NLP tokens:** Same parsing as quick capture (`!high`, `~30m`, date phrases). Tokens stripped from title and applied to fields on save. Live feedback: recognized tokens highlight in a different color
- **Save behavior:** Field-by-field auto-save (spreadsheet-like). No explicit save step
- **Cancel behavior:** Escape discards ALL changes from the entire edit session — batch undo of auto-saved fields
- **Row appearance:** Expanded slightly with elevated card feel (stronger shadow + warm glow)
- **Tab navigation:** Tab cycles title → priority, Shift+Tab goes back, Enter exits edit mode
- **Clicking another task:** Saves current edit, opens clicked task in detail panel
- **Discoverability:** Subtle pencil icon on hover
- **Inline new task:** "Add task" row at bottom of task lists (already exists as `InlineAddTask`)

### Context Menu
- **Style:** Warm themed: rounded corners, warm shadows, warm hover highlight
- **Structure:** Grouped with dividers, current values shown with checkmarks in submenus
- **Submenus:** Cascading flyout pattern (hover to expand)
- **Full menu (10 actions, 4 groups):**
  1. Complete | --- | 2. Set Priority ▶ | 3. Set Energy ▶ | 4. Set Due Date ▶ | 5. Set Time Estimate ▶ | 6. Set Context ▶ | 7. Set Tags ▶ | --- | 8. Move To ▶ | 9. Duplicate | --- | 10. Delete
- **Delete:** Execute immediately + undo toast (no confirmation dialog)
- **No keyboard shortcuts in context menu items** — shortcuts are in '?' reference only
- **Other entity menus:** Projects (Rename, Archive, Delete), Habits (Edit, Pause, Delete), Areas (Rename, Delete), Contexts (Rename, Delete)
- **Batch-aware:** When multiple tasks selected, shows "Complete 5 tasks", "Delete 5 tasks"
- **Right-clicking unselected task:** Replaces current selection with just that task

### Multi-Select & Batch
- **Selection:** Ctrl/Cmd+click (individual), Shift+click (range), Ctrl+A (all visible)
- **Appearance:** Warm highlight background on selected rows — no selection checkboxes
- **Batch bar:** Floating at bottom of content area. Shows task count, Complete, Delete, Move To, Set Priority buttons, X to deselect all
- **Escape** clears selection
- **Batch delete:** Delete + undo toast (no confirmation dialog regardless of count)
- **Single undo entry:** `BatchUndoAction` wrapping all individual actions
- **Selection clears on view navigation**

### Keyboard Shortcuts Reference
- **Trigger:** Press '?' — opens sidebar panel replacing the detail panel
- **Not searchable** — grouped list is sufficient
- **Four categories:** Navigation, Task Actions, View Switching, Focus Mode
- **Close:** Escape or '?' again to close and return to detail panel

### Agent's Discretion
- Exact keyboard shortcut assignments for new actions
- Batch bar animation style
- How "Pick Date…" in context menu opens the calendar
- Custom time estimate input in context menu
- Detail panel behavior when inline editing the same task

</user_constraints>

<phase_requirements>

## Phase Requirements

| ID | Requirement | Success Criteria |
|---|---|---|
| UXP-01 | Inline task title editing via double-click or Enter/F2 | Edit without opening detail panel; save on blur/Enter; cancel on Escape |
| UXP-02 | Right-click context menu with Complete, Set Priority, Set Energy, Set Due Date, Duplicate, Move To, Delete | All common task mutations accessible via right-click |
| UXP-03 | Multi-select (Ctrl/Cmd+click, Shift+click) with batch actions (complete, delete, move, set priority/energy) | Single undo entry per batch operation |
| UXP-04 | Keyboard shortcuts reference via "?" key | Grouped by category: navigation, tasks, views, focus mode |

</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| flutter | Current | UI framework | Already in project |
| flutter_riverpod | ^3.2.1 | State management | Already in project, used for all providers |
| riverpod_annotation | Current | Codegen for providers | Already in project |
| drift | Current | Database/transactions | Already in project, needed for batch DB operations |
| freezed_annotation | Current | Immutable models | Already in project (TaskModel) |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| uuid | Current | UUIDv7 for duplicated tasks | Already in project |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `showMenu` for context menus | `MenuAnchor` + `SubmenuButton` | MenuAnchor is newer/recommended by Flutter team for cascading menus, but has documented issues: #135327 (click passthrough on close), #139555 (right-click doesn't close). `showMenu` is already working in the codebase with a post-frame callback pattern for submenus. Stick with `showMenu` for consistency and proven behavior |
| Custom selection state | flutter_multi_select or similar | No package needed — simple `Set<String>` in a Riverpod provider with Ctrl/Shift click handling |

## Architecture Patterns

### Recommended Project Structure

No new directories needed. All changes extend existing files and patterns:

```
lib/core/undo/
  undo_action.dart          # Add BatchUndoAction class
  undo_service.dart         # No changes needed

lib/features/tasks/presentation/
  widgets/
    task_row.dart            # Add inline edit mode, expanded context menu
    task_row_inline_edit.dart # NEW: Extracted inline edit widget (if task_row gets too large)
    batch_action_bar.dart    # NEW: Floating batch action bar widget
  providers/
    task_list_provider.dart  # Add batch mutation methods
    selection_provider.dart  # NEW: Multi-select state management

lib/features/shell/presentation/
  pages/shell_page.dart      # Add '?' shortcut, selection state wiring, batch bar
  widgets/
    shortcut_cheat_sheet.dart # Convert from dialog to sidebar panel, add new shortcut categories
    keyboard_shortcuts_panel.dart # NEW: Panel version (replaces detail panel)
```

### Pattern 1: Inline Edit Mode in TaskRow

The `TaskRow` widget already manages internal state (`_isExpanded`, `_isHovered`, `_isAnimatingCompletion`). Add `_isEditing` as another internal mode. When `_isEditing` is true, the title `Text` widget is replaced with a `TextField` + `TextEditingController`.

```dart
// Conceptual pattern for inline editing in TaskRow
class _TaskRowState extends ConsumerState<TaskRow> {
  bool _isEditing = false;
  final _editController = TextEditingController();
  final _editFocusNode = FocusNode();
  String? _originalTitle; // For escape-to-cancel

  void _enterEditMode() {
    setState(() {
      _isEditing = true;
      _originalTitle = widget.task.title;
      _editController.text = widget.task.title;
    });
    // Request focus after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _editFocusNode.requestFocus();
      _editController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _editController.text.length,
      );
    });
  }

  void _saveEdit() {
    final newTitle = _editController.text.trim();
    if (newTitle.isNotEmpty && newTitle != _originalTitle) {
      // Parse NLP tokens, strip them, apply to fields
      ref.read(taskDetailMutationsProvider(widget.task.id).notifier)
          .updateTitle(strippedTitle);
    }
    setState(() => _isEditing = false);
  }

  void _cancelEdit() {
    // Revert any auto-saved field changes (batch undo)
    setState(() => _isEditing = false);
  }
}
```

**Key gestures:**
- `GestureDetector.onDoubleTap` → `_enterEditMode()`
- `Focus.onKeyEvent` for F2 → `_enterEditMode()` (when row is focused/selected)
- TextField `onSubmitted` → `_saveEdit()`
- TextField `focusNode.addListener` → save on blur (focus lost)
- `Focus.onKeyEvent` for Escape → `_cancelEdit()`

### Pattern 2: Multi-Select State via Riverpod

```dart
@riverpod
class SelectedTaskIds extends _$SelectedTaskIds {
  @override
  Set<String> build() => {};

  void toggle(String taskId) {
    state = state.contains(taskId)
        ? {...state}..remove(taskId)
        : {...state, taskId};
  }

  void addRange(List<String> taskIds) {
    state = {...state, ...taskIds};
  }

  void selectAll(List<String> taskIds) {
    state = taskIds.toSet();
  }

  void clear() => state = {};

  bool get hasSelection => state.isNotEmpty;
  int get count => state.length;
}
```

The `TaskRow.onTap` callback changes behavior based on modifier keys:
- Plain click: `selectedTaskId.select(taskId)` (existing single-select, opens detail panel)
- Ctrl/Cmd+click: `selectedTaskIds.toggle(taskId)` (multi-select)
- Shift+click: `selectedTaskIds.addRange(visibleTasksBetween)` (range select)

### Pattern 3: BatchUndoAction

```dart
class BatchUndoAction extends UndoAction {
  BatchUndoAction({
    required this.actions,
    required this.batchDescription,
  });

  final List<UndoAction> actions;
  final String batchDescription;

  @override
  String get description => batchDescription;

  @override
  Future<void> undo() async {
    // Undo in reverse order
    for (final action in actions.reversed) {
      await action.undo();
    }
  }
}
```

This wraps N individual `UndoAction`s into one stack entry. When undone, all actions reverse atomically. The batch bar calls repository methods within a DB transaction, creates individual undo actions, wraps them in `BatchUndoAction`, and records once on the undo stack.

### Pattern 4: Context Menu with Cascading Submenus

The existing `_showContextMenu` in `TaskRow` uses `showMenu` with a post-frame callback for the Move To submenu. Extend this pattern for all new submenus (Priority, Energy, Due Date, etc.).

```dart
// Existing pattern (already proven in codebase):
PopupMenuItem<String>(
  value: 'priority',
  child: Row(children: [Icon(...), Text('Set Priority'), Icon(Icons.chevron_right)]),
  onTap: () {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showPrioritySubmenu(position);
    });
  },
),
```

Each submenu shows current value with a checkmark icon.

### Anti-Patterns to Avoid

1. **DON'T create separate undo entries for each task in a batch** — always wrap in `BatchUndoAction`
2. **DON'T use `MenuAnchor` for context menus** — it has documented desktop issues and the project already uses `showMenu` successfully
3. **DON'T add selection checkboxes** — CONTEXT.md specifies warm highlight only, clean look
4. **DON'T put keyboard shortcuts in context menu items** — CONTEXT.md explicitly says shortcuts are in '?' reference only
5. **DON'T use a confirmation dialog for batch delete** — immediate delete + undo toast, regardless of count
6. **DON'T modify existing single-click behavior** — plain click still opens detail panel (single-select)

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| UUID generation | Custom ID generation | `uuid.v7()` | Already in project, CRDT-compatible |
| DB transactions | Manual rollback logic | Drift's `transaction()` | Already used in TaskDao for reorder/move operations |
| NLP token parsing | New parser for inline edit | Existing `InlineTokenDetector` / `TokenParseResult` | Same parsing as quick capture (energy: `!high`, time: `~30m`, etc.) |
| Undo infrastructure | New undo system | Existing `UndoService` + `UndoAction` subclasses | Just add `BatchUndoAction` subclass |
| Keyboard shortcut display | Custom shortcut rendering | Existing `_KeyBadge` widget from `shortcut_cheat_sheet.dart` | Platform-aware mod key display already built |
| Theme tokens | New colors/shadows | `WarmthTheme` extension (`cardShadow`, `cardRadius`, etc.) | Warm theme consistency per CONTEXT.md |

## Common Pitfalls

### Pitfall 1: Batch Operations Overflow Undo Stack
**What goes wrong:** 15-task batch delete creates 15 individual undo entries, consuming half the `maxDepth: 30` stack. If user does two batch operations, earlier undo history is lost permanently (tasks can't be recovered).
**Why it happens:** Calling `deleteTask()` in a loop records one undo per call.
**How to avoid:** Create batch-specific methods (`batchDeleteTasks`, `batchCompleteTasks`) that collect `UndoAction` instances in a list, wrap them in `BatchUndoAction`, and record once on the stack. Run the actual DB mutations inside a Drift `transaction()` for atomicity.
**Warning signs:** Multiple snackbars appearing rapidly during batch operations; undo stack growing by N per batch.

### Pitfall 2: Inline Edit Focus Conflicts
**What goes wrong:** When inline editing starts, the global `CallbackShortcuts` in `ShellPage` intercepts keyboard events (Delete, Backspace, M, Escape) intended for the text field.
**Why it happens:** `ShellPage` already has a `_isEditingText()` guard that checks `FocusManager.instance.primaryFocus` for `EditableText`. This should naturally protect inline edit TextFields too.
**How to avoid:** Verify that the inline edit `TextField` causes `_isEditingText()` to return `true`, preventing global shortcut interception. The existing guard at `shell_page.dart:228-236` should work without changes.
**Warning signs:** Pressing Delete/Backspace during inline edit deletes the task instead of deleting text characters.

### Pitfall 3: Selection State Desync Across Views
**What goes wrong:** User selects 3 tasks, navigates to a different view, and the batch action bar still shows "3 selected" for tasks that aren't visible.
**Why it happens:** Selection state persists across view navigation.
**How to avoid:** Clear selection on view navigation. Add a `ref.listen` on the router location or navigation index in `ShellPage` that calls `selectedTaskIds.clear()`. CONTEXT.md: "Selection clears on view navigation."
**Warning signs:** Batch bar visible in views that don't contain the selected tasks.

### Pitfall 4: Context Menu showMenu Desktop Positioning
**What goes wrong:** On Linux/macOS, `showMenu` can position the menu partially off-screen when right-clicking near window edges.
**Why it happens:** `RelativeRect.fromLTRB` uses raw global position without screen bounds checking.
**How to avoid:** The existing context menu code at `task_row.dart:537-544` already handles positioning. For the expanded menu (10 items), verify the menu fits. Flutter's `showMenu` automatically adjusts position to stay on screen, so this should self-correct.
**Warning signs:** Menu items clipped or invisible when right-clicking near bottom/right edges.

### Pitfall 5: Inline Edit + Detail Panel Race Condition
**What goes wrong:** User is inline-editing a task title, and the detail panel shows the same task. Both update the title, causing conflicting writes.
**Why it happens:** Both the inline edit `TextField` and the detail panel `TextField` use `taskDetailMutationsProvider(taskId)` to update the title.
**How to avoid:** CONTEXT.md gives agent discretion here. Recommended: When inline editing starts on a task that's shown in the detail panel, either (a) close the detail panel or (b) disable the title field in the detail panel and show a "editing inline" indicator. Option (a) is simpler and avoids all conflicts.
**Warning signs:** Title field in detail panel reverting to old text while inline edit has new text.

### Pitfall 6: Shift+Click Range Selection Requires Ordered Task List
**What goes wrong:** Shift+click range select doesn't know which tasks are "between" the last click and current click.
**Why it happens:** The multi-select provider only tracks IDs, not positions in the visible list.
**How to avoid:** The `Shift+click` handler needs access to the current visible task list (ordered) to compute the range. Pass the visible task list from the page widget to the `TaskRow` (or use a provider). Track `lastClickedIndex` alongside `selectedTaskIds`.
**Warning signs:** Shift+click selecting wrong tasks or nothing.

## Code Examples

### Existing Codebase Patterns (Verified)

**Right-click handler (task_row.dart:316-318):**
```dart
GestureDetector(
  onSecondaryTapDown: (details) {
    _showContextMenu(details.globalPosition);
  },
  child: InkWell(onTap: widget.onTap, child: ...),
)
```

**Context menu with post-frame submenu (task_row.dart:566-573):**
```dart
PopupMenuItem<String>(
  value: 'move',
  child: Row(children: [Icon(...), Text('Move to'), Icon(Icons.chevron_right)]),
  onTap: () {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showMoveToSubmenu(position);
    });
  },
),
```

**Undo pattern (task_list_provider.dart:114-140):**
```dart
Future<void> completeTask(String id) async {
  final repo = ref.read(taskRepositoryProvider);
  final undoSvc = ref.read(undoServiceProvider);
  final task = await ref.read(taskDetailProvider(id).future);
  if (task != null) {
    final undoAction = CompleteTaskUndo(taskId: id, taskTitle: task.title, repository: repo);
    undoSvc.record(undoAction);
    await repo.completeTask(id);
    showUndoSnackBar(undoAction.description, undoSvc);
  }
}
```

**DB transaction pattern (task_dao.dart:494-506):**
```dart
Future<void> reorderTasks(List<String> taskIds, HlcService hlcService) {
  return transaction(() async {
    final meta = CrdtMetadata.stamp(hlcService);
    for (var i = 0; i < taskIds.length; i++) {
      await (update(tasks)..where((t) => t.id.equals(taskIds[i]))).write(
        TasksCompanion(sortOrder: Value(i), modified: Value(meta.modified)),
      );
    }
  });
}
```

**CallbackShortcuts pattern (shell_page.dart:556-632):**
```dart
CallbackShortcuts(
  bindings: {
    const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undoLastAction,
    const SingleActivator(LogicalKeyboardKey.slash, control: true): () => ShortcutCheatSheet.show(context),
    const SingleActivator(LogicalKeyboardKey.escape): _deselectTask,
    // ... more shortcuts
  },
  child: Focus(
    autofocus: true,
    onKeyEvent: (node, event) {
      if (event is! KeyDownEvent) return KeyEventResult.ignored;
      if (_isEditingText()) return KeyEventResult.ignored;
      // Handle bare keys (Delete, M, etc.)
    },
    child: Scaffold(body: ...),
  ),
)
```

**Text editing guard (shell_page.dart:228-236):**
```dart
bool _isEditingText() {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null) return false;
  return focus.context?.widget is EditableText ||
      focus.context?.findAncestorWidgetOfExactType<EditableText>() != null;
}
```

**WarmthTheme usage (from any widget):**
```dart
final warmth = Theme.of(context).extension<WarmthTheme>()!;
// warmth.cardRadius (14.0), warmth.cardShadow, warmth.dialogShadow
// warmth.cardBorderRadius, warmth.cardSurface, warmth.hoverShadow
```

**Inline token detection (inline_token_detector.dart):**
```dart
// InlineTokenDetector wraps a TextField and detects #tag, @context, !energy, ~time tokens
// TokenParseResult contains: title, tagIds, contextId, energyLevel, estimatedMinutes
// Energy tokens: !high, !med, !low → energyLevel string
// Time tokens: ~5m, ~15m, ~30m, ~1h, ~2h → estimatedMinutes int
```

### Duplicate Task Pattern (Needed for Context Menu)

No existing duplicate method exists. Implement via `TaskRepository.createTask` using all fields from the existing task:

```dart
Future<String> duplicateTask(String sourceTaskId) async {
  final task = await ref.read(taskDetailProvider(sourceTaskId).future);
  if (task == null) throw StateError('Task not found');

  return repo.createTask(
    title: '${task.title} (copy)',
    notes: task.notes.isNotEmpty ? task.notes : null,
    dueDate: task.dueDate,
    deferDate: task.deferDate,
    projectId: task.projectId,
    contextId: task.contextId,
    status: task.status,
    energyLevel: task.energyLevel,
    estimatedMinutes: task.estimatedMinutes,
  );
  // Note: Eisenhower quadrant and recurrence not passed through createTask
  // — need to update afterwards or extend createTask
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `PopupMenuButton` for menus | `MenuAnchor` + `SubmenuButton` for cascading | Flutter 3.10+ (2023) | Flutter team recommends MenuAnchor for desktop, but documented issues remain (#119532 keyboard traversal, #135327 click passthrough, #139555 right-click close). Project uses showMenu successfully — no migration needed. |
| `showMenu` for simple menus | `showMenu` still works fine | N/A | showMenu is not deprecated. It lacks built-in cascading but the post-frame callback pattern works. |
| Manual focus management | `FocusNode` + `FocusScope` | Always | Standard Flutter pattern. Inline editing requires careful focus lifecycle (create in initState, dispose in dispose). |
| `withOpacity()` for colors | `withValues(alpha:)` | Flutter 3.27+ | Project already uses `withValues(alpha:)` per decision [10-03] |

## Open Questions

1. **Eisenhower quadrant in createTask:** The `TaskRepository.createTask` method doesn't accept `eisenhowerQuadrant` as a parameter (defaults to 'q2' in the schema). For duplicate, the planner needs to either extend `createTask` or do a follow-up `updateTask` to set the quadrant. Same for `recurrenceRule`/`recurrenceType`.

2. **TaskRow widget size:** Adding inline edit mode, expanded context menu, and selection state to `TaskRow` (already 1095 lines) will make it very large. Consider extracting inline edit into a separate widget (`TaskRowInlineEdit`).

3. **Keyboard shortcut for '?':** The current cheat sheet uses `Ctrl+/` (`SingleActivator(LogicalKeyboardKey.slash, control: true)`). CONTEXT.md specifies bare `?` key (which is `Shift+/` on US keyboards). This means a different `SingleActivator` — needs `LogicalKeyboardKey.question` or detecting `shift+slash`. Must ensure it doesn't conflict when typing in text fields (the existing `_isEditingText()` guard handles this).

4. **Shortcuts reference as panel vs dialog:** The current `ShortcutCheatSheet` is a dialog. CONTEXT.md specifies it should be a sidebar panel replacing the detail panel. This requires converting from `showDialog` to a state-based panel swap in `ShellPage`.

## Sources

### Primary (HIGH confidence)
- **Codebase analysis:** Direct reading of `task_row.dart`, `undo_action.dart`, `undo_service.dart`, `shell_page.dart`, `task_list_provider.dart`, `task_repository.dart`, `warmth_theme_extension.dart`, `shortcut_cheat_sheet.dart`, `inline_token_detector.dart`, `task_model.dart`, `task_detail_provider.dart`
- **Flutter official docs (Context7):** MenuAnchor class documentation, menu bars and cascading menus migration guide, FocusNode lifecycle management
- **Flutter API docs:** `showMenu`, `PopupMenuItem`, `CallbackShortcuts`, `SingleActivator`, `GestureDetector.onSecondaryTapDown`

### Secondary (MEDIUM confidence)
- **Flutter GitHub issues:** #135327 (MenuAnchor click passthrough, closed/fixed), #139555 (MenuAnchor right-click close, closed/duplicate), #119532 (MenuAnchor keyboard traversal, open/P1)
- **Flutter migration guide (Context7):** Material 3 migration notes on menu system recommendations

### Tertiary (LOW confidence)
- None — all findings verified against codebase and official sources

## Metadata

**Confidence breakdown:**
- Inline editing patterns: HIGH (standard Flutter TextEditingController + FocusNode, verified against codebase)
- Context menu approach: HIGH (existing showMenu pattern proven in codebase, verified Flutter docs)
- Multi-select state management: HIGH (standard Riverpod Set<String> provider, no external dependencies)
- BatchUndoAction: HIGH (simple extension of existing UndoAction pattern)
- Keyboard shortcuts reference: HIGH (existing ShortcutCheatSheet widget to extend)
- showMenu vs MenuAnchor decision: HIGH (codebase already uses showMenu, MenuAnchor issues documented in Flutter GitHub)

**Research date:** 2026-03-08
**Valid until:** Stable — no external API dependencies, all patterns are mature Flutter fundamentals

---

*Phase: 15-ux-polish*
*Research completed: 2026-03-08*
