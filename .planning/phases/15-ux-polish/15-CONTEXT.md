# Phase 15: UX Polish - Context

**Gathered:** 2026-03-08
**Status:** Ready for planning

<domain>
## Phase Boundary

Task management feels fast and professional — inline editing eliminates unnecessary panel opens, context menus provide quick access to common actions, batch operations handle bulk changes efficiently, and keyboard shortcuts are discoverable. This polishes the existing feature-complete v1.2 app.

</domain>

<decisions>
## Implementation Decisions

### Inline editing behavior
- Double-click or F2 enters inline edit mode on any task row, in any view (inbox, next actions, context views, project detail, logbook — everywhere)
- Row expands slightly to show edit controls, with an elevated card feel (stronger shadow + warm glow, like the row has been "picked up")
- Inline edit fields: title text field (with NLP token parsing) + Eisenhower priority tap-to-cycle. That's it — minimal and clean
- NLP tokens in the title field: `~30m` for time estimate, `!high` for energy, date phrases like "tomorrow" — same parsing as quick capture. Tokens are stripped from title and applied to fields on save
- NLP tokens show live feedback while typing — recognized tokens highlight in a different color before save
- No separate inline controls for energy, time estimate, or due date — the NLP title field handles all of those
- Existing task row badges (energy bolt, time pill, Eisenhower icon) stay visible during edit mode as read-only reference
- Tab cycles between inline fields (title → priority), Shift+Tab goes back, Enter exits edit mode
- Fields save field-by-field as you change them (spreadsheet-like, no explicit save step)
- Escape discards ALL changes from the entire edit session — including undoing fields that were already auto-saved (batch undo of the inline edit session)
- Clicking another task while in inline edit: saves current edit, opens clicked task in detail panel (normal single-click behavior resumes)
- Subtle pencil icon on hover to hint that inline editing is available (discoverability)
- Inline new task creation: an "Add task" row at the bottom of task lists lets you type a title and press Enter to create a new task

### Agent's Discretion (inline editing)
- Detail panel behavior when inline editing the same task (close panel vs sync live — agent picks what avoids bugs)
- Exact field layout within the expanded row

### Context menu design
- Warm themed: rounded corners, warm shadows, warm hover highlight — consistent with app's visual language
- Grouped with dividers separating action categories
- Current values shown with checkmarks in submenus (e.g., current priority quadrant gets a checkmark)
- Submenus use cascading flyout pattern (hover to expand)
- Full task context menu (10 actions in 4 groups):
  1. Complete
  ---
  2. Set Priority ▶ (Q1, Q2, Q3, Q4 + Clear — with checkmark on current)
  3. Set Energy ▶ (High, Medium, Low + Clear)
  4. Set Due Date ▶ (Today, Tomorrow, Next Week, Pick Date…, Clear)
  5. Set Time Estimate ▶ (5m, 15m, 30m, 1h, 2h, Custom, Clear)
  6. Set Context ▶ (list of all contexts)
  7. Set Tags ▶ (checkboxes for all tags)
  ---
  8. Move To ▶ (Projects + Areas + System lists: Inbox, Someday/Maybe, Waiting For)
  9. Duplicate
  ---
  10. Delete
- Delete executes immediately + undo toast (no confirmation dialog)
- No keyboard shortcuts displayed in context menu items — shortcuts are in the '?' reference only
- Context menus on all entity types, not just tasks:
  - Projects: Rename, Archive, Delete
  - Habits: Edit, Pause, Delete
  - Areas: Rename, Delete
  - Contexts: Rename, Delete
- Batch-aware: when multiple tasks are selected, right-click shows "Complete 5 tasks", "Delete 5 tasks", etc.
- Right-clicking an unselected task replaces the current selection with just that task (standard desktop behavior)

### Multi-select & batch UX
- Selection via Ctrl/Cmd+click (individual) and Shift+click (range)
- Ctrl+A selects all visible tasks in the current filtered view
- Selected rows show warm highlight background — no selection checkboxes, clean look
- Floating batch action bar appears at the bottom of the content area when tasks are selected
- Batch bar shows: task count ("5 selected"), Complete, Delete, Move To, Set Priority buttons, and an X button to deselect all
- Escape key also clears selection
- Full batch actions available via right-click context menu (same menu as single task, but batch-aware labels)
- Batch delete uses delete + undo toast (same as single delete — no confirmation dialog regardless of count)
- Single undo entry per batch operation (BatchUndoAction wrapping all individual actions)
- Selection clears on view navigation

### Keyboard shortcuts reference
- Activated by pressing '?' — opens a sidebar panel that replaces the detail panel
- Not searchable — grouped list is sufficient
- Four shortcut categories: Navigation, Task Actions, View Switching, Focus Mode
- Press Escape or '?' again to close and return to the detail panel

### Agent's Discretion (general)
- Exact keyboard shortcut assignments for new actions (inline edit, batch operations)
- Batch bar animation (slide up, fade in, etc.)
- How "Pick Date…" in the context menu opens the calendar (inline popover vs dialog)
- Custom time estimate input in context menu

</decisions>

<specifics>
## Specific Ideas

- Inline editing should feel like editing a spreadsheet row — quick, field-to-field with Tab, live-saving
- The elevated card feel during inline edit should be similar to how drag-and-drop picks up items — a subtle lift
- NLP token highlighting in the title field should use a distinct but warm color (not harsh syntax highlighting)
- Batch bar at the bottom should feel like Gmail's batch action bar — unobtrusive until you need it
- Context menus should feel native-like despite being Flutter custom widgets

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 15-ux-polish*
*Context gathered: 2026-03-08*
