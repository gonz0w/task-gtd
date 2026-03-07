# Phase 1 Context: Foundation + Data Model

**Phase goal:** A running Flutter desktop app with CRDT-ready SQLite schema, task CRUD, list-based navigation shell, and verified launch on Linux and macOS.

**Requirements:** TSK-01, TSK-02, TSK-03, TSK-05, TSK-06, DES-03, PLT-01, PLT-02

## Decisions

### Navigation Shell Structure

- **Full GTD skeleton from day one.** Sidebar shows all GTD sections even though most aren't functional yet: Inbox, Today, Upcoming, Someday/Maybe, Logbook, plus Projects and Areas sections. Non-functional sections appear but are disabled/empty until later phases activate them. This establishes the GTD mental model immediately.
- **Grouped under headers.** Sections are grouped like Things 3: a top group (Inbox, Today, Upcoming, Anytime, Someday, Logbook), then a "Projects" group, then "Areas" group. Not a flat list.
- **Collapsible to icons.** Sidebar can collapse to a narrow icon-only rail to maximize the task list area. Expands back on click/hover or toggle button.
- **Subtle item counts.** Each sidebar item shows a task count badge (e.g., "Inbox 3") styled to be clean and understated — fits the warm Wunderlist aesthetic. No bold colored badges.

### Task Row & List Display

- **Medium density rows.** Each row shows: checkbox, title, right-aligned due date badge, and a single-line truncated notes preview beneath the title. Not too sparse, not cluttered.
- **Subtle overdue styling.** Only the due date text turns a warm red/coral color when overdue. The row itself stays visually unchanged — no background tinting, no icons. Clean and non-alarming.
- **Subtasks: count badge + inline expand.** Task rows show a subtask progress count (e.g., "2/5") as a badge. Clicking a disclosure arrow expands the subtask list inline within the main list. Both affordances available.
- **Completion animation then slide-away.** Checking a task: checkbox fills, satisfying completion animation (Wunderlist-style strikethrough + visual feedback), then the row slides out of the list after a short delay. Task moves to Logbook.

### Task Creation & Editing Flow

- **Dual creation paths.** Inline "add task" row at the bottom of any list for quick title-only entry (type and Enter). Plus a more detailed creation form (accessible via button or shortcut) with title, due date, defer date, and notes fields. Both paths available from Phase 1.
- **Side panel editing.** Clicking a task opens a detail panel sliding in from the right (like Things 3 / Todoist). The task list remains visible and interactive on the left. All fields editable in the panel.
- **Rich-text toolbar for notes.** Notes editing uses a toolbar with formatting buttons (bold, italic, bullets, headers, links) that produces markdown under the hood. Users don't need to know markdown syntax. Rendered output is what they see when not editing.
- **Rich subtask model.** Subtasks are not bare checkboxes — they support their own due dates and assignable properties. In the editing panel, subtasks have an always-ready empty input at the bottom (type and Enter to add, Google Keep style). Subtasks are reorderable via drag-and-drop. This is still one level only (subtasks cannot have sub-subtasks).

## Agent's Discretion

- Exact sidebar icon choices for collapsed state
- Specific animation timing and easing curves for task completion
- Detail panel width and responsive breakpoint behavior
- Exact color values for overdue styling and Wunderlist-warm palette (research/planning should establish a base palette)
- Which subtask properties beyond due date to include (keep minimal for Phase 1 — title, done, due date, sort order)
- Rich-text toolbar library selection (agent evaluates Flutter options)
- Whether the detailed creation form is a modal dialog or expands inline

## Deferred Ideas

None raised during discussion.
