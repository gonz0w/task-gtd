# Roadmap: TaskGTD

## Overview

TaskGTD delivers a complete GTD desktop task manager across three milestones. v1.0 (Phases 1–5) shipped the full GTD pipeline, Context + Eisenhower hybrid views, CRDT sync, and platform polish. v1.1 (Phases 6–9) added GTD's Reflect stage with guided weekly review and elevated visual quality with warm styling and transitions. v1.2 (Phases 10–15) makes the app a daily driver — energy levels, time estimates, habit tracking, focus mode, consolidated settings, and UX polish so it feels complete enough to use as a primary task manager.

## Milestones

- ✅ **v1.0 Foundation + Full GTD Pipeline** — Phases 1–5 (shipped 2026-03-07)
- ✅ **v1.1 Weekly Review + Visual Polish** — Phases 6–9 (shipped 2026-03-08)
- 🚧 **v1.2 Daily Driver** — Phases 10–15 (in progress)

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

### v1.0 — Foundation + Full GTD Pipeline (Complete)

- [x] **Phase 1: Foundation + Data Model** - Running Flutter app with CRDT-ready SQLite schema, task CRUD, and navigation shell on Linux and macOS
- [x] **Phase 2: GTD Pipeline** - Complete capture → clarify → organize workflow with projects, contexts, areas, and all task capabilities
- [x] **Phase 3: Context + Eisenhower Engage** - The differentiating hybrid view: context-filtered task lists ranked by Eisenhower quadrant
- [x] **Phase 4: Sync Infrastructure** - Two devices edit independently and converge via CRDT file-level sync without a backend server
- [ ] **Phase 5: Polish + Platform Hardening** - Search, theming, keyboard shortcuts, notifications, performance targets, and cross-platform QA

### v1.1 — Weekly Review + Visual Polish (Complete)

- [x] **Phase 6: Visual Foundation + Component Warmth** - Warm color palette, rounded corners, soft shadows, spacing grid, and typography consistency across all views (completed 2026-03-07)
- [x] **Phase 7: Transitions + Motion** - Page transitions, task completion animations, list stagger effects, celebration effects, and remaining visual consistency (completed 2026-03-07)
- [x] **Phase 8: Weekly Review Core** - Guided 5-step review wizard with keyboard navigation, quick capture, scheduling, and project health indicators (completed 2026-03-07)
- [x] **Phase 9: Review Dashboard + Enhancements** - Dashboard overview with system health metrics, review streak tracking, and post-review summary (completed 2026-03-08)

### v1.2 — Daily Driver (In Progress)

- [ ] **Phase 10: Data Foundation** - Energy levels and time estimates on tasks with schema migration, model updates, CRDT sync hardening, and task row badges
- [ ] **Phase 11: Energy & Time Filtering** - Filter tasks by energy level and available time in context views and Next Actions, with combined GTD triple filter
- [x] **Phase 12: Habit Tracking** - Habits as a distinct concept with daily completions, compassionate streak tracking, grace periods, and visual heatmap (completed 2026-03-08)
- [x] **Phase 13: Focus Mode** - Time-boxed focus sessions with countdown timer, energy-aware task suggestions, single-task view, and session summary (completed 2026-03-08)
- [x] **Phase 14: Settings Consolidation** - Categorized settings page with sync enable/disable UI and defaults for all new features (completed 2026-03-08)
- [x] **Phase 15: UX Polish** - Inline task editing, expanded right-click menus, batch multi-select operations, and keyboard shortcuts reference (completed 2026-03-09)

## Phase Details

<details>
<summary>✅ v1.0 Foundation + Full GTD Pipeline (Phases 1–5) — SHIPPED 2026-03-07</summary>

### Phase 1: Foundation + Data Model
**Goal**: A running Flutter desktop app with the complete database schema (CRDT-ready), basic task CRUD, list-based navigation shell, and verified launch on both Linux and macOS
**Depends on**: Nothing (first phase)
**Requirements**: TSK-01, TSK-02, TSK-03, TSK-05, TSK-06, DES-03, PLT-01, PLT-02
**Success Criteria** (what must be TRUE):
  1. App launches and renders a list-based navigation shell on both macOS and Linux
  2. User can create, read, update, and delete tasks with titles, notes, due dates, and defer dates
  3. Tasks support one level of subtasks (checklists within a task)
  4. Tasks display overdue highlighting when past due date
  5. SQLite database exists with all GTD entity tables and CRDT metadata columns (HLC timestamps, device IDs) from the first migration
