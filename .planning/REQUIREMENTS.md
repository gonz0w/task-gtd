# Requirements: TaskGTD

**Defined:** 2026-03-06 (v1.0), 2026-03-07 (v1.1)
**Core Value:** Every task flows through a real GTD pipeline — Capture, Clarify, Organize, Engage — so nothing falls through the cracks and you always know what to do next in your current context.

## v1.0 Requirements (Completed)

Requirements from initial release. All mapped to phases 1-5.

### Capture

- [x] **CAP-01**: User can create a task in under 3 seconds via quick add with natural language date parsing
- [x] **CAP-02**: User can invoke quick capture from anywhere in the app via global hotkey
- [x] **CAP-03**: All new tasks land in the Inbox by default until processed
- [x] **CAP-04**: User can add a task title, optional notes, and optional due date in a single capture action

### Clarify

- [x] **CLR-01**: User is guided through inbox processing one item at a time with the GTD decision tree
- [x] **CLR-02**: Clarify workflow asks: "Is it actionable?" with routing to next action, project, someday/maybe, reference, or trash
- [x] **CLR-03**: During clarify, user can assign context, project, Eisenhower quadrant, due date, and defer date
- [x] **CLR-04**: User can skip clarify and manually move items out of inbox (power user shortcut)

### Organize

- [x] **ORG-01**: Contexts are first-class entities (not just tags) — user can create, edit, delete contexts (@computer, @home, @errands, etc.)
- [x] **ORG-02**: User can filter any task view by one or more contexts
- [ ] **ORG-03**: Each task has an Eisenhower quadrant assignment (Urgent+Important, Important, Urgent, Neither)
- [x] **ORG-04**: Context-filtered views rank tasks by Eisenhower quadrant (the core UX innovation)
- [x] **ORG-05**: User can create projects that contain tasks and track completion progress
- [x] **ORG-06**: User can create Areas of Responsibility (Work, Home, Health) that group projects
- [x] **ORG-07**: Each project surfaces its Next Action (first incomplete task or user-marked)
- [x] **ORG-08**: User can move tasks to a dedicated Someday/Maybe list, separate from active work
- [x] **ORG-09**: User can mark tasks as Waiting For with who/when delegated, shown in a dedicated view
- [x] **ORG-10**: User can assign tags for flexible secondary categorization beyond contexts

### Tasks

- [x] **TSK-01**: User can create, read, update, and delete tasks
- [x] **TSK-02**: Tasks support due dates with overdue highlighting
- [x] **TSK-03**: Tasks support defer/start dates — hidden from views until the defer date arrives
- [x] **TSK-04**: Tasks support natural language recurring schedules ("every Monday", "first of month", "every 2 weeks")
- [x] **TSK-05**: Tasks support one level of subtasks (checklists within tasks)
- [x] **TSK-06**: Tasks support markdown notes/descriptions for reference material
- [x] **TSK-07**: Completed tasks move to a Logbook/archive view for history and progress tracking
- [x] **TSK-08**: User can drag and drop to reorder tasks within lists and move between projects

### Engage

- [x] **ENG-01**: User can view tasks filtered by context, showing only what's available in their current situation
- [x] **ENG-02**: Within a context view, tasks are sorted by Eisenhower quadrant (Important+Urgent first, then Important, then Urgent, then Neither)
- [x] **ENG-03**: User can see all Next Actions across projects in a single view
- [x] **ENG-04**: Deferred tasks are automatically hidden until their start date arrives

### Search

- [x] **SRC-01**: User can search all tasks and notes by keyword with instant results
- [x] **SRC-02**: Search results highlight matched terms and link to source tasks

### Sync

- [x] **SYN-01**: App data syncs between devices via file-level sync (iCloud on macOS, Syncthing on Linux)
- [x] **SYN-02**: Data model uses CRDT-based conflict resolution for concurrent edits
- [x] **SYN-03**: Sync operates without a backend server — no user accounts or authentication required

