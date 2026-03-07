# Roadmap: TaskGTD

## Overview

TaskGTD delivers a complete GTD desktop task manager across 5 phases covering 45 v1 requirements: foundation and data model → full GTD pipeline (capture through organize) → the Context + Eisenhower differentiating view → file-level CRDT sync → polish and platform hardening. Each phase delivers a coherent, testable capability. The CRDT-ready schema is baked in from Phase 1 per research guidance, and AI features (v2) are excluded from this roadmap.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Foundation + Data Model** - Running Flutter app with CRDT-ready SQLite schema, task CRUD, and navigation shell on Linux and macOS
- [x] **Phase 2: GTD Pipeline** - Complete capture → clarify → organize workflow with projects, contexts, areas, and all task capabilities
- [x] **Phase 3: Context + Eisenhower Engage** - The differentiating hybrid view: context-filtered task lists ranked by Eisenhower quadrant (completed 2026-03-07)
- [x] **Phase 4: Sync Infrastructure** - Two devices edit independently and converge via CRDT file-level sync without a backend server (completed 2026-03-07)
- [ ] **Phase 5: Polish + Platform Hardening** - Search, theming, keyboard shortcuts, notifications, performance targets, and cross-platform QA

## Phase Details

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

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Foundation + Data Model | 5/5 | Complete | 2026-03-07 |
| 2. GTD Pipeline | 7/7 | Complete | 2026-03-07 |
| 3. Context + Eisenhower Engage | 3/3 | Complete   | 2026-03-07 |
| 4. Sync Infrastructure | 3/3 | Complete | 2026-03-07 |
| 5. Polish + Platform Hardening | 3/4 | In Progress | - |