**Plans**: 5 plans in 3 waves

Plans:
- [x] 01-01-PLAN.md — Flutter project scaffolding, Drift CRDT-ready database schema, warm theme
- [x] 01-02-PLAN.md — Navigation shell with full GTD sidebar (go_router StatefulShellRoute)
- [x] 01-03-PLAN.md — Task CRUD pipeline (DAO, repository, providers, list view, overdue styling)
- [x] 01-04-PLAN.md — Task detail panel, subtask system, markdown notes editor (flutter_quill)
- [x] 01-05-PLAN.md — Detailed creation form, completion animation, tests, cross-platform verification

#### Notes
- CRDT metadata columns (HLC timestamps, device IDs) MUST be present from the first migration — retrofitting is effectively a rewrite (CP-1)
- Separate DB files from day one: tasks.db, settings.db (TD-1)
- Use NativeDatabase.createInBackground + WAL mode to avoid SQLite locking UI (PT-1)
- Smoke-test Flutter launch on 3+ Linux distros before proceeding (CP-2)
- List-based UI only — this is a constraint, not a phase goal, but the nav shell must enforce it from the start (DES-03)
- Markdown notes support in task descriptions (TSK-06)

### Phase 2: GTD Pipeline
**Goal**: A complete, working GTD workflow — capture tasks in under 3 seconds, clarify through the GTD decision tree, organize into projects/contexts/areas with all task features — without any AI or Eisenhower ranking
**Depends on**: Phase 1
**Requirements**: CAP-01, CAP-02, CAP-03, CAP-04, CLR-01, CLR-02, CLR-03, CLR-04, ORG-01, ORG-05, ORG-06, ORG-07, ORG-08, ORG-09, ORG-10, TSK-04, TSK-07, TSK-08
**Success Criteria** (what must be TRUE):
  1. User can capture a task in under 3 seconds via quick-add with natural language date parsing, invokable from anywhere in the app via global hotkey
  2. All new tasks land in the Inbox by default; user can process inbox items one at a time through the GTD decision tree (actionable? → next action / project / someday / reference / trash)
  3. User can assign context, project, tags, due date, and defer date during clarify — or skip clarify and manually move items (power user shortcut)
  4. Projects contain tasks, track completion progress, and surface their Next Action; Areas of Responsibility group projects
  5. Someday/Maybe and Waiting For are dedicated views; completed tasks move to a Logbook archive
**Plans**: 7 plans in 3 waves

Plans:
- [x] 02-01-PLAN.md — Schema migration + entity DAOs (Projects, Areas, Contexts, Tags tables + extended Tasks)
- [ ] 02-02-PLAN.md — Entity repositories, providers, dynamic sidebar tree, context/tag management pages
- [ ] 02-03-PLAN.md — Quick capture modal with NLP date parsing (chrono_dart) + global hotkey (hotkey_manager)
- [ ] 02-04-PLAN.md — Inbox clarify workflow (triage card, routing bar, power user bypass, Inbox Zero)
- [ ] 02-05-PLAN.md — Recurring tasks engine (rrule, fixed/after-completion, auto-create, subtask reset)
- [x] 02-06-PLAN.md — Logbook, Someday/Maybe, and Waiting For dedicated views
- [ ] 02-07-PLAN.md — Drag-and-drop reordering, project detail page with Next Action, area dashboard

#### Notes
- Zero-friction capture is non-negotiable — GTD apps die when users lose trust in the inbox (CP-3)
- The Clarify step must be explicit, not implicit — this is what separates a GTD app from a todo list (UX-4)
- Natural language date parsing: "tomorrow", "next Monday", "in 3 days", etc.
- Recurring tasks: "every Monday", "first of month", "every 2 weeks" (TSK-04)
- Drag-and-drop reordering within lists and between projects (TSK-08)
- Contexts are first-class entities here but Eisenhower assignment happens in Phase 3
- CLR-03 partially — context and project assignment here, Eisenhower quadrant assignment deferred to Phase 3

### Phase 3: Context + Eisenhower Engage
**Goal**: Users can filter tasks by context to see what's available, with Eisenhower quadrant ranking driving sort order within each context view — the core UX differentiator
**Depends on**: Phase 2
**Requirements**: ORG-02, ORG-03, ORG-04, ENG-01, ENG-02, ENG-03, ENG-04
**Success Criteria** (what must be TRUE):
  1. User can filter any task view by one or more contexts, showing only tasks available in their current situation
  2. Each task has an Eisenhower quadrant assignment; within context views, tasks sort by quadrant (Important+Urgent → Important → Urgent → Neither)
  3. User can see all Next Actions across all projects in a single unified view
  4. Deferred tasks are automatically hidden from all views until their start date arrives