### Design

- [x] **DES-01**: App has a warm, friendly visual design inspired by Wunderlist — approachable, not clinical
- [x] **DES-02**: Dark mode and light mode with smooth switching
- [x] **DES-03**: UI is list-based only — no kanban, boards, or card views
- [x] **DES-04**: Keyboard shortcuts for all core actions (capture, navigate, complete, move, search)

### Platform

- [x] **PLT-01**: App runs natively on macOS via Flutter desktop with native rendering (no web views)
- [x] **PLT-02**: App runs natively on Linux via Flutter desktop with native rendering (no web views)
- [ ] **PLT-03**: App launches in under 2 seconds cold start
- [ ] **PLT-04**: App uses under 200MB memory at baseline
- [ ] **PLT-05**: OS-native notifications for due task reminders
- [x] **PLT-06**: Multi-level undo (Ctrl+Z) for all destructive actions

## v1.1 Requirements

Requirements for milestone v1.1: Weekly Review + Visual Polish. Each maps to roadmap phases 6+.

### Weekly Review

- [x] **REV-01**: User can start a guided weekly review wizard that walks through 5 GTD Reflect steps in sequence (empty inbox, review next actions, review projects, review waiting for, review someday/maybe) with a progress indicator
- [x] **REV-02**: User can navigate the review wizard entirely via keyboard (PgUp/PgDown between steps, Enter to mark complete, Escape to exit)
- [x] **REV-03**: User can quick-capture new tasks during any review step without leaving the review flow
- [x] **REV-04**: User can configure which day of the week to be reminded for review, and sees a badge/notification when review is due
- [x] **REV-05**: User can view a dashboard overview showing system health at a glance (inbox count, stale projects, overdue items, waiting-for age)
- [x] **REV-06**: User can see a review streak counter showing consecutive completed weekly reviews
- [x] **REV-07**: User sees a summary after completing a review showing actions taken (items processed, projects marked, tasks promoted/deferred)
- [x] **REV-08**: User can see project health indicators (has next action, stalled duration, recently active) in both the review wizard and project list

### Transitions & Motion

- [x] **MOT-01**: Page navigation uses smooth animated transitions (fade-through for lateral navigation, shared-axis for drill-down) at 250-300ms
- [x] **MOT-02**: Task completion shows a satisfying multi-stage animation (checkbox fill, text strikethrough sweep, row fade-collapse)
- [x] **MOT-03**: List items animate on insert and remove with slide+fade effects
- [x] **MOT-04**: List items stagger-animate on view transitions with 50-80ms cascading delays
- [x] **MOT-05**: Inbox zero and review completion trigger a celebration effect (confetti/particle burst)

### Component Warmth

- [x] **WRM-01**: All UI components use generous rounded corners (cards 12-16px, buttons 8-12px, inputs 8px, dialogs 16-20px) consistently
- [x] **WRM-02**: Shadows across the app use soft, warm, low-opacity blur shadows instead of Material's sharp elevation
- [x] **WRM-03**: Background colors use warm off-white (light mode) and warm dark grays (dark mode) instead of pure white/black
- [x] **WRM-04**: Buttons use rounded styling with hover color shift instead of Material ripple effect
- [x] **WRM-05**: Input fields use background-fill style with smooth focus transitions instead of Material outlined style
- [x] **WRM-06**: Cards and list items have generous padding (12-16px vertical) with subtle hover backgrounds and clear visual hierarchy

### Consistency

- [x] **CON-01**: All views use a consistent 4px spacing grid (4, 8, 12, 16, 24, 32, 48) with spacing constants replacing hardcoded values
- [x] **CON-02**: Typography follows a consistent type scale with maximum 3-4 font weights and consistent line heights across all views
- [x] **CON-03**: Scroll physics use platform-appropriate behavior (bouncing on macOS, clamping on Linux)
- [x] **CON-04**: Empty views display friendly illustrated/icon-based empty states with encouraging copy
- [x] **CON-05**: All interactive elements show visible keyboard focus indicators that match the warm aesthetic

