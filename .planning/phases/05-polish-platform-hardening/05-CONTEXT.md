# Phase 5 Context: Polish + Platform Hardening

## Decisions

### Search UX & Behavior

- **Search bar placement**: Persistent search bar always visible at the top of the main content area
- **Search scope**: Everything — task titles, task notes/descriptions, project names, context names, tags, subtask titles
- **Results presentation**: Dropdown/popover beneath the search bar showing matches (not a dedicated page, not in-place filtering)
- **Search behavior**: Live as-you-type instant filtering (keyword search against local SQLite — no debounce issues expected)
- **Search type**: Keyword search only for v1. Semantic/vector search (SEM-01) is deferred to v2

### Theming & Visual Polish

- **Theming system**: Full theming infrastructure via flex_color_scheme — not just light/dark but a proper theme system
- **Default theme**: Clean up existing warm Wunderlist-inspired theme as the default. Improve typography, modern icons (replace dots), proper shadows, smooth transitions
- **Dark mode**: Warm dark (dark grays/browns with warm accent colors preserved) as the default dark theme option — NOT true dark or cool/clinical
- **Theme toggle location**: Settings page (not a quick-toggle in sidebar)
- **Overall feel**: Fun and inviting — a place users want to spend time working — but not overboard. Productive, not playful

### Keyboard Shortcuts

- **Key conventions**: Platform-native (Cmd+key on macOS, Ctrl+key on Linux) — follow OS conventions, no custom schemes
- **Shortcut actions**: All core actions covered:
  - Navigate between views (Inbox, Next Actions, contexts, etc.)
  - Complete/uncomplete a task
  - Delete a task
  - Open task detail
  - Move task to project/context
  - Search focus (Ctrl/Cmd+K or Ctrl/Cmd+F)
  - New project/context
  - Undo (Ctrl/Cmd+Z — required by PLT-06)
- **Discoverability**: Both tooltip hints on hover (e.g., "Complete (Ctrl+D)") AND a keyboard shortcut cheat sheet (accessible via Ctrl/Cmd+? or help menu)
- **Keyboard-only navigation mode**: NOT in scope — shortcuts are for actions, not full mouse-free navigation

### Notifications & Undo

- **Notification timing**: Configurable — user sets default reminder offset (e.g., 15 min before, 1 hour before, morning of due date)
- **Notification persistence**:
  - Persistent (stays in OS notification center): Eisenhower Q1 tasks, overdue tasks, user-flagged tasks
  - One-shot (fires once, gone if missed): Everything else
- **Undo scope**: All destructive actions are undoable EXCEPT bulk operations:
  - Task deletion
  - Task completion (uncomplete)
  - Moving task to different project/context
  - Clarify routing decisions (Someday, Trash, etc.)
- **Undo UX**: Both mechanisms:
  - Snackbar/toast at bottom with "Undo" button (~5 seconds, Gmail-style) after each destructive action
  - Ctrl/Cmd+Z stack that silently undoes last N actions
  - Both operate on the same undo stack

## Deferred Ideas

- Semantic/vector search (SEM-01) — already tracked as v2
- Full keyboard-only navigation mode — may revisit post-v1
- Bulk operation undo — complexity not justified for v1

## Agent's Discretion

- Specific search ranking algorithm (how to order results in the popover)
- Exact keyboard shortcut key assignments (follow platform conventions, avoid conflicts with existing capture hotkey)
- Undo stack depth limit (reasonable default, e.g., 20-50 actions)
- Notification permission handling and fallback when OS notifications unavailable
- Specific flex_color_scheme theme configuration and color palette tuning
- Performance optimization techniques for cold start and memory targets (PLT-03, PLT-04)
- Cross-platform QA test matrix specifics (which distros, which macOS versions)