**Plans**: 3/3 plans complete

Plans:
- [x] 03-01-PLAN.md — Eisenhower data layer + assignment UI (schema v4, enum, detail panel dropdown, task row inline icon)
- [x] 03-02-PLAN.md — Context view page + sidebar navigation (context-filtered task list, Eisenhower sort, count badges)
- [x] 03-03-PLAN.md — Next Actions unified view + deferred reveal (quadrant-grouped view, multi-context filter, "Became available today")

#### Notes
- This is what makes TaskGTD different from every competitor — ship it well
- Progressive disclosure: Eisenhower ranking appears as sort order in lists, NOT as a visible 2×2 matrix (UX-1 cognitive overload)
- Default quadrant assignment should be Q2 (Important, Not Urgent) to reduce decision fatigue
- Context narrows (what CAN you do), Eisenhower ranks (what SHOULD you do) — this is the core innovation
- CLR-03 Eisenhower quadrant assignment completes here (was partially in Phase 2)

### Phase 4: Sync Infrastructure
**Goal**: Two devices can edit tasks independently (including offline) and converge to a consistent state via file-level sync without any backend server
**Depends on**: Phase 3
**Requirements**: SYN-01, SYN-02, SYN-03
**Success Criteria** (what must be TRUE):
  1. App data syncs between devices via iCloud (macOS) or Syncthing (Linux) using file-level sync — no backend server or user accounts required
  2. Concurrent edits on different devices resolve automatically via CRDT-based conflict resolution
  3. A device that goes offline and edits tasks independently merges correctly when reconnected
**Plans**: 3 plans in 3 waves

Plans:
- [x] 04-01-PLAN.md — CRDT sync engine core (HLC service, node identity, changeset export/import/merge)
- [x] 04-02-PLAN.md — File sync transport + platform integration (sync directory, file I/O, watcher, orchestrator)
- [x] 04-03-PLAN.md — App integration, sync status UI, integration tests, human verification

#### Notes
- Sync is the hardest technical challenge — CRDT schema was baked in at Phase 1, this phase builds the sync engine
- iCloud is architecturally broken for app data (CP-1) — use file-per-device CRDT operation log pattern (Tonsky), never sync raw SQLite
- Each device writes to its own directory; file sync replicates; merge engine applies CRDT resolution
- Test with actual iCloud Drive before fully committing (iCloud sync flag from research)
- drift_crdt 2.2.x migration limitations — evaluate custom HLC columns on plain Drift as alternative
- Conflict resolution UI (ADV-04) is v2 — this phase handles auto-resolution only

### Phase 5: Polish + Platform Hardening
**Goal**: The app feels polished, professional, and reliable — warm Wunderlist-inspired design, comprehensive keyboard shortcuts, search, notifications, and verified performance on both platforms
**Depends on**: Phase 4
**Requirements**: SRC-01, SRC-02, DES-01, DES-02, DES-04, PLT-03, PLT-04, PLT-05, PLT-06
**Success Criteria** (what must be TRUE):
  1. User can search all tasks and notes by keyword with instant results and highlighted matched terms
  2. App has warm, friendly Wunderlist-inspired theming with dark mode and light mode switching
  3. Keyboard shortcuts exist for all core actions (capture, navigate, complete, move, search)
  4. App launches in under 2 seconds cold start and uses under 200MB memory at baseline
  5. OS-native notifications fire for due task reminders; multi-level undo (Ctrl+Z) works for all destructive actions
**Plans**: 4 plans in 3 waves

Plans:
- [x] 05-01-PLAN.md — Search infrastructure + persistent search bar with instant keyword results
- [x] 05-02-PLAN.md — Theming system (flex_color_scheme) + Settings page with light/dark toggle
- [x] 05-03-PLAN.md — Comprehensive keyboard shortcuts + multi-level undo system
- [ ] 05-04-PLAN.md — OS-native notifications, performance profiling, cross-platform QA checkpoint

