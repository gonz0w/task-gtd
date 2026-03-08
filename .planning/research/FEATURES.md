# Feature Landscape: v1.2 Daily Driver

**Domain:** GTD desktop task manager — energy levels, time estimates, habit tracking, focus mode, comprehensive settings, UX polish
**Researched:** 2026-03-08
**Existing codebase context:** Flutter desktop app with Drift/CRDT database, Riverpod state, freezed models, warm amber theme

---

## Table Stakes

Features users expect when an app claims to have these capabilities. Missing = feature feels half-baked.

### Energy Levels

| Feature | Why Expected | Complexity | Dependencies | Notes |
|---------|-------------|------------|--------------|-------|
| Three-level energy model (High/Medium/Low) | David Allen's GTD explicitly recommends matching tasks to energy. Industry standard is 3 levels (Todoist labels, OmniFocus tags, Amazing Marvin). More than 3 creates decision fatigue. | Low | Tasks table (new column) | Store as enum string: `high`, `medium`, `low`, `null`. Null = unset (don't force classification). |
| Energy filter in context views | Core GTD principle: "When you're tired, filter to low-energy tasks." Filtering is the whole point of tracking energy. Without it, the metadata is dead weight. | Medium | Energy column + ContextViewPage + engage providers | Add energy chip filter row at top of context views (alongside existing Eisenhower sort). |
| Energy indicator on task row | Users need to see energy level at a glance without opening detail panel. Todoist and Things 3 show label/tag badges inline. | Low | TaskRow widget | Small icon or colored dot in trailing section. Keep subtle — don't compete with Eisenhower icon. |
| Energy picker in task detail panel | Must be editable from the detail panel alongside due date, priority, etc. | Low | TaskDetailPanel | Segmented button or chip selector: High ⚡ / Medium 🔸 / Low 🔹 / None |
| Energy field in clarify/organize flow | When organizing a task, energy level should be settable. Not required (can be null), but available. | Low | Clarify flow | Optional field in the organize step, not blocking. |

### Time Estimates

| Feature | Why Expected | Complexity | Dependencies | Notes |
|---------|-------------|------------|--------------|-------|
| Duration estimate on tasks | Every major GTD app supports this (OmniFocus, Things 3, Todoist, Amazing Marvin). Essential for focus mode and planning. | Low | Tasks table (new column) | Store as integer minutes. Null = unestimated. Display as human-readable ("15m", "1h", "2h 30m"). |
| Time estimate display on task row | Users scan lists to find tasks that fit available time. Must be visible without opening detail. | Low | TaskRow widget | Small text badge in trailing area: "15m", "1h". |
| Time estimate picker in detail panel | Standard duration input. Quick presets + custom entry. | Low | TaskDetailPanel | Preset chips (5m, 15m, 30m, 1h, 2h) + custom input. Not a full time picker — just minutes. |
| Filter by available time | "I have 30 minutes, show me tasks ≤ 30 min." GTD explicitly recommends this filter. | Medium | Engage providers, context view | Dropdown or slider: "Show tasks up to: 15m / 30m / 1h / 2h / Any". Filters on `estimatedMinutes <= threshold`. |
| Time estimate in task creation | Should be settable during inline add and task creation form. | Low | InlineAddTask, TaskCreationForm | Optional field, not required. |

### Habit Tracking

| Feature | Why Expected | Complexity | Dependencies | Notes |
|---------|-------------|------------|--------------|-------|
| Habits as a distinct concept (not just recurring tasks) | Users need to differentiate "take medication daily" (habit) from "submit report weekly" (recurring task). Habits have completion-based semantics (did you do it today?), not due-date semantics. | Medium | New domain model or flag on tasks | Habit = recurring task with `isHabit: true`. Gets special tracking/display. Uses existing RRULE engine for scheduling. |
| Streak tracking (current + best) | Duolingo, Streaks app, Habitica — streaks are the core motivation mechanic. Not having them makes habit tracking feel like a checkbox list. | Medium | New habits table or habit_completions table | Track completions per day. Calculate current streak (consecutive days completed) and best streak (longest ever). |
| Streak display per habit | Visual indicator of current streak count. | Low | Habit list UI | "🔥 14 days" next to habit name. Simple counter. |
| Habit completion for today | One-tap "done for today" that doesn't delete or reschedule — just marks today as complete. | Medium | Habit completion logic | Different from task completion. Task completion = done forever. Habit completion = done today, resets tomorrow. |
| Habit list view | Dedicated view or section showing all habits with today's status. | Medium | New page or section in engage | Grid or list: habit name, today's status (done/not done), current streak. |
| Grace periods / streak forgiveness | Research is clear: brittle streaks (1 miss = reset) cause abandonment. Users expect some forgiveness. Smashing Magazine (2026), Mind the Product, and behavioral science research all recommend this. | Medium | Streak calculation logic | Allow 1 missed day without breaking streak. Show "streak saved" indicator. Can be a setting (0, 1, or 2 grace days). |

