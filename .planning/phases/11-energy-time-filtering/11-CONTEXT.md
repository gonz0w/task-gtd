# Phase 11: Energy & Time Filtering - Context

**Gathered:** 2026-03-08
**Status:** Planned (4 plans)

<domain>
## Phase Boundary

Users can filter tasks by energy level and available time in Context Views and Next Actions. Combined with existing context filtering and Eisenhower sort, this completes GTD's canonical triple filter: context × energy × time. Client-side filtering only — no new schema migrations, no DAO query changes.

</domain>

<decisions>
## Implementation Decisions

### Filter Bar Layout & Placement
- Energy + time filter controls added to the **same row** as existing context filter chips — appended to the right
- Small group labels above each section: "Context" | "Energy" | "Time" — label styling at agent's discretion (match existing caption patterns)
- Filter bar has a **subtle warm-tinted background** to visually separate it from the task list below
- **Both Context Views and Next Actions** get the identical filter bar
- On Context Views: context group shows the currently selected context as a **read-only chip** (context is sidebar-determined) — all three groups visible
- On Next Actions: energy + time filters integrate with existing multi-context chips — exact placement at agent's discretion based on existing layout
- **Responsive collapse**: below a width threshold, energy + time filters collapse into a single "Filters" button with a **badge count** showing active filter count; popover layout at agent's discretion
- Keyboard shortcuts for filters deferred to Phase 15

### Energy Filter Widget
- **Chip group** with three chips: High / Medium / Low
- Each chip shows **colored bolt icon + text label** (matches Phase 10 task row visual language)
- **Single-select**: selecting one deselects any other; tapping the active chip deselects it (shows all)
- Active chip uses **filled background** in the energy level's warm color (coral for High, amber for Medium, tan for Low)
- Deselected chips use ghost/outline style
- Separate **"Include no-energy" toggle** — small toggle/checkbox near energy chips
  - Default: ON (null energy tasks pass through)
  - Persists across app restarts (device-local settings DB)

### Time Filter Widget
- **Snapping slider** with positions: 5m, 15m, 30m, 1h, 2h, Any
- "Any" is the rightmost position (no time filter active)
- **Visible tick marks** at each snap point with labels below the track
- **Always-visible label** showing current threshold (e.g., "≤ 30m") + visual **snap feedback** when hitting preset stops
- Separate **"Include unestimated" toggle** — small toggle/checkbox near time slider
  - Default: ON (null time tasks pass through)
  - Persists across app restarts (device-local settings DB)

### Filter Composition & Logic
- Energy + time filters use **AND logic** (intersection) — task must match both active filters
- Null handling is **configurable via toggles** — when "Include unset" is ON, null values pass through that filter; when OFF, null values are excluded
- Eisenhower sort order within filtered results is **unchanged** (Q1 > Q2 > Q3 > Q4) — filtering narrows, sort stays the same
- Default state on first launch: all filters off (no energy selected, time slider at "Any", both "Include unset" toggles ON)
- After first use: **remember last used** values across app restarts

### Filter State & Persistence
- Energy selection, time threshold, and both "Include unset" toggles **persist across app restarts** via device-local settings DB (SettingsDao + SettingsKeys)
- Filter state is **global** — energy + time filters shared across all views; context filter is per-view (sidebar-determined)
- **Device-local only** — filter preferences do NOT sync between devices (synced settings deferred to Phase 14)
- "Show all" resets ALL filters at once (energy deselected, time to "Any", toggles back to ON)
- Reset confirmation: agent's discretion (toast/no toast based on existing patterns)

### Filtered Results Feedback
- **"X of Y shown" counter** integrated into list section header, visible **only when filters are active**
- When "Include unset" toggle is OFF: counter shows breakdown hint, e.g., "3 of 12 shown (5 unestimated hidden)"
- Breakdown hint only appears when the toggle is OFF — explains why tasks are missing
- Counter **animates** (number transitions smoothly) in sync with list filter animation
- **Filter animation**: tasks that don't match fade out / slide away when filter changes — animated transition, not instant (consistent with Phase 7 animation patterns)
- "Show all" reset button appears in **two locations**: end of filter bar (when any filter is active) + in the zero-results empty state

### Zero Results Empty State
- Uses **warm empty state pattern** from Phase 7 (friendly illustration/icon + encouraging copy)
- Message: "No tasks match these filters"
- **Smart suggestions**: empty state analyzes current filters and suggests which change would show the most results (e.g., "Try raising time to 1h" or "Show all energy levels")
- Prominent "Show all tasks" button

### Agent's Discretion
- Filter bar group label styling (match existing caption/label patterns)
- Compact "Filters" popover layout at narrow widths
- Next Actions integration layout (how energy + time sit alongside existing multi-context chips)
- Reset confirmation toast (yes/no, based on existing snackbar patterns)
- Filter animation easing curves and durations (match Phase 7 precedent)
- Counter animation style (counting vs cross-fade)
- Smart suggestion algorithm complexity (simple heuristic vs exhaustive)

</decisions>

<specifics>
## Specific Ideas

- The GTD triple filter (context × energy × time) with Eisenhower sort is the v1.2 value proposition — no major competitor does this well
- Energy chips with filled warm colors create visual continuity between the filter bar and the energy bolt icons on task rows
- Time slider with snap points mirrors the preset-only approach from Phase 10 (5m, 15m, 30m, 1h, 2h) — users think in these buckets
- "Include unset" toggles solve the cold-start problem: users who haven't estimated all tasks yet still see them by default, but power users can filter strictly
- Breakdown hint "(5 unestimated hidden)" teaches users that their tasks lack metadata — subtle nudge to add estimates
- Smart suggestions in the zero-results empty state prevent frustration — tells users exactly what to change instead of a dead end
- Animated counter and list transitions make filtering feel responsive and polished, not jarring

</specifics>

<deferred>
## Deferred Ideas

- **Synced settings table** (CrdtColumns) for filter preferences syncing between devices → Phase 14: Settings Consolidation
- **Keyboard shortcuts** for filter cycling (Alt+E for energy, Alt+T for time) → Phase 15: UX Polish
- **Filter presets** (e.g., "My commute": Low energy + ≤15m) — named saved filter combinations → v2.0

</deferred>

---

*Phase: 11-energy-time-filtering*
*Context gathered: 2026-03-08*