#### Notes
- Polish comes last because it's applied to stable features
- Wunderlist-inspired: warm colors, friendly typography, approachable — not clinical or enterprise (DES-01)
- Linux multi-distro testing: Ubuntu, Fedora, Arch × X11/Wayland — budget 30%+ extra QA time (CP-2)
- Startup time optimization: profile cold start, lazy-load non-critical features (PT-4)
- flex_color_scheme for theming infrastructure
- Search is keyword-only in v1; semantic/vector search is v2 (SEM-01)

</details>

<details>
<summary>✅ v1.1 Weekly Review + Visual Polish (Phases 6–9) — SHIPPED 2026-03-08</summary>

### Phase 6: Visual Foundation + Component Warmth
**Goal**: Every view in the app uses a warm, consistent visual language — rounded corners, soft shadows, warm color palette, unified spacing grid, and consistent typography — replacing the current Material/clinical defaults
**Depends on**: Phase 5
**Requirements**: WRM-01, WRM-02, WRM-03, WRM-04, WRM-05, WRM-06, CON-01, CON-02
**Success Criteria** (what must be TRUE):
  1. User sees rounded corners on all cards (12-16px), buttons (8-12px), inputs (8px), and dialogs (16-20px) consistently across the entire app
  2. User sees warm off-white backgrounds in light mode and warm dark grays in dark mode — no pure white or pure black surfaces anywhere
  3. Shadows throughout the app are soft, warm, and low-opacity — no sharp Material elevation shadows remain
  4. All views use consistent spacing from a 4px grid (4, 8, 12, 16, 24, 32, 48) with no hardcoded spacing values, and typography follows a consistent scale with 3-4 font weights
  5. Buttons show hover color shift (not Material ripple), and input fields use background-fill style with smooth focus transitions (not Material outlined style)
**Plans**: 5/5 plans complete

Plans:
- [x] 06-01-PLAN.md — Theme infrastructure: ThemeExtension tokens, spacing constants, warm palette, typography scale
- [x] 06-02-PLAN.md — Component themes: buttons (no ripple, hover shift), inputs (filled, focus glow), cards/dialogs (warm shadows)
- [x] 06-03-PLAN.md — Density toggle: Comfortable/Compact setting in Settings page with persistence
- [x] 06-04-PLAN.md — Core view migration: sidebar, shell, task_row, task_detail_panel, task_list_page, subtask_list
- [x] 06-05-PLAN.md — Remaining view migration: clarify, engage, capture, search, projects, areas, tags, contexts, logbook + verification

### Phase 7: Transitions + Motion
**Goal**: Navigation between pages feels smooth and intentional, task completion is satisfying and celebratory, and list interactions have polished entrance/exit animations — all performing at 60fps on both Linux and macOS
**Depends on**: Phase 6
**Requirements**: MOT-01, MOT-02, MOT-03, MOT-04, MOT-05, CON-03, CON-04, CON-05
**Success Criteria** (what must be TRUE):
  1. User sees smooth animated page transitions — fade-through for lateral navigation and shared-axis for drill-down — at 250-300ms duration
  2. Completing a task plays a multi-stage animation: checkbox fill, text strikethrough sweep, and row fade-collapse — feeling satisfying, not abrupt
  3. List items animate on insert/remove with slide+fade effects, and stagger-animate on view transitions with 50-80ms cascading delays
  4. Reaching inbox zero or completing a weekly review triggers a visible celebration effect (confetti/particle burst)
  5. Empty views show friendly illustrated/icon-based empty states with encouraging copy, scroll physics are platform-appropriate (bouncing on macOS, clamping on Linux), and all interactive elements show visible warm keyboard focus indicators
**Plans**: 4/4 plans complete

Plans:
- [x] 07-01-PLAN.md — Page transition infrastructure (fade-through, shared-axis, dialog scale) + Phase 7 packages
- [x] 07-02-PLAN.md — List stagger entrance animations + animated item insert/remove
- [x] 07-03-PLAN.md — Consistent warm empty states + tiered celebration effects (glow, confetti)
- [x] 07-04-PLAN.md — Platform scroll physics, warm keyboard focus indicators, reduce-motion, human verification

### Phase 8: Weekly Review Core
**Goal**: Users can complete a full GTD weekly review through a guided wizard that walks through all 5 Reflect steps, navigable entirely by keyboard, with the ability to capture new tasks without leaving the flow
**Depends on**: Phase 7
**Requirements**: REV-01, REV-02, REV-03, REV-04, REV-08
**Success Criteria** (what must be TRUE):
  1. User can start a guided weekly review wizard that walks through 5 GTD Reflect steps in sequence (empty inbox → review next actions → review projects → review waiting for → review someday/maybe) with a visible progress indicator
  2. User can navigate the entire review wizard via keyboard — PgUp/PgDown between steps, Enter to mark complete, Escape to exit — without touching the mouse
  3. User can quick-capture a new task during any review step and return to the review without losing their place
  4. User can configure which day of the week to be reminded for review, and sees a badge/notification when review is due
  5. User can see project health indicators (has next action, stalled duration, recently active) in both the review wizard's project step and the regular project list view