### Focus Mode (Time-boxed)

| Feature | Why Expected | Complexity | Dependencies | Notes |
|---------|-------------|------------|--------------|-------|
| Duration picker to start a focus session | User says "I have 45 minutes." App shows matching tasks. Pomodoro (25min), Flowmodoro (custom), and timeboxing apps all start with duration selection. | Low | New focus mode feature | Preset buttons (15m, 25m, 45m, 1h, 2h) + custom. |
| Task suggestions based on time + energy | "You have 45 minutes and medium energy" → show tasks that fit. This is the core value proposition. Without filtering, focus mode is just a timer. | High | Energy levels + time estimates + engage providers | Query: `estimatedMinutes <= remainingMinutes AND (energyLevel == null OR energyLevel <= currentEnergy)`. Sort by Eisenhower priority. |
| Countdown timer | Visual countdown of remaining time in the session. Every focus/pomodoro app has this. | Medium | Timer logic + UI | Large countdown display. Pause/resume. Optional tick sound or visual pulse. Notification when time expires. |
| Session completion summary | "You completed 3 tasks in 45 minutes." Provides closure and accomplishment feedback. | Low | Session tracking | Simple dialog/card at timer end. No persistent history needed for table stakes. |
| Single-task focus view | Once a task is selected, show it prominently with the timer. Remove distracting list UI. | Medium | Focus mode UI | Focused view: task title, notes preview, subtask checklist, timer. "Done" and "Skip" buttons. |

### Comprehensive Settings

| Feature | Why Expected | Complexity | Dependencies | Notes |
|---------|-------------|------------|--------------|-------|
| Categorized settings with sidebar navigation | Current settings page is a flat list with 3 sections. As settings grow (sync, defaults, habits, focus), need category sidebar like Zed, Firefox, VS Code. | Medium | Settings page rewrite | Left sidebar: Appearance, Workflow, Sync, About. Right content area per category. |
| Sync enable/disable toggle | Deferred from v1.0 Phase 4. Users need to turn sync on/off without editing config files. | Medium | Sync orchestrator, settings repository | Toggle + directory picker. Show sync status (last sync time, path). |
| Default energy level setting | "My default for new tasks is Low" — avoids having to set energy on every task. | Low | Settings model | Dropdown: None / Low / Medium / High. |
| Default time estimate setting | "My default estimate is 30 minutes." | Low | Settings model | Dropdown or input: None / 15m / 30m / 1h / custom. |
| Habit grace days setting | How many missed days before streak resets. | Low | Settings model | Dropdown: 0, 1, 2 days. Default: 1. |
| Focus mode defaults | Default duration, whether to auto-filter by energy. | Low | Settings model | Duration preset + toggle for energy-aware filtering. |
| Review day preference | Already exists. Keep in new settings layout. | Low | Already built | Move to "Workflow" category. |
| Theme and density | Already exists. Keep in new settings layout. | Low | Already built | Move to "Appearance" category. |
| Notification/reminder settings | Already exists. Keep in new settings layout. | Low | Already built | Move to "Workflow" or "Notifications" category. |

### UX Polish

