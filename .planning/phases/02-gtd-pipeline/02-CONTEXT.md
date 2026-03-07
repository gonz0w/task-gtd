# Phase 2: GTD Pipeline - Context

**Gathered:** 2026-03-07
**Status:** Ready for planning

<domain>
## Phase Boundary

Complete capture -> clarify -> organize workflow. Users capture tasks in under 3 seconds, process their inbox through the GTD decision tree, and organize into projects/contexts/areas. Includes recurring tasks, drag-and-drop reordering, tags, and Logbook archive. No AI, no Eisenhower ranking (Phase 3), no search (Phase 5).

</domain>

<decisions>
## Implementation Decisions

### Quick Capture
- **Modal dialog** centered on screen, triggered by global hotkey — title field with optional fields collapsed below
- **Inline date detection** as user types (Todoist-style) — detected dates highlight in the title, parsed date chip appears below
- **Dismiss immediately** after Enter — one task captured, modal gone, back to what you were doing
- **Floating capture window** when app is in background — small standalone window appears above current work, captures the task, disappears (app stays in background)

### Inbox Clarify Workflow
- **One-at-a-time triage card** — single item fills the view, big and focused. Decide, next slides in.
- **Single row of all destinations** — show Next Action, Project, Someday, Reference, Waiting For, Trash all at once. No two-step "actionable?" gate. Power users go direct.
- **Route with required minimum** — after picking destination, must assign at least a context before the item moves (enforces GTD discipline)
- **Skip allowed** — "Skip" / "Later" button puts item at back of the queue for revisit
- **Celebration state on Inbox Zero** — satisfying visual moment (illustration, checkmark animation), then auto-navigate back to previous view
- **Routing to Project** uses autocomplete dropdown — type to search existing projects, or type a new name to create on the fly
- **Waiting For** captures just "who" — simple text field for the person's name, no date required
- **Power user bypass (CLR-04)** — drag to sidebar, right-click context menu "Move to ->", and keyboard shortcut (select item, press "m", pick destination). All three methods available.

### Projects & Areas Structure
- **Nested tree sidebar** — Areas as collapsible groups, projects indented underneath. Matches Phase 1 sidebar pattern.
- **Next Action: auto with override** — first incomplete task auto-selected, user can pin a different one. Pin persists until completed, then auto-detection resumes.
- **Subtle progress bar** — thin horizontal bar showing fraction complete (e.g., 4/7), visible in sidebar and project header. Keep it understated.
- **Area page is a dashboard overview** — summary view with project progress bars, total task counts, overdue items across all projects in the area. Status report feel.
- **Project creation: name required, area optional** — name is required, area picker shown but can be left as "None" / unassigned
- **Tasks can be standalone with nudge** — tasks can live without a project, but if one lingers without a project for a while, surface a gentle suggestion to assign one
- **Waiting For view** — flat list with person column, sortable by person, date delegated, or task name
- **Managed tags with colors** — tags have a management screen (like contexts), with names and optional colors. Can filter by them in any view. Distinct from contexts.

### Recurring Tasks & Logbook
- **Next instance auto-creates after animation** — complete a recurring task, see the completion animation, then the new instance appears with the next due date. Completed one goes to Logbook.
- **Visible schedule in list** — repeat icon plus subtle schedule text ("Every Monday", "Monthly") visible in the task row
- **Recurrence setup: both natural language and picker** — natural language in quick capture and inline fields ("every Monday"), structured picker in task detail panel for complex schedules (frequency, interval, day selection)
- **Subtasks reset on recurrence** — next instance gets the same subtasks, all unchecked. Reusable checklist template behavior.
- **Recurrence calculation: user choice** — offer "Fixed schedule" (from due date) and "After completion" (from completion date). Default to fixed.
- **Logbook grouped by completion date** — date headers (Today, Yesterday, This Week, January 2026, etc.), most recent first
- **Uncomplete to restore** — click to mark incomplete, task returns to its original list/project
- **Drag-and-drop + right-click move** — drag task to sidebar project (with highlighted drop zones + tooltip), or right-click -> "Move to project" with autocomplete picker

### Agent's Discretion
- Exact capture modal field layout and collapse behavior
- Date parsing library choice and supported expressions
- Triage card transition animations between items
- Inbox zero illustration/animation design
- Progress bar visual style (color, thickness, position)
- Area dashboard layout and card arrangement
- Tag color palette defaults
- Recurring task picker UI layout details
- Logbook date grouping thresholds (when "This Week" becomes specific dates)

</decisions>

<specifics>
## Specific Ideas

- Capture should feel like Spotlight/Raycast — fast, floating, no friction. But structured as a modal with visible optional fields, not just a text bar.
- Inline date detection like Todoist — highlights in the title text as you type, not a separate parsing step.
- Triage card should feel like a focused decision moment — not a form to fill out, but a routing decision with minimal required metadata (context).
- The power user bypass methods (drag, right-click, keyboard "m") should work identically to the clarify routing destinations — same endpoints, different input method.
- Progress bars should be subtle enough that the sidebar doesn't feel cluttered — think thin line, not chunky bar.
- "After completion" recurrence is for things like "water plants every 5 days" where the actual completion date matters. "Fixed schedule" is for "team meeting every Monday" where the cadence is locked.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope.

</deferred>

---

*Phase: 02-gtd-pipeline*
*Context gathered: 2026-03-07*