**Plans**: 4/4 plans complete

Plans:
- [x] 08-01-PLAN.md — Review data layer: ReviewSessions table, DAO, repository, state machine providers, review day setting
- [x] 08-02-PLAN.md — Project health indicators + review aggregate providers, health badges on project detail page
- [x] 08-03-PLAN.md — Review wizard UI: 5-step PageView with step indicator, keyboard navigation, quick capture, live data
- [x] 08-04-PLAN.md — Route registration, sidebar integration with due badge, review day setting in Settings

### Phase 9: Review Dashboard + Enhancements
**Goal**: Users can see their GTD system health at a glance in a dashboard view, track their review consistency with a streak counter, and see a summary of what they accomplished during each review
**Depends on**: Phase 8
**Requirements**: REV-05, REV-06, REV-07
**Success Criteria** (what must be TRUE):
  1. User can view a dashboard overview showing system health at a glance — inbox count, stale projects, overdue items, and waiting-for age — without starting a full review
  2. User can see a review streak counter showing consecutive completed weekly reviews, encouraging the habit
  3. User sees a summary after completing a review showing actions taken during the review session — items processed, projects marked, tasks promoted/deferred
**Plans**: 2/2 plans complete

Plans:
- [x] 09-01-PLAN.md — Streak computation, duration getter, dashboard data providers
- [x] 09-02-PLAN.md — Dashboard page UI, route + sidebar integration, enhanced post-review completion view

</details>

### 🚧 v1.2 Daily Driver (In Progress)

**Milestone Goal:** Make the app viable for daily use — add the remaining GTD engage-time filters (energy, time), habit tracking with streaks, time-boxed focus mode, consolidated settings, and UX polish so it feels complete enough to use as a primary task manager.

### Phase 10: Data Foundation
**Goal**: Tasks carry energy level and time estimate metadata, the CRDT sync engine handles schema evolution safely across device versions, and users can see energy/time at a glance on task rows
**Depends on**: Phase 9
**Requirements**: ENR-01, ENR-02, ENR-04, TIM-01, TIM-02, TIM-04
**Success Criteria** (what must be TRUE):
  1. User can assign an energy level (High/Medium/Low) to any task via a segmented picker in the detail panel, and set it during the clarify/organize flow
  2. User can assign a time estimate to any task via preset chips (5m, 15m, 30m, 1h, 2h) or custom input, including during task creation
  3. User can see energy level indicators and time estimate badges on task rows at a glance without opening the detail panel
  4. A device on the previous schema version can sync with a device on the new schema version without data loss or sync failure (CRDT cross-version hardening)
**Plans**: 3/4 plans executed

Plans:
- [x] 10-01-PLAN.md — Schema v7 migration (energyLevel + estimatedMinutes), EnergyLevel enum, TaskModel, repository, provider mutations
- [x] 10-02-PLAN.md — CRDT ChangesetEngine cross-version hardening (PRAGMA table_info column filtering) + sync tests
- [x] 10-03-PLAN.md — Task row badges (energy bolt icon + time pill) + detail panel pickers (energy chips, time chips)
- [ ] 10-04-PLAN.md — Task creation form, clarify routing bar, quick capture + inline add NL tokens (!high, ~30m)

#### Notes
- Schema migration v7: add `energyLevel` TEXT NULL + `estimatedMinutes` INT NULL to tasks table — follow existing nullable column pattern
- CRITICAL (P1): ChangesetEngine must filter unknown columns via `PRAGMA table_info()` before any columns are added — older devices receiving newer schema changesets will fail otherwise
- CRITICAL (P2): Follow EXACT migration pattern from existing 5 successful migrations in `database.dart:64-97`
- Energy picker mirrors existing Eisenhower picker pattern in detail panel
- Time chips follow existing badge pattern in task row trailing section
- New columns MUST be nullable (drift_crdt pattern)
- Write cross-version sync round-trip test: v6 DB ↔ v7 DB

