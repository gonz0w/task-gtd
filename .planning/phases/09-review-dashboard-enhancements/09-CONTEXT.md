# Phase 9 Context: Review Dashboard + Enhancements

## Decisions

### Dashboard Layout & Hierarchy

- **Navigation placement**: Dashboard is a **separate sidebar item**, independent from the Review wizard. Both Review and Dashboard are distinct sidebar destinations — dashboard for viewing system health, review for the guided wizard flow
- **Visual style**: **Stat cards** — individual cards with a large number, label, and color-coded severity indicator. Clean, scannable layout consistent with the warm Wunderlist aesthetic
- **Visual priority**: **System health metrics dominate** — the 4 health metric cards (inbox count, overdue items, stale projects, waiting-for) are the hero section at the top of the dashboard. Streak and summary are secondary, below
- **Project detail level**: **Names + health badges** — stale projects section shows project names with their health status badges (needs_action, stalled, healthy) inline on the dashboard, not just a count
- **Layout flow** (top to bottom):
  1. Health metric stat cards (hero section)
  2. Stale projects list with health badges
  3. Streak counter with icon
  4. Last review summary card

### Streak Counter Behavior

- **Streak tolerance**: **7-day window** — as long as a review is completed within 7 days of the last one, the streak holds. Missing a full week breaks the streak. Simple, forgiving, encourages consistency without punishing life
- **Display style**: **Number + icon** — a large streak number (e.g., "12") with a flame or star icon and "week streak" label. Simple, clean, motivating
- **Broken streak UX**: **Reset to 0, show best** — counter resets to 0 when broken, but "Best: 12 weeks" is shown underneath so the user's progress isn't lost. Encouraging but honest
- **Streak visibility**: **Dashboard + review completion** — streak appears on the dashboard page and also on the post-review completion screen inside the wizard. Two places only — sidebar badge remains the existing warm amber dot for "due" status, not a streak number

### Post-Review Summary Lifecycle

- **History depth**: **Last review only** — dashboard shows the summary from the most recently completed review. No history list or scrollable past summaries. The dashboard is about "now", not "over time"
- **Placement**: **Below health metrics** — health metrics are the hero section at top. Below that, a "Last Review" section shows a summary card with date and stats
- **Content**: **All 4 counters + duration** — show items processed, tasks created, projects reviewed, tasks moved, and review duration (completedAt - startedAt). All stats shown regardless of zero values — gives a complete picture every time

### Health Thresholds & Actions

- **Severity indicators**: **Color-coded cards** — card background or accent color shifts based on severity. Uses the existing warm palette: green/neutral when healthy, warm amber when attention needed, coral/red when critical
- **Inbox thresholds**: 0 = good (green/neutral), 1–10 = neutral (default card style), 11+ = needs attention (amber/coral accent)
- **Overdue thresholds**: 0 = good, 1+ = needs attention (any overdue task is worth flagging)
- **Stale projects**: Reuse Phase 8 project health logic exactly — `needs_action` (no next action) and `stalled` (7+ days no activity) are the warning states
- **Waiting-for**: Show count + oldest item age. Age > 14 days flags attention (delegated items going stale)
- **Card navigation**: **Click navigates** — clicking a metric card navigates to the relevant view. "Overdue: 5" → task list filtered to overdue. "Stale Projects: 3" → project list. "Inbox: 12" → inbox. Dashboard is actionable, not just informational

## Deferred Ideas

- Review history/analytics over time (completion trends, stats graphs) — v2 feature
- Configurable stale project threshold in settings — keep Phase 8 defaults for now
- Streak milestone celebrations (e.g., confetti at 10 weeks) — nice to have, not in scope
- Sidebar badge showing streak number — keep the existing warm amber dot for "due" status
- Calendar heat map for review history — too complex for this phase

## Agent's Discretion

- Exact card layout dimensions, padding, and spacing within the 4px grid
- Specific green/amber/coral color values for severity (should use existing AppColors warm palette)
- Flame vs star vs other icon choice for streak counter
- Stat card arrangement (2×2 grid vs horizontal row vs stacked)
- Dashboard scroll behavior if content exceeds viewport
- Exact duration formatting for review summary (e.g., "12 min" vs "12 minutes" vs "0:12:34")
- Sidebar index position for dashboard item (relative to existing Review at index 10)
- Whether stale project list is collapsible or always visible
- fl_chart vs percent_indicator vs custom widgets for any visualizations
- Navigation target specifics for card clicks (exact routes/filters)
- Animation/transition when navigating to dashboard page (should match Phase 7 lateral nav pattern)
