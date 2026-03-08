# Roadmap: TaskGTD

## Overview

TaskGTD delivers a complete GTD desktop task manager across two milestones. v1.0 (Phases 1–5) shipped the full GTD pipeline, Context + Eisenhower hybrid views, CRDT sync, and platform polish. v1.1 (Phases 6–9) adds GTD's missing Reflect stage with a guided weekly review wizard and dashboard, and elevates visual quality with warm component styling, animated transitions, and consistent spacing across all views.

## Milestones

- ✅ **v1.0 Foundation + Full GTD Pipeline** — Phases 1–5 (shipped 2026-03-07)
- ✅ **v1.1 Weekly Review + Visual Polish** — Phases 6–9 (shipped 2026-03-08)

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

### v1.1 — Weekly Review + Visual Polish (In Progress)

- [x] **Phase 6: Visual Foundation + Component Warmth** - Warm color palette, rounded corners, soft shadows, spacing grid, and typography consistency across all views (completed 2026-03-07)
- [ ] **Phase 7: Transitions + Motion** - Page transitions, task completion animations, list stagger effects, celebration effects, and remaining visual consistency
- [x] **Phase 8: Weekly Review Core** - Guided 5-step review wizard with keyboard navigation, quick capture, scheduling, and project health indicators (completed 2026-03-07)
- [x] **Phase 9: Review Dashboard + Enhancements** - Dashboard overview with system health metrics, review streak tracking, and post-review summary (completed 2026-03-08)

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

### 🚧 v1.1 Weekly Review + Visual Polish (In Progress)

**Milestone Goal:** Add GTD's missing Reflect stage with guided weekly review and elevate the entire app's visual quality with warm transitions, component polish, and consistent spacing.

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
- [ ] 06-05-PLAN.md — Remaining view migration: clarify, engage, capture, search, projects, areas, tags, contexts, logbook + verification

#### Notes
- HIGHEST RISK: Theme changes cascade across 34+ files with 490+ hardcoded color references — capture golden test baselines before ANY changes
- Work top-down from AppTheme/FlexSubThemesData, not per-widget bottom-up
- ThemeExtension infrastructure for warmth tokens (border radius, shadows, card padding) enables systematic changes
- Centralized spacing constants in lib/core/theme/spacing.dart replace SizedBox patterns
- One component category per commit — validate dark mode after every change
- gap package (^3.0.1) for semantic spacing in Flex layouts
- Cards and list items get generous padding (12-16px vertical) with subtle hover backgrounds (WRM-06)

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
**Plans**: 4 plans in 2 waves

Plans:
- [x] 07-01-PLAN.md — Page transition infrastructure (fade-through, shared-axis, dialog scale) + Phase 7 packages
- [x] 07-02-PLAN.md — List stagger entrance animations + animated item insert/remove
- [x] 07-03-PLAN.md — Consistent warm empty states + tiered celebration effects (glow, confetti)
- [x] 07-04-PLAN.md — Platform scroll physics, warm keyboard focus indicators, reduce-motion, human verification

#### Notes
- Page transitions touch routing infrastructure (go_router CustomTransitionPage) — must be done before adding review wizard routes in Phase 8
- flutter_animate (^4.5.2) for declarative stagger/fade/scale effects; animations (^2.1.1) for Material motion transitions
- confetti (^0.8.0) for celebration effects
- CRITICAL: Test animations on both Linux (Skia) and macOS (Impeller) continuously — performance can diverge significantly
- Keep transitions ≤300ms; batch list stagger to ≤10 visible items to avoid frame drops
- Platform-specific scroll physics: BouncingScrollPhysics on macOS, ClampingScrollPhysics on Linux (CON-03)
- Existing TaskRow has 1200ms completion animation (907-line file) — coordinate, don't conflict
- Empty states need per-view copy (Inbox, Projects, Contexts, Next Actions, Waiting For, Someday/Maybe, Logbook, Search)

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
**Plans**: 4 plans in 2 waves

Plans:
- [x] 08-01-PLAN.md — Review data layer: ReviewSessions table, DAO, repository, state machine providers, review day setting
- [x] 08-02-PLAN.md — Project health indicators + review aggregate providers, health badges on project detail page
- [x] 08-03-PLAN.md — Review wizard UI: 5-step PageView with step indicator, keyboard navigation, quick capture, live data
- [x] 08-04-PLAN.md — Route registration, sidebar integration with due badge, review day setting in Settings

#### Notes
- Flagship feature of v1.1 — all underlying GTD views are already built, the review wraps them
- New feature module: lib/features/review/ (data → domain → presentation)
- Riverpod state machine with keepAlive: true — survives navigation, persists to Drift
- Review added as StatefulShellBranch in go_router (indexedStack preserves state)
- Live Riverpod providers (not snapshots) — review shows current data as CRDT sync updates arrive
- Review-specific aggregate providers wrapping existing task/project providers
- SharedAxisTransition (from Phase 7) powers wizard step transitions
- Project health indicators (REV-08) serve dual purpose: review wizard AND project list view
- Stepper widget evaluation: time-box 2-4 hours, have custom PageView + indicator fallback ready

### Phase 9: Review Dashboard + Enhancements
**Goal**: Users can see their GTD system health at a glance in a dashboard view, track their review consistency with a streak counter, and see a summary of what they accomplished during each review
**Depends on**: Phase 8
**Requirements**: REV-05, REV-06, REV-07
**Success Criteria** (what must be TRUE):
  1. User can view a dashboard overview showing system health at a glance — inbox count, stale projects, overdue items, and waiting-for age — without starting a full review
  2. User can see a review streak counter showing consecutive completed weekly reviews, encouraging the habit
  3. User sees a summary after completing a review showing actions taken during the review session — items processed, projects marked, tasks promoted/deferred
**Plans**: 2 plans in 2 waves

Plans:
- [x] 09-01-PLAN.md — Streak computation, duration getter, dashboard data providers
- [x] 09-02-PLAN.md — Dashboard page UI, route + sidebar integration, enhanced post-review completion view

#### Notes
- Dashboard reuses project health data computed in Phase 8 (REV-08) — build wizard first, dashboard second
- fl_chart (^1.1.1) for dashboard visualizations (completion pie, category breakdown)
- percent_indicator (^4.2.5) for circular/linear progress indicators
- Streak tracking is simple date math — consecutive completed reviews with configurable tolerance
- Review summary requires capturing actions-taken during wizard flow (Phase 8 state machine must track this)
- Cross-platform animation QA: verify all Phase 7 animations + Phase 8 transitions at 60fps on both platforms
- This is the natural stopping point for v1.1 — defer customizable review checklist, per-project intervals, review analytics to v2

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 1. Foundation + Data Model | v1.0 | 5/5 | Complete | 2026-03-07 |
| 2. GTD Pipeline | v1.0 | 7/7 | Complete | 2026-03-07 |
| 3. Context + Eisenhower Engage | v1.0 | 3/3 | Complete | 2026-03-07 |
| 4. Sync Infrastructure | v1.0 | 3/3 | Complete | 2026-03-07 |
| 5. Polish + Platform Hardening | v1.0 | 3/4 | In Progress | - |
| 6. Visual Foundation + Component Warmth | 5/5 | Complete   | 2026-03-07 | - |
| 7. Transitions + Motion | v1.1 | 4/4 | Complete | 2026-03-07 |
| 8. Weekly Review Core | v1.1 | 4/4 | Complete | 2026-03-07 |
| 9. Review Dashboard + Enhancements | v1.1 | 2/2 | Complete | 2026-03-08 |