### Phase 11: Energy & Time Filtering
**Goal**: Users can filter tasks by energy level and available time in context views and Next Actions — completing GTD's canonical triple filter (context × energy × time) with Eisenhower sort
**Depends on**: Phase 10
**Requirements**: ENR-03, ENR-05, TIM-03
**Success Criteria** (what must be TRUE):
  1. User can filter context views and Next Actions by energy level to show only tasks matching their current energy (e.g., "show only low-energy tasks")
  2. User can filter tasks by available time to show only tasks that fit (e.g., "show tasks ≤ 30 minutes")
  3. User can combine energy + time + context filters in a unified filter bar — the GTD triple filter — with tasks sorted by Eisenhower priority within results
  4. Null energy/time values pass through all filters (tasks without metadata always show), and filtered views display "X of Y shown" with a one-click "Show all" reset
**Plans**: 4 plans in 4 waves

Plans:
- [x] 11-01-PLAN.md — Filter state layer + settings persistence (SettingsKeys, SettingsRepository, providers, engage filter notifiers, filtered task providers)
- [x] 11-02-PLAN.md — EngageFilterBar widget (energy chips, time slider, include-unset toggles, counter, reset, responsive collapse)
- [x] 11-03-PLAN.md — View integration (Context View + Next Actions wiring, filtered providers, stagger animation reset)
- [x] 11-04-PLAN.md — Filter animations + filtered empty state (cross-fade transitions, smart suggestions, Show All button)

#### Notes
- This IS the v1.2 value proposition — context × energy × time × Eisenhower sort is GTD done right; no major competitor does this
- Client-side filtering (not SQL) — task lists already loaded, ≤100 items, avoids DAO query explosion (2^N filter combos)
- Reuses existing engage provider pattern — add energy/time filter state alongside existing context/Eisenhower providers
- CAUTION (P7): Multi-filter intersection can create empty views — null energy = shows in ALL energy filters; show clear "filtered" indicator with reset

### Phase 12: Habit Tracking
**Goal**: Users can track daily habits with compassionate streak tracking, see completion patterns over time, and build consistency without punitive streak resets
**Depends on**: Phase 10 (schema migration coordination)
**Requirements**: HAB-01, HAB-02, HAB-03, HAB-04, HAB-05, HAB-06
**Success Criteria** (what must be TRUE):
  1. User can mark a recurring task as a habit, and habits appear in a dedicated habit list showing today's completion status and current streak
  2. User can complete a habit for today with a single tap — completion means "done today" not "done forever" — without affecting the recurring schedule
  3. User can see current and best streak counts per habit, with streaks computed from completion history and respecting configurable grace periods (0-2 missed days)
  4. User can view a visual streak heatmap (calendar-style grid) showing completion patterns over weeks/months per habit
**Plans**: 4/4 plans complete

Plans:
- [ ] 12-01-PLAN.md — Habit data layer: schema v8 migration, domain models, streak engine, repository, providers
- [ ] 12-02-PLAN.md — Habit list page with time-of-day grouping, creation dialog, sidebar/route integration
- [ ] 12-03-PLAN.md — Habit detail page with heatmap hero, stats cards, milestone badges
- [ ] 12-04-PLAN.md — Bidirectional task-habit completion bridge, dashboard widget, weekly review integration

#### Notes
- New feature module: `lib/features/habits/` (data/, domain/, presentation/)
- Schema migration v8: create `habits` + `habit_completions` tables with CrdtColumns
- CRITICAL (P3): Separate `habits` table with stable identity — `completeRecurringTask()` creates new UUIDv7 which destroys streak continuity
- CRITICAL (P10): New tables MUST be added to `ChangesetEngine._tableOrder` — forgetting = data never syncs
- Streaks MUST be computed from `habit_completions` history, NEVER stored as a column (stored counters drift with CRDT sync, undo, timezone changes)
- Grace periods: streak survives 1-2 missed days depending on user setting — compassionate design aligned with GTD stress-free philosophy
- Sync registration checklist: CrdtColumns mixin ✓, _tableOrder entry ✓, @DriftDatabase tables ✓, DAO ✓, migration ✓
- Habit frequency: 'daily' is the 90% case; 'weekdays' and 'weekly' need streak algorithm adaptation