## v1.2 Requirements

Requirements for milestone v1.2: Daily Driver. Each maps to roadmap phases 10+.

### Energy & Time

- [x] **ENR-01**: User can assign an energy level (High/Medium/Low) to any task via the detail panel, with a segmented picker
- [x] **ENR-02**: User can see energy level indicators on task rows at a glance without opening the detail panel
- [x] **ENR-03**: User can filter context views and Next Actions by energy level (show only tasks matching current energy)
- [x] **ENR-04**: User can set energy level during the clarify/organize flow as an optional field
- [x] **TIM-01**: User can assign a time estimate (in minutes) to any task via preset chips (5m, 15m, 30m, 1h, 2h) or custom input
- [x] **TIM-02**: User can see time estimate badges on task rows at a glance
- [x] **TIM-03**: User can filter tasks by available time ("show tasks ≤ 30 minutes") in context views and Next Actions
- [x] **TIM-04**: User can set time estimate during task creation (inline add and creation form)
- [x] **ENR-05**: User can filter tasks by combined energy + time + context in a unified filter bar (the GTD triple filter)

### Habits

- [x] **HAB-01**: User can mark a recurring task as a habit, giving it distinct tracking behavior (completion = done today, not done forever)
- [x] **HAB-02**: User can view all habits in a dedicated habit list showing today's completion status and current streak
- [x] **HAB-03**: User can see current and best streak counts per habit, with streaks computed from completion history
- [x] **HAB-04**: User can complete a habit for today with a single tap, without affecting the recurring schedule
- [x] **HAB-05**: Habit streaks support configurable grace periods (0-2 missed days) so one missed day doesn't reset the streak
- [x] **HAB-06**: User can view a visual streak heatmap (calendar-style grid) showing completion patterns over weeks/months

### Focus Mode

- [x] **FOC-01**: User can start a time-boxed focus session by selecting a duration (15m, 25m, 45m, 1h, 2h, or custom)
- [x] **FOC-02**: Focus mode suggests tasks that fit the remaining time and match the user's current energy level, sorted by Eisenhower priority
- [x] **FOC-03**: User sees a countdown timer during the focus session with pause/resume controls
- [x] **FOC-04**: User can work in a single-task focused view showing only the current task, subtask checklist, and timer
- [x] **FOC-05**: User sees a completion summary at the end of a focus session showing tasks completed and time spent

### Settings & Config

- [x] **SET-01**: Settings page uses a categorized sidebar layout (Appearance, Workflow, Sync, About) with content area per category
- [x] **SET-02**: User can enable/disable file sync and select the sync directory from within the Settings UI
- [x] **SET-03**: User can configure default energy level and default time estimate for new tasks
- [x] **SET-04**: User can configure habit grace days (0, 1, or 2 missed days before streak resets)
- [x] **SET-05**: User can configure focus mode defaults (default duration, energy-aware filtering toggle)
- [x] **SET-06**: All existing settings (theme, density, review day) are organized into appropriate categories in the new layout

### UX Polish

- [x] **UXP-01**: User can edit a task title inline by double-clicking or pressing Enter on a task row, without opening the detail panel
- [x] **UXP-02**: Right-click context menu on tasks includes: Complete, Set Priority, Set Energy, Set Due Date, Duplicate, Move to, Delete
- [x] **UXP-03**: User can select multiple tasks (Ctrl/Cmd+click individual, Shift+click range) and apply batch actions (complete, delete, move, set priority/energy)
- [x] **UXP-04**: User can view a keyboard shortcuts reference by pressing "?" showing all available shortcuts grouped by category

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### AI Integration