| Feature | Why Expected | Complexity | Dependencies | Notes |
|---------|-------------|------------|--------------|-------|
| Inline task title editing | Double-click or Enter on a task row to edit title in-place without opening detail panel. Standard in Todoist, Things 3, TickTick. | Medium | TaskRow widget modification | Replace Text widget with TextField on activation. Save on blur/Enter. Escape to cancel. |
| Expanded right-click context menu | Current menu has: Edit, Move to, Delete. Users expect: Complete, Set Priority, Set Energy, Set Due Date, Duplicate, and Move to. | Medium | TaskRow context menu | Add missing actions. Group logically with dividers. |
| Batch/multi-select operations | Select multiple tasks (Shift+click range, Cmd/Ctrl+click individual). Apply actions to all. Standard in Akiflow, Amazing Marvin, OmniFocus. | High | Task list widget, new selection state | Selection bar appears at top with action buttons: Complete, Set Priority, Set Energy, Move to, Delete. Keyboard: Cmd/Ctrl+A for select all. |
| Keyboard shortcut discoverability | Shortcuts exist but users can't discover them. Need a shortcuts reference. | Low | New overlay/dialog | "?" key opens shortcuts cheat sheet overlay. Standard pattern. |

---

## Differentiators

Features that set the app apart from competitors. Not universally expected, but valued.