### Phase 13: Focus Mode
**Goal**: Users can start a timed focus session and the app surfaces the right task for right now — combining a countdown timer with GTD-aware task suggestions based on energy, time, and context
**Depends on**: Phase 11 (filter logic), Phase 12 (not strictly required but all feature data should exist)
**Requirements**: FOC-01, FOC-02, FOC-03, FOC-04, FOC-05
**Success Criteria** (what must be TRUE):
  1. User can start a focus session by selecting a duration (15m, 25m, 45m, 1h, 2h, or custom) and sees a countdown timer with pause/resume controls
  2. Focus mode suggests tasks that fit the remaining time and match the user's current energy level, sorted by Eisenhower priority — the app tells you what to work on
  3. User can work in a single-task focused view showing only the current task with its subtask checklist and the running timer
  4. User sees a completion summary at the end of a focus session showing tasks completed and time spent
**Plans**: 4/4 plans complete

Plans:
- [ ] 13-01-PLAN.md — Domain models (FocusSessionState, FocusTaskRecord), task suggestion engine, Riverpod session providers
- [ ] 13-02-PLAN.md — Focus wizard UI, CustomPainter timer ring, timer controls, suggestion cards, single-task view, session page
- [ ] 13-03-PLAN.md — Route registration, shell integration (toolbar, nav guard), "Focus on this" entry point, wakelock_plus
- [ ] 13-04-PLAN.md — Human verification of complete focus mode feature end-to-end

#### Notes
- New feature module: `lib/features/focus/` (domain/, presentation/ — no data/ layer, ephemeral state only)
- CRITICAL (P5): Timer MUST use absolute `endTime` DateTime — Timer.periodic drifts when desktop windows are unfocused/minimized (macOS App Nap, Linux compositor throttling). Display = `endTime - DateTime.now()`. Timer.periodic only triggers UI refresh.
- CRITICAL (P12): NEVER auto-complete tasks when timer ends. Prompt: "Did you finish [task]?" → Complete / Continue / Done for now
- Circular timer UI via CustomPainter (~50 lines) — no external dependency needed
- Task suggestion reuses Phase 11 filter logic (energy + time + context), adds Eisenhower sort
- Focus sessions are ephemeral (Riverpod only, not persisted) — session history deferred to v2.0
- Novel UX: No major GTD app combines timer + task surfacing well. Filtering logic is clear; presentation needs design iteration during build.
- Stale time estimates on recurring tasks (P9): keep static + manually editable; show actual elapsed in summary

### Phase 14: Settings Consolidation
**Goal**: All app preferences are accessible from one organized settings page — appearance, workflow, sync, and defaults for all new v1.2 features — replacing the current scattered settings
**Depends on**: Phases 10–13 (all settings categories must be known)
**Requirements**: SET-01, SET-02, SET-03, SET-04, SET-05, SET-06
**Success Criteria** (what must be TRUE):
  1. Settings page uses a categorized sidebar layout (Appearance, Workflow, Sync, About) with a content area per category — all settings are discoverable and organized
  2. User can enable/disable file sync and select the sync directory from within the Settings UI (the deferred v1.0 Phase 4 feature)
  3. User can configure defaults for new features: default energy level, default time estimate, habit grace days (0-2), and focus mode defaults (duration, energy-aware filtering toggle)
  4. All existing settings (theme, density, review day) are organized into appropriate categories in the new layout — nothing is lost or duplicated
**Plans**: 3/3 plans complete

Plans:
- [ ] 14-01-PLAN.md — Data layer (SettingsKeys, Repository, Providers) + tabbed settings page with Workflow and Appearance tabs
- [ ] 14-02-PLAN.md — Sync tab (enable/disable, directory picker, status) + About tab (version, licenses)
- [ ] 14-03-PLAN.md — Consumer wiring (defaults into task/habit/focus creation) + human verification

#### Notes
- ALL settings through SettingsDao with ALL keys in SettingsKeys class — no exceptions (P4: avoid two sources of truth)
- Extends existing KV Settings table (device-local, no CrdtColumns needed)
- Sync toggle must check `syncEnabled` flag between files during import loop (P14) — show "Finishing sync…" if disabling mid-operation
- 8-12 new SettingsKeys for v1.2 features
- Cleanest after all features exist so all categories are known

