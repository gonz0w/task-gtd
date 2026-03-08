# Phase 12: Habit Tracking - Context

**Gathered:** 2026-03-08
**Status:** Ready for planning

<domain>
## Phase Boundary

Users can track daily habits with compassionate streak tracking, see completion patterns over time, and build consistency without punitive streak resets. Habits are a distinct concept with daily completions, grace periods, skip days, and visual heatmap. Creating tasks, recurring task management, and notifications are separate concerns.

</domain>

<decisions>
## Implementation Decisions

### Habit List Presentation
- Dedicated habits page as a top-level nav item, PLUS compact widget on dashboard and summary in weekly review
- Dashboard widget: progress summary style — "3/5 done today" with progress ring/bar, tap to expand
- Weekly review: both this week's completion grid AND streak health summary (which grew, broke, or at risk)
- Habit page header: date + progress count ("Monday, Jan 20 — 3/7 done")
- Each habit in list shows: today's completion checkbox, current streak count (chain link icon, medium emphasis), mini 7-day dot indicator (filled/empty/dimmed), best streak
- Habits ordered: incomplete first, completed sink to bottom
- Within groups: user-controlled via drag-and-drop reorder
- Visual grouping by time of day: sections for Anytime (top), Morning, Afternoon, Evening
- "Anytime" is the default time-of-day tag; user can optionally set morning/afternoon/evening
- Filter bar with both tag/category filter AND completion status filter (All / Done / Not done)
- Habits support optional tags/categories for grouping and filtering
- Design for 10+ habits — needs scrolling, filtering, sections
- Each habit gets a user-chosen emoji via emoji picker for visual differentiation
- Tapping a habit opens a full detail page (heatmap as hero, stats, edit fields, badges)

### Habit Creation & Lifecycle
- Two creation paths: convert existing recurring task to habit, OR create standalone habit directly
- Supported frequencies: daily, weekdays (Mon-Fri), weekly
- For weekly habits: counter-per-week model ("2/3 this week"), mark +1 each time
- Archive + delete: archive preserves history and can be restored, delete removes everything

### Completion Interaction
- Single-tap completion with checkbox fill + subtle scale/bounce animation
- Undo via snackbar toast (brief "Undo" toast, disappears after a few seconds) — NOT toggle behavior
- Backfill: can mark completions up to 3 days back, not further
- Streak counter animates inline on completion (e.g., 4 → 5 days)
- Confetti animation when ALL habits for the day are completed
- Long-press a habit to expand optional note field for that completion
- Completion notes are optional, never required

### Task-Habit Bidirectional Link
- Completing a habit auto-completes the linked recurring task for today
- Completing a recurring task from the task list auto-marks the linked habit as done
- Cross-completion shows subtle toast: "Also marked [habit name] as done"

### Time-of-Day Tags
- Habits can be tagged: Anytime (default), Morning, Afternoon, Evening
- Habit list visually groups by time-of-day with section headers — all visible, no auto-filtering
- "Anytime" habits appear at the top, before time-specific groups

### Streak Display & Tone
- Chain link icon (🔗) for streak representation
- Medium emphasis on streak numbers — clearly visible but not dominating
- On streak break: "New start! Your best was 14 days" — focus on achievement, not failure
- At-risk visual warning when streak is in grace period — color change using app theme colors (warm palette), not hardcoded green/amber
- Compassionate nudges when streaks are at risk — appears in both dashboard widget and habit list header
- Example nudge: "You're at risk of losing your 14-day streak — still time today!"
- Mini 7-day indicator: small dots — filled for done, empty for missed, dimmed for skipped/grace

### Skip Days
- Users can mark a day as intentional rest/skip — streak continues through skip days
- Skip days limited: configurable 1-2 per week per habit
- Skip days visually appear as dimmed completed state (lighter version of "completed")
- Skip days excluded from completion rate denominator (rate = completed / (total - skips))

### Completion Rate & Stats
- Completion rate shown everywhere: habit list, detail page, weekly review, dashboard widget
- Both overall (all habits) and per-habit completion rates
- Detail page stat cards: current streak, best streak, completion rate, total completions, skip days used

### Milestones & Badges
- Milestone celebrations at key streak counts: 7, 30, 60, 100, 365 days
- Both animation AND permanent badge earned at milestones
- Per-habit milestone badges plus global achievements (e.g., "10 habits tracked")
- Badges displayed below heatmap on habit detail page

### Agent's Discretion
- Exact spacing, typography, and component sizing
- Loading skeleton design for habit list and heatmap
- Error state handling
- Exact animation implementations (confetti, scale/bounce, streak counter animation)
- Compression of stats cards on smaller screens
- Badge icon/visual design
- Nudge copy variations
- Exact app theme color mapping for streak states

</decisions>

<specifics>
## Specific Ideas

- GitHub-style contribution graph for the heatmap — weeks as columns, days as rows
- "Don't break the chain" metaphor with chain link icon for streaks
- Dashboard widget acts as a quick progress ring — not a full list
- Heatmap is the hero of the detail page — stats cards above, badges below
- Completion notes only accessible via heatmap cell tap (no separate notes log/history view)
- Warm palette colors adapted from existing app theme for all streak/heatmap states

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 12-habit-tracking*
*Context gathered: 2026-03-08*