- **AI-01**: AI smart capture — paste messy text, extract actionable tasks with contexts and priorities
- **AI-02**: AI task breakdown — select a vague task, generate GTD-compliant subtasks with estimates
- **AI-03**: AI review assistant — flag stale tasks, suggest re-prioritization, detect blocked items
- **AI-04**: BYO API key for LLM providers (OpenAI, Anthropic) with local model fallback (Ollama)
- **AI-05**: AI project planning — goal to structured project with phases, milestones, risks

### Semantic Search

- **SEM-01**: VectorDB semantic search — find tasks by meaning, not just keywords
- **SEM-02**: Semantic deduplication — detect similar tasks across projects, alert user
- **SEM-03**: AI memory — store past decisions and patterns to improve suggestions over time

### Agent Integration

- **AGT-01**: MCP server — external AI agents can read/write task data via Model Context Protocol
- **AGT-02**: MCP client — app can call LLMs for AI features via MCP

### Advanced Features

- ~~**ADV-02**: Energy level tags~~ — Moved to v1.2 (ENR-01 through ENR-05)
- ~~**ADV-03**: Time estimates per task~~ — Moved to v1.2 (TIM-01 through TIM-04)
- **ADV-04**: Conflict resolution UI for sync edge cases
- **ADV-05**: Data export (JSON) for all user data
- **ADV-06**: Customizable review checklist — user adds personal steps to standard GTD review
- **ADV-07**: Per-project review intervals (review every N days/weeks)
- **ADV-08**: Review analytics and trends over time
- **ADV-09**: Sound effects for task completion and milestone moments (opt-in)

## Out of Scope

Explicitly excluded. Documented to prevent scope creep.

| Feature | Reason |
|---------|--------|
| Web version | Desktop-only by design — native performance and offline capability |
| Mobile app | Desktop-first — mobile deferred to v2+ |
| Kanban / Board views | Lists only per user preference — boards dilute GTD workflow |
| Collaboration / Team features | Personal GTD tool — multi-user adds massive complexity |
| Time tracking / Pomodoro | Separate methodology — integrate externally if needed |
| ~~Habit tracking~~ | ~~Not GTD tasks~~ — **Moved to v1.2 scope (HAB-01 through HAB-06)** |
| Calendar view | GTD is context+action, not time-blocking — show due dates in upcoming view only |
| Infinite task nesting | Max 2 levels (Project > Task > Subtask) — deeper nesting hides tasks |
| Custom fields | Opinionated fields only — too much flexibility = no system |
| Gamification / Points | Shifts focus from doing work to gaming metrics — streak tracking only |
| Email integration | AI smart capture (v2) handles pasted text from any source |
| Windows support | Linux and macOS primary targets |
| Graph DB | Research concluded SQLite recursive CTEs handle all needed relationships |
| Calendar integration in review | No calendar data in v1.x — manual step to check external calendar |
| Sound effects | Desktop audio risky (shared spaces, Linux audio stack) — visual feedback only in v1.1 |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

### v1.0 Traceability