| Feature | Value Proposition | Complexity | Dependencies | Notes |
|---------|------------------|------------|--------------|-------|
| **GTD-native energy × time × context filtering** | No major GTD app combines all three GTD filters (context, energy, time available) in a single view. OmniFocus has contexts, Todoist has labels, but none provide a unified "What can I do right now?" filter bar. This is the app's existing context+Eisenhower innovation extended. | Medium | Energy levels, time estimates, context views | Combined filter bar: Context (sidebar) → Energy (chips) → Time (dropdown) → Sorted by Eisenhower. This is GTD done right. |
| **Focus mode with GTD-aware task surfacing** | Most focus apps are standalone timers. Most task apps don't have focus mode. Combining them with GTD context/energy/time filtering means the app picks the right task for right now. Unique value: "Start focus, tell me your energy — here's what to work on." | High | Focus mode + energy + time + context integration | Key differentiator vs Pomodoro apps (which don't know your tasks) and task apps (which don't have timers). |
| **Habit streaks with compassionate design** | Most habit trackers use punitive streak mechanics (1 miss = reset). Grace periods + "streak saved" feedback is behavioral-science-backed (BJ Fogg's Tiny Habits, Smashing Magazine 2026 research). Aligns with GTD's stress-free philosophy. | Low | Grace period logic | "You missed yesterday but your streak is safe" message. Warm, forgiving, aligned with app's friendly aesthetic. |
| **Inline Eisenhower cycling** | Already built — one-tap quadrant cycling on task row is uncommon. Most apps require opening a detail view to change priority. Keep and extend. | — | Already built | Already a differentiator. |
| **Focus session history with energy correlation** | Track which energy levels correlate with task completion speed. "You're most productive on high-energy mornings." | High | Session tracking, analytics | v1.3 candidate. Too complex for v1.2 MVP but worth noting. |
| **Smart task suggestions in focus mode** | Beyond filtering, actively recommend: "Based on your energy and time, try this task next." Sort by Eisenhower priority within matching tasks. | Medium | Focus mode filtering | Natural extension of the filter — just present the top result prominently. |
| **Visual streak heatmap** | GitHub-style contribution grid for habits. Shows patterns over weeks/months. | Medium | Habit completion history | Grid of colored squares. More motivating than a number. Could be in habit detail or review dashboard. |

---

## Anti-Features

Features to explicitly NOT build. Adding these would harm the product.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| **Gamification beyond streaks** | Points, levels, badges, XP — these create anxiety and external motivation that conflicts with GTD's intrinsic "stress-free productivity" philosophy. Habitica is the poster child for gamification overload. | Keep streaks as the sole gamification element. Streaks are behavioral reinforcement, not a game. No leaderboards, no points. |
| **Pomodoro-locked intervals** | Forcing 25-minute intervals is restrictive. Many tasks don't fit 25 minutes. Pomodoro is one technique, not the only one. | Offer flexible duration (any length). Users can self-impose 25-min if they want, but the app shouldn't enforce it. |
| **Ambient sounds / white noise** | Feature creep. Desktop users have Spotify, system audio, etc. Building an audio player is wasted effort. | Out of scope. Users manage their own audio environment. |
| **App/website blocking** | Requires OS-level permissions, platform-specific native code, maintenance burden. Separate apps (Cold Turkey, Freedom) do this better. | Out of scope. Focus mode is about task surfacing, not distraction blocking. |
| **Social features / shared habits** | This is a personal productivity tool. Social accountability adds complexity, privacy concerns, and server requirements (violates local-first constraint). | Keep everything local. No sharing, no accounts, no social pressure. |
| **Overly granular time estimates** | Allowing minute-level precision (37 minutes) creates false precision. Tasks take as long as they take. | Use rounded presets: 5m, 15m, 30m, 45m, 1h, 1.5h, 2h, 3h, 4h+. Custom input rounds to nearest 5 minutes. |
| **Energy as 5+ levels or custom labels** | More granularity = more decisions per task = slower organizing. Three levels (High/Medium/Low) map to GTD's natural rhythms. | Stick with 3 levels. If users want finer grain, they can use tags (already exists). |
| **Habit categories / habit groups** | Over-structuring habits. Users typically track 3-7 habits. Categories add management overhead without value. | Flat habit list. Sort by name or custom order. No categories needed at this scale. |
| **AI-powered focus recommendations** | Tempting but deferred to v2.0 per PROJECT.md. Don't build AI features in v1.2 even if the focus mode architecture could support it. | Simple algorithmic sorting (Eisenhower priority within energy/time filters). AI layer adds on top later. |
| **Detailed time tracking / timesheets** | Focus mode tracks session duration, not per-task time. Detailed time tracking is a different product category (Toggl, Clockify). | Track session starts/completions for basic analytics. Don't build timesheet features. |

---

## Feature Dependencies

```
Energy Levels (column) ─────────┐
                                ├──→ Energy Filter in Context Views
                                ├──→ Focus Mode Task Suggestions
                                └──→ Energy Indicator on Task Row

Time Estimates (column) ────────┐
                                ├──→ Time Filter in Context Views
                                ├──→ Focus Mode Task Suggestions
                                └──→ Time Estimate Display on Task Row

Tasks Table Migration ──────────┤
  (adds energy_level,           │
   estimated_minutes columns)   │
                                ├──→ All energy/time features above
                                └──→ Task Model + DAO updates

Existing Recurring Tasks ───────┐
  (RRULE engine)                │
                                └──→ Habits (isHabit flag + completion tracking)

Habit Completions Table ────────┐
  (new table)                   │
                                ├──→ Streak Calculation
                                ├──→ Habit List View
                                └──→ Grace Period Logic

Streak Calculation ─────────────┤
                                ├──→ Streak Display
                                └──→ Review Dashboard Integration

Energy Filter + Time Filter ────┤
                                └──→ Focus Mode (requires both for smart suggestions)

Focus Mode Timer ───────────────┤
                                ├──→ Session Summary
                                └──→ Focus Session History (v1.3 candidate)

Settings Page Rewrite ──────────┤
  (categorized layout)          │
                                ├──→ Sync Toggle UI
                                ├──→ Default Energy/Time Settings
                                ├──→ Habit Grace Days Setting
                                └──→ Focus Mode Defaults

Inline Editing ─────────────────┤ (independent)
Batch Operations ───────────────┤ (independent, but pairs well with inline editing)
Right-Click Menu Expansion ─────┤ (independent)
Keyboard Shortcuts Overlay ─────┤ (independent)
```

---

## MVP Recommendation

### Phase 1: Data Foundation + Energy/Time (highest priority, unblocks everything)

1. **Tasks table migration** — Add `energy_level` and `estimated_minutes` columns
2. **Task model + DAO updates** — Extend TaskModel, TaskDao, TaskRepository with new fields
3. **Energy picker in detail panel** — Three-segment selector (High/Medium/Low)
4. **Time estimate picker in detail panel** — Preset chips + custom input
5. **Energy + time indicators on task row** — Subtle inline display
6. **Energy + time in task creation/clarify** — Optional fields in existing flows

**Rationale:** Energy and time data must exist before filtering or focus mode can use them. Getting users to start annotating tasks immediately means data is available when focus mode ships.

### Phase 2: Filtering + Context View Enhancement

1. **Energy filter in context views** — Chip filter bar
2. **Time filter in context views** — "Available time" dropdown
3. **Combined GTD filter bar** — Context (sidebar) × Energy (chips) × Time (dropdown) × Eisenhower (sort)

**Rationale:** This is the core GTD value proposition extension. Once tasks have energy/time data, filtering is the feature that makes that data useful.

### Phase 3: Habits

1. **Habit model** — `isHabit` flag on tasks, or separate habits domain
2. **Habit completions table** — Track daily completions
3. **Streak calculation** — Current + best streak with grace period logic
4. **Habit list view** — Dedicated section showing today's habits
5. **Habit settings** — Grace days configuration

**Rationale:** Habits are self-contained. Don't depend on energy/time (though habits can have them). Can be built in parallel with focus mode if team capacity allows.

### Phase 4: Focus Mode

1. **Focus mode entry** — Duration picker + energy level selector
2. **Task suggestion engine** — Query tasks matching time + energy + context
3. **Focus timer** — Countdown with pause/resume
4. **Single-task focus view** — Prominent task display with timer
5. **Session summary** — Completion feedback

**Rationale:** Depends on energy + time data (Phase 1) and ideally filtering logic (Phase 2). The killer feature, but needs foundation first.

### Phase 5: Settings Consolidation

1. **Settings page rewrite** — Categorized layout with sidebar navigation
2. **Sync toggle** — Enable/disable with directory picker
3. **Default values** — Default energy, time estimate, habit grace days
4. **Focus mode defaults** — Duration, energy-aware filtering toggle
5. **Migrate existing settings** — Theme, density, review day, notifications → new layout

**Rationale:** Settings consolidation can happen anytime but is cleanest after all features exist, so all settings categories are known.

### Phase 6: UX Polish

1. **Inline task editing** — Double-click to edit title in-place
2. **Expanded right-click menu** — Complete, Priority, Energy, Due Date, Duplicate
3. **Batch operations** — Multi-select with action bar
4. **Keyboard shortcuts overlay** — "?" key reference sheet
5. **Visual consistency pass** — Align remaining rough views with warm amber theme

**Rationale:** Polish is highest-impact when applied to a feature-complete app. Batch operations and inline editing are independent — can be pulled earlier if desired.

### Defer to v1.3+

- Focus session history / analytics
- Energy correlation insights ("you're most productive at high energy")
- Visual streak heatmap (GitHub-style contribution grid)
- AI-powered focus recommendations (v2.0 per PROJECT.md)

---

## Implementation Notes for Existing Codebase

### Task Model Extension

Current `TaskModel` (freezed) needs two new fields:
```dart
/// Energy level: 'high', 'medium', 'low', or null (unset)
String? energyLevel,

/// Estimated duration in minutes, null = unestimated
int? estimatedMinutes,
```

Current `Tasks` table (Drift with CrdtColumns) needs:
```dart
/// Energy level: high, medium, low. Nullable = unset.
TextColumn get energyLevel => text().nullable()();

/// Estimated duration in minutes. Nullable = unestimated.
IntColumn get estimatedMinutes => integer().nullable()();
```

### Habit Data Model Options

**Option A: Flag on tasks (recommended)**
- Add `isHabit` boolean to Tasks table
- Add `HabitCompletions` table: `id`, `taskId`, `completedDate`, CRDT columns
- Habits are recurring tasks with special completion semantics
- Reuses existing RRULE engine, TaskRow widget, context assignment
- Simplest migration, least code duplication

**Option B: Separate habits table**
- New `Habits` table with its own fields
- More separation but duplicates scheduling logic
- Harder to share UI components with tasks
- Only choose if habit behavior diverges significantly from tasks

**Recommendation:** Option A. Habits are tasks with `isHabit: true` and a daily recurrence rule. Completion logic differs (marks today complete, doesn't archive) but everything else reuses task infrastructure.

### Settings Architecture

Current settings use a key-value store (`SettingsKeys` class + `settings_table`). This pattern scales well — just add new keys for:
- `default_energy_level` → `'low'` | `'medium'` | `'high'` | `null`
- `default_estimated_minutes` → `30` | `null`
- `habit_grace_days` → `1`
- `focus_default_minutes` → `25`
- `focus_energy_aware` → `true`
- `sync_enabled` → `false`
- `sync_directory` → path string

The settings UI needs restructuring (flat ListView → categorized sidebar layout) but the data layer is fine.

### Task Row Density Concern

The task row trailing section already shows: Eisenhower icon, recurrence badge, subtask count, due date. Adding energy + time estimate risks visual overload.

**Recommendation:** Use a compact visual language:
- Energy: Tiny colored dot (green = high, amber = medium, blue = low) — 8px, no text
- Time estimate: Small text "15m" in muted color — same style as subtask count
- Position: Energy dot → Time estimate → [existing badges] → Due date
- Only show when set (null = no indicator = no clutter)

### Focus Mode Architecture

Focus mode is a new feature area (`lib/features/focus/`). Key components:
- `FocusSession` model: duration, energyLevel, contextId, startedAt, tasks
- `FocusProvider` (Riverpod): manages timer state, task suggestions
- `FocusEntryPage`: duration/energy picker, shows matching task count
- `FocusSessionPage`: countdown timer + current task + task list
- `FocusSummaryDialog`: completion stats

Timer should use `dart:async` `Timer.periodic` with 1-second ticks. Store start time + duration, calculate remaining. Handles app backgrounding gracefully (recalculate on resume from `DateTime.now() - startTime`).

---

## Confidence Assessment

| Feature Area | Confidence | Reasoning |
|-------------|------------|-----------|
| Energy Levels | HIGH | GTD explicitly defines this filter dimension. Implementation is straightforward (enum column + filter query). Industry consensus on 3 levels. |
| Time Estimates | HIGH | Standard feature across all major task apps. Simple integer column + filter. Well-understood UX patterns. |
| Habit Tracking | HIGH | Streak mechanics well-researched (Smashing Magazine 2026, Mind the Product, behavioral science). Grace periods are industry best practice. isHabit flag reuses existing infrastructure cleanly. |
| Focus Mode | MEDIUM | Timer implementation is straightforward but the task suggestion UX needs iteration. No major GTD app does this well — it's differentiating because it's novel, which means less prior art for UX patterns. |
| Settings | HIGH | Settings patterns are well-established (Zed blog 2025, Firefox Acorn design system, GitLab Pajamas). Categorized sidebar is standard. |
| UX Polish | HIGH | Inline editing, context menus, batch operations are standard patterns with extensive prior art (Todoist, Akiflow, Amazing Marvin, OmniFocus). |
| Batch Operations | MEDIUM | Implementation complexity is high (selection state management, multi-action application, undo for batch). UX pattern is clear but Flutter desktop implementation needs care. |

---

## Sources

- Todoist labels/filters documentation — https://www.todoist.com/inspiration/todoist-labels-filters
- Things 3 tags documentation — https://culturedcode.com/things/support/articles/2803581/
- OmniFocus 4 feature overview — https://omnigroup.com/omnifocus
- Smashing Magazine: "Designing A Streak System: The UX And Psychology Of Streaks" (Feb 2026) — https://www.smashingmagazine.com/2026/02/designing-streak-system-ux-psychology/
- Mind the Product: "Designing streaks for long-term user growth" (Aug 2024) — https://www.mindtheproduct.com/designing-streaks-for-long-term-user-growth
- Trophy: "Designing Streaks for Long-Term User Growth" (Oct 2025) — https://trophy.so/blog/designing-streaks-for-long-term-user-growth
- Zed: "How We Rebuilt Settings in Zed" (Dec 2025) — https://zed.dev/blog/settings-ui
- Firefox Acorn Design System: Desktop Browser Settings — https://acorn.firefox.com/latest/patterns/desktop-browser-settings-txAMsYCR
- GitLab Pajamas: Settings Management — https://design.gitlab.com/patterns/settings-management/
- Salt Design System: Preferences Dialog — https://saltdesignsystem.com/salt/patterns/preferences-dialog
- Akiflow bulk edit docs — https://product.akiflow.com/en/help/articles/0923357-how-to-bulk-edit-tasks
- Amazing Marvin bulk editing docs — https://help.amazingmarvin.com/en/articles/1953653-bulk-editing-tasks
- Super Productivity (open source GTD) — https://super-productivity.com/
- Focus To-Do (Pomodoro + tasks) — https://spark.mwm.ai/us/apps/focus-to-do-focus-timer-tasks/966057213
- Context Menu UX Design (Hagan Rivers) — https://medium.com/@hagan.rivers/context-menu-ux-design-75e3093eb127
- Asian Efficiency: Best GTD Apps 2026 — https://www.asianefficiency.com/technology/best-gtd-apps/
- malife: "How to Recharge Energy with GTD Principles" — https://malife.app/blog/recharge-energy-gtd-principles
- BJ Fogg's Behavior Model: Motivation × Ability × Prompt (referenced in multiple streak design articles)
- David Allen's "Getting Things Done" — canonical source for energy/time/context filtering framework
