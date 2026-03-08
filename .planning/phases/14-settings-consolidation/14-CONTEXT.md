# Phase 14: Settings Consolidation - Context

**Gathered:** 2026-03-08
**Status:** Ready for planning

<domain>
## Phase Boundary

All app preferences accessible from one organized settings page with categorized tabs (Workflow, Appearance, Sync, About). Replaces scattered settings. Includes sync enable/disable UI with directory selection, and defaults for all v1.2 features (energy level, time estimate, habit grace days, focus mode). All settings through SettingsDao with SettingsKeys — no exceptions.

</domain>

<decisions>
## Implementation Decisions

### Category Layout & Navigation
- Full-screen settings page (not dialog/overlay), accessed via gear icon in header/toolbar
- Back arrow in header navigates to previous view (standard navigation stack)
- Horizontal tab bar at top with text-only labels (no icons): Workflow, Appearance, Sync, About — in that order
- Tab bar is fixed/sticky — only the content area scrolls
- Page title updates to reflect active category: "Settings — Workflow", "Settings — Appearance", etc.
- Remembers last visited tab — opens to whichever category the user was last viewing
- Subtle fade/slide animation when switching between tabs
- Content area has a max-width constraint (e.g., 600-800px) and centers on wide screens
- Sub-sections within categories with header labels and spacing (no divider lines)
- Changes apply immediately — no save button
- Brief highlight/flash on the changed setting row as visual confirmation
- Reset to defaults button at the bottom of each category — resets immediately with undo snackbar (no confirmation dialog)
- Agent handles categorization of remaining existing settings (theme → Appearance, density → Appearance, review day → Workflow)
- No search — 4 categories with ~15 settings is navigable via tabs
- About tab includes: app version, build number, changelog link, open-source licenses, support/feedback link

### Sync Settings UX
- Toggle to enable/disable sync
- When enabling: brief explanation of what sync does (including what data syncs: tasks, habits, projects, etc.) → then directory picker
- Immediate first sync after directory selection
- Allow toggle off during active sync → show "Finishing sync…" with spinner, user can navigate away freely
- Reassurance message when disabling: "Your data is safe locally. Sync can be re-enabled anytime."
- Sync status display when enabled: directory path (abbreviated with ~), last synced time, file/item count
- "Sync now" manual trigger button — shows snackbar notification for progress/completion
- Brief recent sync history: last 3-5 events with time, outcome, and item count (e.g., "2:30 PM — Synced 12 items")
- Sync errors: badge on Sync tab label + inline error message with suggested fix inside the tab
- No "Open folder" button — just display the path

### Feature Default Controls
- All defaults under Workflow tab, organized in sub-sections: "Task Defaults", "Habits", "Focus Mode"
- Each sub-section has a brief one-liner description (e.g., "Set defaults for new tasks")
- Default energy level: dropdown/segmented picker with a "None" option (no pre-set energy)
- Default time estimate: slider with snap presets (15, 30, 45, 60, 90, 120 min range), "None" option available, tooltip shows value on drag only
- Habit grace days: segmented control showing "0", "1", "2" with subtitle "Days you can miss before streak resets"
- Focus mode default duration: slider with snap presets (15min to 2hr range), tooltip on drag only — consistent with time estimate slider
- Energy-aware filtering: toggle with explanatory subtitle describing what it does
- Defaults apply to new tasks only — existing tasks unchanged

### Settings Density & Grouping
- Card-style rows for each setting (subtle background and padding)
- Spacious feel — generous padding between settings
- Subtitles where needed (mix approach: obvious settings label-only, less obvious get subtitles)
- Toggle controls on the right side of the row — row itself is not tappable
- Scrollable content area within each tab

### Agent's Discretion
- Exact max-width value for settings content area
- Sync directory change flow (Change button vs disable/re-enable)
- Exact animation duration/easing for tab transitions
- Specific card styling (shadow depth, border radius, background color)
- Typography sizing for labels, subtitles, section headers
- Categorization of any remaining settings not explicitly discussed

</decisions>

<specifics>
## Specific Ideas

- Tab order intentionally puts Workflow first (most task-relevant category), About last
- Sliders for time-based settings should feel consistent — same range (15min–2hr), same snap behavior, same tooltip-on-drag pattern
- Grace days uses segmented control because only 3 values — clean and immediate
- "None" option for task defaults is important — users shouldn't be forced into pre-filling energy/time
- Sync history gives transparency without overwhelming — shows recent activity inline

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 14-settings-consolidation*
*Context gathered: 2026-03-08*