| Requirement | Phase | Status | Test Command |
|-------------|-------|--------|--------------|
| CAP-01 | Phase 2 | Complete | TBD |
| CAP-02 | Phase 2 | Complete | TBD |
| CAP-03 | Phase 2 | Complete | TBD |
| CAP-04 | Phase 2 | Complete | TBD |
| CLR-01 | Phase 2 | Complete | TBD |
| CLR-02 | Phase 2 | Complete | TBD |
| CLR-03 | Phase 2 | Complete | TBD |
| CLR-04 | Phase 2 | Complete | TBD |
| ORG-01 | Phase 2 | Complete | TBD |
| ORG-02 | Phase 3 | Complete | TBD |
| ORG-03 | Phase 3 | Pending | TBD |
| ORG-04 | Phase 3 | Complete | TBD |
| ORG-05 | Phase 2 | Complete | TBD |
| ORG-06 | Phase 2 | Complete | TBD |
| ORG-07 | Phase 2 | Complete | TBD |
| ORG-08 | Phase 2 | Complete | 02-06 |
| ORG-09 | Phase 2 | Complete | 02-06 |
| ORG-10 | Phase 2 | Complete | TBD |
| TSK-01 | Phase 1 | Complete | 01-03 |
| TSK-02 | Phase 1 | Complete | 01-03 |
| TSK-03 | Phase 1 | Complete | 01-03 |
| TSK-04 | Phase 2 | Complete | TBD |
| TSK-05 | Phase 1 | Complete | TBD |
| TSK-06 | Phase 1 | Complete | TBD |
| TSK-07 | Phase 2 | Complete | 02-06 |
| TSK-08 | Phase 2 | Complete | TBD |
| ENG-01 | Phase 3 | Complete | TBD |
| ENG-02 | Phase 3 | Complete | TBD |
| ENG-03 | Phase 3 | Complete | TBD |
| ENG-04 | Phase 3 | Complete | TBD |
| SRC-01 | Phase 5 | Complete | TBD |
| SRC-02 | Phase 5 | Complete | TBD |
| SYN-01 | Phase 4 | Complete | 04-03 |
| SYN-02 | Phase 4 | Complete | TBD |
| SYN-03 | Phase 4 | Complete | TBD |
| DES-01 | Phase 5 | Complete | TBD |
| DES-02 | Phase 5 | Complete | TBD |
| DES-03 | Phase 1 | Complete | TBD |
| DES-04 | Phase 5 | Complete | TBD |
| PLT-01 | Phase 1 | Complete | 01-01 |
| PLT-02 | Phase 1 | Complete | 01-01 |
| PLT-03 | Phase 5 | Pending | TBD |
| PLT-04 | Phase 5 | Pending | TBD |
| PLT-05 | Phase 5 | Pending | TBD |
| PLT-06 | Phase 5 | Complete | 05-03 |

### v1.1 Traceability

| Requirement | Phase | Status | Test Command |
|-------------|-------|--------|--------------|
| REV-01 | Phase 8 | Complete | 08-01, 08-03 (2826949) |
| REV-02 | Phase 8 | Complete | 08-03 (2826949) |
| REV-03 | Phase 8 | Complete | 08-03 (2826949) |
| REV-04 | Phase 8 | Complete | 08-01 (settings), 08-04 (a95a762) |
| REV-05 | Phase 9 | Complete | 09-01 (data layer), 09-02 (a634fd6 dashboard UI) |
| REV-06 | Phase 9 | Complete | 09-01 (019c44b streak), 09-02 (a634fd6 dashboard, aa740dd completion view) |
| REV-07 | Phase 9 | Complete | 09-01 (1362842 lastCompletedReview), 09-02 (a634fd6 dashboard, aa740dd completion view) |
| REV-08 | Phase 8 | Complete | 08-02 |
| MOT-01 | Phase 7 | Complete | 07-01 |
| MOT-02 | Phase 7 | Complete | 07-01 (pre-existing) |
| MOT-03 | Phase 7 | Complete | 07-02 |
| MOT-04 | Phase 7 | Complete | 07-02 |
| MOT-05 | Phase 7 | Complete | 07-03 |
| WRM-01 | Phase 6 | In Progress | 06-02: theme radii set; 06-04: dialog 18px, sidebar 8px, detail panel 14px applied |
| WRM-02 | Phase 6 | In Progress | 06-01: shadow tokens; 06-02: elevation 0; 06-04: cardShadow on detail panel |
| WRM-03 | Phase 6 | In Progress | 06-01: warm palette; 06-04: no pure white/black in 10 core files, isDark-aware |
| WRM-04 | Phase 6 | Complete | 06-02: NoSplash.splashFactory + hover color shift on all buttons |
| WRM-05 | Phase 6 | Complete | 06-02: filled inputs, no unfocused border, warm focus glow ring |
| WRM-06 | Phase 6 | In Progress | 06-03: density toggle; 06-04: sidebar 12px padding, detail panel tighter gaps |
| CON-01 | Phase 6 | In Progress | 06-01: spacing constants; 06-04: 85+ Spacing refs across 10 core files |
| CON-02 | Phase 6 | In Progress | 06-01: type scale defined in app_theme.dart |
| CON-03 | Phase 7 | Complete | 07-04: AppScrollBehavior (bounce macOS, clamp Linux) on MaterialApp.router |
| CON-04 | Phase 7 | Complete | 07-03 |
| CON-05 | Phase 7 | Complete | 07-04: warm amber focusColor on ThemeData, focus borders on all buttons, keyboard focus ring on SidebarItem |