### Phase 15: UX Polish
**Goal**: Task management feels fast and professional — inline editing eliminates unnecessary panel opens, context menus provide quick access to common actions, batch operations handle bulk changes efficiently, and keyboard shortcuts are discoverable
**Depends on**: Phases 10–14 (polish feature-complete app)
**Requirements**: UXP-01, UXP-02, UXP-03, UXP-04
**Success Criteria** (what must be TRUE):
  1. User can edit a task title inline by double-clicking or pressing Enter/F2 on a task row — changes save on blur or Enter, cancel on Escape — without opening the detail panel
  2. Right-click context menu on tasks includes Complete, Set Priority, Set Energy, Set Due Date, Duplicate, Move To, and Delete — providing quick access to all common task mutations
  3. User can select multiple tasks (Ctrl/Cmd+click individual, Shift+click range) and apply batch actions (complete, delete, move, set priority/energy) with a single undo entry per batch operation
  4. User can view a keyboard shortcuts reference by pressing "?" showing all available shortcuts grouped by category (navigation, tasks, views, focus mode)
**Plans**: 3/3 plans complete

Plans:
- [ ] 15-01-PLAN.md — Foundation: BatchUndoAction, selection provider, duplicate task, keyboard shortcuts panel (UXP-04)
- [ ] 15-02-PLAN.md — Inline task editing (UXP-01) + expanded right-click context menus (UXP-02)
- [ ] 15-03-PLAN.md — Multi-select batch operations with batch action bar (UXP-03)

#### Notes
- CRITICAL (P6): Batch operations MUST use `BatchUndoAction` wrapping `List<UndoAction>` — one undo entry per conceptual operation. Run batch mutations in DB transaction. Without this, 15-task batch delete creates 15 undo entries and `maxDepth: 30` can lose tasks permanently.
- Inline edit gesture (P11): Double-click or F2 to enter edit mode. Single click = detail panel (existing behavior). TextEditingController + FocusNode, save on blur/Enter, cancel on Escape.
- Right-click menu (P8): Flutter showMenu has documented desktop issues (flutter/flutter#136706, #139555). Keep menus flat, no cascading beyond existing Move To. Add `mounted` checks. Consider MenuAnchor API.
- Existing right-click menu already partially implemented — extend it with new actions (Complete, Energy, Duplicate)
- Warm theme consistency (P13): Use WarmthTheme extension for all new UI. Before/after screenshots. Test both light + dark mode.

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 12 → 13 → 14 → 15

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 1. Foundation + Data Model | v1.0 | 5/5 | Complete | 2026-03-07 |
| 2. GTD Pipeline | v1.0 | 7/7 | Complete | 2026-03-07 |
| 3. Context + Eisenhower Engage | v1.0 | 3/3 | Complete | 2026-03-07 |
| 4. Sync Infrastructure | v1.0 | 3/3 | Complete | 2026-03-07 |
| 5. Polish + Platform Hardening | v1.0 | 3/4 | Complete | 2026-03-07 |
| 6. Visual Foundation + Component Warmth | v1.1 | 5/5 | Complete | 2026-03-07 |
| 7. Transitions + Motion | v1.1 | 4/4 | Complete | 2026-03-07 |
| 8. Weekly Review Core | v1.1 | 4/4 | Complete | 2026-03-07 |
| 9. Review Dashboard + Enhancements | v1.1 | 2/2 | Complete | 2026-03-08 |
| 10. Data Foundation | v1.2 | 4/4 | Complete | 2026-03-08 |
| 11. Energy & Time Filtering | v1.2 | 4/4 | Complete | 2026-03-08 |
| 12. Habit Tracking | 4/4 | Complete    | 2026-03-08 | - |
| 13. Focus Mode | 4/4 | Complete    | 2026-03-08 | - |
| 14. Settings Consolidation | 3/3 | Complete    | 2026-03-08 | - |
| 15. UX Polish | 3/3 | Complete    | 2026-03-09 | - |

## Backlog

Items to be scheduled into future phases when prerequisites are met.

- [ ] **macOS Code Signing + Notarization** — Sign the app with a Developer ID certificate and notarize with Apple so it doesn't trigger Gatekeeper security warnings. Requires: Apple Developer Program membership ($99/year). Scope: set `DEVELOPMENT_TEAM` + `CODE_SIGN_IDENTITY` in Xcode project, enable Hardened Runtime, add missing entitlements (file access, network), add certificate import + `codesign` + `xcrun notarytool submit` + `xcrun stapler staple` steps to the GitHub Actions release workflow, add required secrets (`MACOS_CERTIFICATE`, `MACOS_CERTIFICATE_PASSWORD`, `APPLE_TEAM_ID`, `APPLE_ID`, `APPLE_APP_SPECIFIC_PASSWORD`). Optional: package as `.dmg` instead of `.zip`. **Blocked until**: Apple Developer license obtained (~2026-03-16).
