# Phase 13: Focus Mode - Context

**Gathered:** 2026-03-08
**Status:** Ready for planning

<domain>
## Phase Boundary

Users can start a timed focus session and the app surfaces the right task for right now — combining a countdown timer with GTD-aware task suggestions based on energy, time, and context. Sessions are ephemeral (not persisted). Session history is deferred to v2.0.

</domain>

<decisions>
## Implementation Decisions

### Timer Presentation & Controls
- Timer is subtle/secondary — small ring or linear bar in the top bar/header area, focus is on the task content
- When paused: timer dims and gently pulses to indicate paused state, task content stays visible
- When time reaches 0:00: gentle visual transition, no jarring interruption — timer smoothly switches to count-up overtime mode
- Overtime: timer shows "+1:23" format with an "overtime" label, same color scheme — user works as long as they want
- "Did you finish?" prompt appears only when user clicks "End session", not at 0:00
- System notification when time reaches 0:00 if app is in background, visual transition if in foreground
- Pause/resume is a single toggle button (play/pause icon switch)
- "End session" button always visible alongside timer controls
- Extend timer mid-session: two buttons "+5m" and "+15m" — works both before 0:00 (adds time) and during overtime (resets to countdown from added amount)
- Duration presets: 15m, 25m, 45m, 1h, 2h — custom via slider with 5-minute snaps, range 5min to 3h
- Default duration always 25m (does not remember last used)
- Window title shows remaining countdown time so it's visible in taskbar when minimized
- Wake lock: keep screen awake during active focus session

### Task Suggestion Flow
- Top pick + short list: app recommends #1 task, shows 3 alternatives below — user confirms or picks another
- Energy level asked at session start with smart default (pre-selected from time-of-day heuristic or last session), user can change
- Each suggestion has a "Not now" / skip button that cycles to the next suggestion
- Suggestion reasons shown: brief tag/label on each task explaining why it's suggested (e.g., "matches energy", "due soon", "fits remaining time")
- On task completion mid-session: brief celebration animation + stats ("Completed in 12 minutes"), then auto-suggest next best task
- No matching tasks fallback: drop filters and show all incomplete tasks, let user pick
- Skip-all fallback: same behavior — show all tasks
- Suggestions dynamically re-filter as time remaining decreases (tasks with estimates > remaining time drop off)
- Two entry points: "Start Focus Session" (gets suggestion flow) OR "Focus on this" from a specific task
- "Focus on this" entry: auto-sets duration from task's time estimate, uses task's energy level if set (otherwise asks)
- "Focus on this" appears as hover-reveal icon on task rows + context menu item

### Single-Task View Layout
- Full screen takeover — focus mode replaces the main content area entirely
- Task context included: task title, subtask checklist, notes/description, project name, priority badge
- Sidebar collapsed but accessible — hidden by default, can be toggled open if needed
- Distinct visual feel: slightly darker/calmer background, reduced visual noise to signal "focus mode"
- Task swapping: user can swap to a different task freely mid-session, timer keeps running
- Task swap picker shows filtered suggestions (same energy + time-aware filtering)
- Inline notes: collapsible area below subtasks for editing the task's existing notes/description directly
- Session progress tracker: small counter showing tasks completed this session (e.g., "Task 2 of 3")
- "Focus on this" button on task rows: hover-reveal icon in normal task list
- Keyboard shortcuts deferred to Phase 15 (UX Polish)

### Session Lifecycle
- Start flow: step-by-step wizard — Duration → Energy → Suggestions → Go
- Wizard supports back button to revise previous choices
- "Focus on this" entry bypasses wizard (auto-sets duration + energy from task)
- Finish prompt (on "End session"): three options — Complete / Not yet / Partially
  - Complete: marks task done
  - Not yet: leaves task as-is
  - Partially: leaves task as-is (subtasks already checked off during session)
- Only the current/last task gets the finish prompt — previous tasks were handled when user moved on
- Summary screen: rich summary — total time, tasks completed, tasks worked on, time per task, subtasks checked off, estimated vs actual time comparison
- Summary always shown (no skip/dismiss) when ending normally
- Summary has two buttons: "New Session" and "Back to Tasks"
- Navigation away during session: confirmation prompt ("You have an active focus session. End it?")
- If confirmed navigation away: session ends silently (no summary shown)
- Main entry point: FAB / action button in the toolbar area (not sidebar)

### Agent's Discretion
- Subtask check-off animation/feedback style in focus view
- Exact spacing, typography, and color values for the distinct focus theme
- Loading/transition animations between wizard steps
- Exact celebration animation on task completion
- Timer ring vs linear bar implementation choice
- Progress tracker visual design

</decisions>

<specifics>
## Specific Ideas

- Timer uses absolute `endTime` DateTime (not Timer.periodic countdown) to avoid drift when desktop windows are unfocused/minimized — Timer.periodic only triggers UI refresh
- NEVER auto-complete tasks when timer ends — always prompt user
- Circular timer UI via CustomPainter (~50 lines) — no external dependency needed
- Task suggestion reuses Phase 11 filter logic (energy + time + context), adds Eisenhower sort
- Focus sessions are ephemeral (Riverpod only, not persisted)
- Stale time estimates on recurring tasks: keep static + manually editable; show actual elapsed in summary

</specifics>

<deferred>
## Deferred Ideas

- Keyboard shortcuts for focus mode — Phase 15 (UX Polish)
- Session history / persistence — v2.0
- Focus session statistics over time (streak tracking, total focus hours) — future phase

</deferred>

---

*Phase: 13-focus-mode*
*Context gathered: 2026-03-08*