**Coverage:**
- v1.0 requirements: 45 total (42 complete, 3 pending from Phase 5)
- v1.1 requirements: 24 total (all mapped to phases 6–9)
- Mapped to phases: 45 (v1.0) + 24 (v1.1) = 69 total
- Unmapped: 0

### v1.2 Traceability

| Requirement | Phase | Status | Test Command |
|-------------|-------|--------|--------------|
| ENR-01 | Phase 10 | Complete (10-03) | TBD |
| ENR-02 | Phase 10 | Complete (10-03) | TBD |
| ENR-03 | Phase 11 | Complete (11-03/04: page integration + filter animations) | 11-04: dd5251f |
| ENR-04 | Phase 10 | Complete (10-04) | TBD |
| ENR-05 | Phase 11 | Complete (11-03/04: page integration + filter animations) | 11-04: dd5251f |
| TIM-01 | Phase 10 | Complete (10-03) | TBD |
| TIM-02 | Phase 10 | Complete (10-03) | TBD |
| TIM-03 | Phase 11 | Complete (11-03/04: page integration + filter animations) | 11-04: dd5251f |
| TIM-04 | Phase 10 | Complete | TBD |
| HAB-01 | Phase 12 | Complete | TBD |
| HAB-02 | Phase 12 | Complete | TBD |
| HAB-03 | Phase 12 | Complete | TBD |
| HAB-04 | Phase 12 | Complete | TBD |
| HAB-05 | Phase 12 | Complete | TBD |
| HAB-06 | Phase 12 | Complete | TBD |
| FOC-01 | Phase 13 | Complete | TBD |
| FOC-02 | Phase 13 | Complete | TBD |
| FOC-03 | Phase 13 | Complete | TBD |
| FOC-04 | Phase 13 | Complete | TBD |
| FOC-05 | Phase 13 | Complete | TBD |
| SET-01 | Phase 14 | Complete | TBD |
| SET-02 | Phase 14 | Complete | TBD |
| SET-03 | Phase 14 | Complete | TBD |
| SET-04 | Phase 14 | Complete | TBD |
| SET-05 | Phase 14 | Complete | TBD |
| SET-06 | Phase 14 | Complete | TBD |
| UXP-01 | Phase 15 | Complete | TBD |
| UXP-02 | Phase 15 | Complete | TBD |
| UXP-03 | Phase 15 | Complete | TBD |
| UXP-04 | Phase 15 | Complete | TBD |

**Coverage (all milestones):**
- v1.0 requirements: 45 total (42 complete, 3 pending from Phase 5)
- v1.1 requirements: 24 total (24 complete, mapped to phases 6–9)
- v1.2 requirements: 30 total (7 complete, 3 in progress, mapped to phases 10–15)
- Mapped to phases: 45 (v1.0) + 24 (v1.1) + 30 (v1.2) = 99 total
- Unmapped: 0

---
*Requirements defined: 2026-03-06 (v1.0)*
*Updated: 2026-03-07 — added v1.1 requirements (REV, MOT, WRM, CON categories)*
*Updated: 2026-03-08 — added v1.2 requirements (ENR, TIM, HAB, FOC, SET, UXP categories)*
*Updated: 2026-03-08 — added v1.2 traceability (30 requirements → phases 10–15)*
