# Phase 3: Context + Eisenhower Engage - Context

**Gathered:** 2026-03-07
**Status:** Ready for planning

<domain>
## Phase Boundary

The differentiating hybrid view: context-filtered task lists ranked by Eisenhower quadrant. Users filter tasks by context to see what's available in their current situation, with Eisenhower quadrant ranking driving sort order. Includes a unified Next Actions view and deferred task reveal behavior. Creating tasks, contexts, and the clarify workflow already exist from Phase 2.

</domain>

<decisions>
## Implementation Decisions

### Context filtering interaction
- **Two-layer approach:** Sidebar click for quick single-context filtering, popover multi-select for combining contexts
- Clicking a context in the sidebar **navigates to a dedicated context view** (replaces main content area, like clicking a project)
- The multi-select popover filter button appears **only on the Next Actions view** — not on every list view
- Multi-context selection uses **OR logic** (show tasks matching ANY selected context)
- Context views show **project name as a subtitle or badge** on each task row so the user knows where tasks live
- **No context chips at top of context view** — sidebar already provides navigation between contexts
- Sidebar shows **count badges** per context (e.g., "@computer (12)")

### Eisenhower assignment flow
- **Dropdown picker on task detail panel** for deliberate quadrant assignment
- **Inline icon in the task list row** that cycles through quadrants on click (Q1 → Q2 → Q3 → Q4 → Q1)
- Inline indicator uses **icons with subtle colors** — readable but not flashy, fits warm aesthetic
- Default quadrant is Q2 (Important, Not Urgent) per roadmap notes
- Quadrant labels use **GTD-friendly action language:** "Do First", "Schedule", "Delegate", "Drop"

### Next Actions unified view
- Shows **all actionable tasks** — everything not deferred, not someday/maybe, not waiting-for (full "available to do" list)
- Tasks **grouped by Eisenhower quadrant** — four sections: Do First, Schedule, Delegate, Drop
- Within each quadrant group, tasks **sorted by due date** (soonest first, no due date at bottom)
- Each task row shows **both project and context metadata** for full orientation
- Multi-context popover filter available on this view for cross-cutting filtering

### Deferred task reveal
- When a deferred task's start date arrives, it gets a **subtle "new" indicator badge**
- Badge **clears after 24 hours** automatically (time-based, not interaction-based)
- Newly available tasks appear in a **collapsible "Became available today" section at the top of the Next Actions view** before the quadrant groups

### Agent's Discretion
- Specific icon choices per quadrant (Do First, Schedule, Delegate, Drop)
- Subtle color palette for quadrant indicators
- Exact "new" badge design for deferred task reveal
- Popover multi-select filter component design
- Context view empty state
- Loading/transition behavior when switching contexts via sidebar

</decisions>

<specifics>
## Specific Ideas

- Context narrows (what CAN you do), Eisenhower ranks (what SHOULD you do) — this is the core innovation
- Progressive disclosure: Eisenhower ranking appears as sort order in lists, NOT as a visible 2×2 matrix
- The overall feel should be aesthetically clean — filtering is layered (quick sidebar, comprehensive popover) not cluttered
- Count badges on sidebar contexts give at-a-glance workload distribution

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 03-context-eisenhower-engage*
*Context gathered: 2026-03-07*
