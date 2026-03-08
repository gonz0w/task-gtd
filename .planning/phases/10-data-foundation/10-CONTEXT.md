# Phase 10: Data Foundation - Context

**Gathered:** 2026-03-08
**Status:** Ready for planning

<domain>
## Phase Boundary

Tasks carry energy level (High/Medium/Low) and time estimate metadata. Schema migration adds columns, CRDT sync engine handles cross-version safety, and users can see/edit energy and time from task rows, detail panel, clarify flow, and task creation.

</domain>

<decisions>
## Implementation Decisions

### Energy Level Presentation
- Lightning bolt icon with color coding on task rows — warm gradient palette: hot coral (high), warm amber (medium), muted tan (low)
- Faded/ghost lightning bolt shown when energy is unset (null) — signals the field exists and can be set
- Tapping the energy icon on a task row cycles through levels: null → High → Medium → Low → null (inline cycling, like Eisenhower)
- Energy icon is slightly smaller than the Eisenhower icon — secondary visual weight, energy is context not primary priority
- In the detail panel, energy picker shows icon + text label ("High Energy" / "Medium" / "Low") — explicit, not icon-only
- Picker style in detail panel: Agent's discretion (segmented button or icon chips — whichever fits best)

### Time Estimate Interactions
- Preset chips only: 5m, 15m, 30m, 1h, 2h — no custom input field
- Tooltip on the 2h chip: "Tasks over 2 hours should be broken down further" — GTD methodology reinforcement
- Time displays as a text badge on task rows: "15m" / "1h" / "2h" in a small muted pill
- No placeholder when time is unset (null) — badge only appears when a time estimate is assigned (unlike energy which shows a faded icon)

### Task Row Badge Density
- Badge order in trailing section: Eisenhower > Energy > Time > Recurrence (priority → capacity context → schedule)
- Standard spacing (8px / Spacing.sm) between badges
- Responsive collapse at narrow widths: time badge hides first, then energy, then recurrence — Eisenhower and due date always visible
- Compact density mode hides energy + time badges entirely — only shows Eisenhower, recurrence, due date

### Detail Panel & Clarify Placement
- Energy and time fields grouped with the Eisenhower picker in the detail panel — they're all task engagement properties
- In the clarify/triage flow: energy and time appear as optional fields in the organize step alongside context/project/Eisenhower
- Task creation form (Ctrl+Shift+N): includes energy and time as optional fields
- Inline add (Ctrl+N): supports NL syntax tokens — `~30m` for time estimate, `!high` / `!med` / `!low` for energy level

### Agent's Discretion
- Energy picker widget style in detail panel (segmented button vs icon chips)
- Exact warm gradient color values for energy levels (must not clash with Eisenhower coral/blue/amber/gray)
- Loading/error states for new fields
- Exact responsive width breakpoint for badge collapse
- Time chip layout in detail panel and creation form

</decisions>

<specifics>
## Specific Ideas

- Energy inline cycling follows the exact same interaction pattern as Eisenhower inline cycling on task rows
- Warm gradient for energy colors (coral → amber → tan) keeps the energy indicators within the app's warm aesthetic rather than using clinical traffic-light green/amber/red
- The "break it down" tooltip on the 2h time chip reinforces GTD's two-minute/next-action philosophy — tasks should be actionable, not overwhelming
- NL tokens for inline add (`~30m`, `!high`) follow the existing NL parsing pattern used for dates

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 10-data-foundation*
*Context gathered: 2026-03-08*
