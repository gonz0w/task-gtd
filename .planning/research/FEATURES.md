# Feature Research

**Domain:** GTD Desktop Task Manager
**Researched:** 2026-03-06
**Confidence:** HIGH (core features), MEDIUM (AI/vector features — emerging space)

<features_compact>
GTD task managers live or die by inbox-to-action friction. Table stakes: quick capture, inbox processing, projects, contexts/tags, due dates, recurring tasks, search, keyboard shortcuts, and cross-platform sync. The competitive landscape splits into GTD-purist (OmniFocus, Nirvana, Everdo) and GTD-adjacent (Todoist, Things 3, TickTick). No competitor combines GTD pipeline + Eisenhower matrix + AI task breakdown + semantic search. The AI-powered GTD category is essentially unoccupied in desktop-first apps. Key anti-features to avoid: collaboration/team features, time tracking, calendar views, habit tracking, and deep customization that delays "getting started." The context+Eisenhower hybrid is the core innovation — GTD contexts filter availability, Eisenhower ranks within. This is genuinely novel.
</features_compact>

## Feature Landscape

### Table Stakes

Features users expect from any serious task manager. Missing any = product feels broken or incomplete.

| Feature | Why Expected | Complexity | Competitor Coverage | Notes |
|---------|-------------|------------|-------------------|-------|
| **Quick capture / Quick Add** | Users must add tasks in <3 seconds or they won't use the inbox. Todoist's natural language Quick Add is the gold standard. | Medium | All competitors | Global hotkey essential for desktop. Natural language date parsing ("tomorrow 3pm") is expected. |
| **Inbox** | The GTD entry point. Every item starts here before processing. All GTD apps have this. | Low | OmniFocus, Nirvana, Everdo, Todoist (via Inbox project) | Must be zero-friction. Items in inbox = unprocessed. |
| **Projects** | Grouping related tasks. Universal in task managers. Things 3, Todoist, OmniFocus all treat projects as first-class. | Medium | All competitors | Projects contain tasks, have completion states, show progress. |
| **Due dates** | Hard deadlines. Every task manager supports this. Users need to know "what's overdue." | Low | All competitors | Display overdue items prominently. Don't confuse with "planned" dates. |
| **Recurring tasks** | Bills, reviews, maintenance. "Every Monday," "first of month." Users expect flexible recurrence. | Medium | All competitors (varying quality) | Natural language recurrence ("every 2 weeks on Monday"). OmniFocus has the most sophisticated repeat rules. |
| **Tags / Labels** | Flexible categorization. Todoist calls them "labels," OmniFocus calls them "tags," Things 3 uses "tags." | Low | All competitors | In GTD, these serve as contexts (@home, @computer, @errands). Must support multiple tags per task. |
| **Search** | Find tasks by keyword. Basic expectation. | Low | All competitors | Full-text search across task titles and notes. Instant results. |
| **Keyboard shortcuts** | Power users demand keyboard-driven workflows. Desktop apps without shortcuts feel broken. | Medium | Todoist, OmniFocus, Things 3, Everdo, Nirvana | Comprehensive shortcuts for navigation, task creation, completion, and inbox processing. |
| **Task notes / descriptions** | Attach context to tasks — URLs, details, reference info. | Low | All competitors | Rich text or markdown. Things 3 uses a clean checklist-within-task approach. |
| **Subtasks** | Break tasks into smaller steps. Essential for GTD "next action" clarity. | Medium | All competitors | At minimum one level of nesting. OmniFocus supports infinite depth (which is arguably an anti-feature). |
| **Task completion / archival** | Mark done, see completion history. Sense of progress. | Low | All competitors | Completed tasks should be archived, not deleted. "Logbook" (Things 3) or archive view. |
| **Undo** | Accidental completion/deletion recovery. Users panic without it. | Low | Most competitors | Undo last action with Ctrl+Z. Todoist has multi-level undo. |
| **Drag and drop** | Reorder tasks, move between projects/lists. Tactile organization. | Medium | All competitors | Essential for manual prioritization within lists. |
| **Dark mode / Theming** | Visual preference. Expected in 2025+ desktop apps. | Low | Most competitors | Wunderlist-inspired warm design implies custom theming beyond just dark/light. |
| **Data export** | Users must be able to leave. Lock-in anxiety kills adoption. | Low | Most competitors | JSON/CSV export minimum. Ideally human-readable file format. |
| **Notifications / Reminders** | Time-based alerts for due tasks. Desktop notifications. | Medium | Todoist, TickTick, OmniFocus | OS-native notifications. Don't over-notify — respect user attention. |
| **Cross-platform sync** | Data available on all user devices. | High | Todoist, TickTick (cloud); Things 3 (iCloud); Everdo (self-hosted) | File-level sync (iCloud/Syncthing) per project spec. This is a differentiator in the privacy-first approach. |

### GTD-Specific Table Stakes

Features required for a credible GTD implementation. Missing these = "not really GTD."

| Feature | GTD Role | Complexity | Who Has It | Notes |
|---------|---------|------------|-----------|-------|
| **Inbox processing workflow** | Clarify stage: "Is it actionable? What's the next action? What project does it belong to?" guided flow | Medium | OmniFocus (best), Nirvana, Everdo | Process one item at a time. Guide user through the GTD decision tree. Most apps let you just drag from inbox — a guided clarify step is the upgrade. |
| **Contexts** | Filter tasks by where/how you can do them: @computer, @phone, @errands, @home, @office | Low | OmniFocus (native), Nirvana (native), Everdo (native), Todoist (via labels) | GTD purists want dedicated context system, not just generic tags. TaskGTD should treat contexts as first-class. |
| **Next Actions** | The one next physical step for each project. GTD's core engagement mechanism. | Medium | OmniFocus (native), Nirvana (Next list), Everdo (Next list) | Auto-surface the first incomplete task in each project, or let user explicitly mark "next." |
| **Someday/Maybe list** | Parking lot for ideas not committed to now. Reviewed periodically. | Low | OmniFocus, Nirvana, Everdo | Separate from active projects. Reviewed during weekly review. Items can be "activated" to projects. |
| **Waiting For list** | Delegated items. Tracking what you're waiting on from others. | Low | OmniFocus (tags), Nirvana (native), Everdo (native) | Track who and when delegated. Reminder to follow up. |
| **Reference material** | Non-actionable info to keep. GTD "reference" bucket. | Low | Nirvana (Reference list), OmniFocus (notes) | Can be simple — notes attached to projects. Don't build a whole notes app. |
| **Areas of Responsibility** | High-level life categories: Work, Health, Finance, Family. Container for projects. | Medium | Things 3 (Areas), OmniFocus (folders), Nirvana (Areas) | Organizational layer above projects. Stable over time (unlike projects which complete). |
| **Start/Defer dates** | "Don't show me this until April." Hides tasks until relevant. | Medium | OmniFocus (Defer dates), Things 3 (When), Todoist (no native support) | Critical for GTD — prevents list overwhelm. Tasks appear only when actionable. OmniFocus 4.7 now has separate Planned vs Defer vs Due dates. |
| **Review cycle support** | GTD Reflect stage. Weekly review: check all projects, process inbox, update next actions. | High | OmniFocus (Review perspective), Nirvana (partial) | PROJECT.md says "not in v1" — but a basic "show all projects for review" view is low-cost and valuable. |

### Differentiators

Features that make TaskGTD unique. These don't exist (or exist poorly) in competitors.

| Feature | Value Proposition | Complexity | Competitor Status | Notes |
|---------|------------------|------------|------------------|-------|
| **Context + Eisenhower hybrid view** | GTD contexts filter *availability* (what CAN you do), Eisenhower quadrants rank *priority* within that filtered set (what SHOULD you do). No competitor does this. | High | TickTick has Eisenhower Matrix view but no GTD context filtering. OmniFocus has contexts but no Eisenhower. Nobody combines both. | **Core UX innovation.** The filtered-then-ranked workflow is genuinely novel. Eisenhower quadrants: Urgent+Important, Important not Urgent, Urgent not Important, Neither. Applied WITHIN a context view like @computer. |
| **AI task breakdown** | "Build website" → subtasks with estimates, dependencies, and context assignments. No manual decomposition needed. | High | No GTD app does this. ClickUp, Asana have team-oriented AI features. Motion does AI scheduling. No desktop-first GTD app has AI decomposition. | Killer feature for solo users. LLM generates GTD-compliant task breakdowns (each subtask is a concrete next action). BYO API key model means no hosting costs. |
| **AI smart capture** | Paste messy text (meeting notes, email, brain dump) → extract actionable tasks with contexts, projects, and priorities auto-assigned. | High | Todoist has basic natural language parsing for dates. No competitor does semantic extraction from unstructured text. | Transforms the capture step. Instead of carefully typing each task, dump raw text and let AI parse it. Dramatically lowers inbox friction. |
| **AI review assistant** | Flag stale tasks (no activity in 2+ weeks), suggest re-prioritization, detect blocked items, identify tasks that should be Someday/Maybe. | High | No competitor has this. OmniFocus has manual review perspectives. | Makes the GTD Reflect stage less tedious. AI surfaces problems instead of user scanning hundreds of tasks. |
| **AI project planning** | Given a project goal, AI suggests phases, milestones, task structure, risks, and dependencies. | High | No GTD competitor. Some team PM tools (Monday, Wrike) have rudimentary AI planning. | Particularly valuable for personal project management — solo users don't have a PM to structure work. |
| **VectorDB semantic search** | Find tasks by meaning, not just keywords. "that thing about the API" finds "Implement REST endpoint authentication." | High | No competitor has this. All use keyword search only. | Genuine differentiator. Also enables dedup detection — "You already have a similar task in Project X." |
| **Semantic deduplication** | AI detects when a new task is semantically similar to existing tasks across projects. | High | No competitor. | Prevents the common problem of duplicate tasks scattered across contexts/projects. Alert user: "This looks similar to [existing task]." |
| **AI memory / context** | VectorDB stores past decisions, patterns, and user preferences. AI suggestions improve over time. | Very High | No competitor. | Long-term play. "Last time you broke down a 'build X' task, you included testing and documentation phases." |
| **Local-first with file sync** | No cloud account required. Data on user's device. iCloud/Syncthing for sync. | High | Everdo (local-first, optional self-hosted sync). Things 3 (iCloud only). Others require cloud accounts. | Privacy differentiator. Resonates with Linux users especially. |
| **MCP architecture** | AI agents can interact with task data via Model Context Protocol. External tools can read/write tasks. | High | No task manager competitor has this. MCP is emerging (2025-2026). | Forward-looking. Enables agentic workflows — coding assistants can add tasks, AI agents can query project status. |
| **BYO API key + local model fallback** | User brings their own OpenAI/Anthropic key. Ollama for offline. No subscription for AI features. | Medium | No competitor. AI task managers all use their own hosted inference. | Cost and privacy advantage. User controls their AI provider. Offline via Ollama when no internet. |
| **Wunderlist-inspired warm design** | Friendly, approachable, themeable. Counter to OmniFocus's clinical look and Todoist's corporate feel. | Medium | Things 3 is the design benchmark but Apple-only. Wunderlist is dead. | Emotional differentiator. People loved Wunderlist's personality. This design philosophy is unoccupied in GTD-specific apps. |

### Anti-Features

Features commonly requested but actively harmful. Build these = lose focus or damage UX.

| Anti-Feature | Why Avoid | What to Do Instead | Who Has It (and suffers) |
|-------------|-----------|-------------------|------------------------|
| **Kanban / Board views** | Per PROJECT.md, lists only. Board views add complexity, split the UI paradigm, and dilute list-based GTD workflow. | Excellent list views with grouping, sorting, and filtering. | Todoist (boards added but rarely used), TickTick (board view). Things 3 wisely avoids boards. |
| **Collaboration / Team features** | Sharing tasks, assigning to others, comments threads. This is a personal GTD tool. Collaboration features distort the solo workflow and massively increase complexity (permissions, notifications, conflict resolution). | "Waiting For" list tracks delegated items without needing multi-user. For team needs, export/integrate with team tools. | Todoist (big focus), Asana, ClickUp. OmniFocus wisely avoids this. |
| **Time tracking / Pomodoro** | Built-in timers add UI clutter and compete for attention. Pomodoro is a separate methodology from GTD. | Integrate with external time tracking tools via API/MCP. Focus on task completion, not time measurement. | TickTick (built-in Pomodoro), various apps. Clutters the core experience. |
| **Habit tracking** | Recurring habits (drink water, exercise) are not GTD tasks. Mixing them confuses the inbox and action lists. | Keep recurring tasks for GTD-style recurrence (weekly review, pay bills). Don't add streak tracking or habit-specific UX. | TickTick (habit tracker), Habitica. These are different tools. |
| **Calendar view** | Full calendar with time-blocking is a different paradigm. GTD is about contexts and next actions, not scheduling every hour. | Show due dates in a "upcoming" view. Calendar integration (read-only) to see tasks alongside calendar events is fine. Full calendar is not. | TickTick (calendar), Todoist (calendar view, paid). Things 3 has no calendar — works well without it. |
| **Infinite task nesting** | Deep hierarchies (5+ levels) make navigation nightmarish and hide tasks. Maxim Dorofeev's critique: "custom task hierarchies" are one of the most harmful features in todo apps. | Maximum 2 levels: Project → Task → Subtask. This matches GTD (Project → Next Actions). Deeper nesting = the project isn't decomposed properly. | OmniFocus (infinite nesting — power users love it, most get lost). |
| **Custom fields / Properties** | Adding custom metadata fields (priority numbers, effort estimates, custom dropdowns) bloats the data model and creates analysis paralysis. | Predefined, opinionated fields: title, notes, context, due date, Eisenhower quadrant, energy level, time estimate. Tags for everything else. | Notion (infinite customization), Asana (custom fields). Too much flexibility = no system. |
| **Gantt charts / Timeline views** | Project management visualization overkill for personal GTD. Adds massive UI complexity. | Simple dependency indicators ("blocked by X"). Show project progress as a completion percentage. | Team tools (Monday, Asana, Wrike). Not appropriate for personal task management. |
| **Web version** | Per PROJECT.md, desktop-only. Web apps compromise offline capability, native feel, and performance. | Excellent native desktop app. File-level sync means data is accessible without a web app. | Todoist (web-first), Nirvana (web-only). |
| **Gamification / Points / Streaks** | Productivity scores and karma points shift focus from doing work to gaming the system. Todoist's karma system is widely criticized as distracting. | Simple completion statistics if desired. No streaks, no scores, no leaderboards. | Todoist (karma/productivity scores), Habitica (full gamification). |
| **Email integration / "Email to task"** | Building email parsing is a rabbit hole. Every email client is different. Maintenance nightmare. | AI smart capture handles pasted text from any source including email. Users paste, AI extracts. No email integration needed. | Todoist (email forwarding), OmniFocus (Mail Drop). |

## Feature Dependencies

Critical ordering — what must exist before other features work.

```
Core Data Model (tasks, projects, tags)
├── Quick Capture / Inbox
│   └── Inbox Processing Workflow (clarify)
│       └── Context assignment
│       └── Eisenhower quadrant assignment
│       └── Project assignment
│       └── Someday/Maybe routing
├── Task CRUD (create, read, update, delete)
│   ├── Due dates + Recurring tasks
│   ├── Subtasks
│   ├── Notes/descriptions
│   └── Task completion + Logbook
├── Projects
│   ├── Next Action surfacing (per project)
│   ├── Project progress tracking
│   └── Areas of Responsibility (project grouping)
├── Contexts (as first-class entity)
│   └── Context-filtered views
│       └── Eisenhower ranking within context view ← CORE INNOVATION
├── Search (keyword)
│   └── VectorDB semantic search (requires embedding pipeline)
│       └── Semantic deduplication
├── File-level sync
│   └── Conflict resolution
├── VectorDB infrastructure
│   ├── Semantic search
│   ├── Dedup detection
│   └── AI memory/context
└── LLM integration (BYO API key + Ollama)
    ├── AI smart capture (paste → tasks)
    ├── AI task breakdown (project → subtasks)
    ├── AI review assistant (stale detection, re-prioritization)
    ├── AI project planning
    └── MCP server (external agent access)
```

**Key dependency insight:** The core GTD pipeline (capture → clarify → organize → engage) must work perfectly WITHOUT AI. AI enhances each step but is not required for any step. This means the GTD foundation ships first, AI layers on top.

## MVP Definition

### Launch With (v1) — "GTD That Works"

The minimum product that a GTD practitioner would switch to. Every feature below is table stakes for the target audience.

1. **Inbox + Quick Capture** — Global hotkey, natural language date parsing, instant task creation
2. **Inbox Processing Workflow** — Guided clarify step: actionable? → next action / project / someday-maybe / reference / trash
3. **Projects** — Create, list, nest tasks within, track completion
4. **Contexts** (first-class) — @computer, @home, @errands, @phone, etc. Filter all views by context
5. **Eisenhower quadrant assignment** — Each task gets urgent/important flags. Context views rank by quadrant
6. **Context + Eisenhower hybrid view** — THE differentiating feature. Ship from day one or it's just another task app
7. **Due dates + Start/Defer dates** — Tasks hidden until defer date arrives
8. **Recurring tasks** — Natural language: "every Monday," "first of month," "every 2 weeks"
9. **Subtasks** — One level below tasks. Checklists within tasks
10. **Tags** — Flexible secondary categorization beyond contexts
11. **Notes/descriptions** — Markdown support for task details
12. **Next Action surfacing** — Auto-identify or mark next action per project
13. **Someday/Maybe list** — Dedicated parking lot, separate from active work
14. **Waiting For list** — Track delegated items with who/when
15. **Areas of Responsibility** — Top-level grouping for projects (Work, Home, Health, etc.)
16. **Search** — Full-text keyword search across all tasks and notes
17. **Keyboard shortcuts** — Comprehensive, covering all core actions
18. **Drag and drop** — Reorder and reorganize tasks
19. **Dark mode + Warm theme** — Wunderlist-inspired design from launch
20. **Data export** — JSON export of all user data
21. **File-level sync** — iCloud (macOS) and Syncthing (Linux) support
22. **Undo** — Multi-level undo for all destructive actions
23. **Notifications** — OS-native reminders for due tasks
24. **Logbook / Completed archive** — View completed tasks, sense of progress

### Add After Validation (v1.x) — "AI-Powered GTD"

Ship after core GTD loop is proven solid. Each feature builds on the foundation.

1. **VectorDB integration** — Embedding pipeline for tasks/projects
2. **Semantic search** — Find by meaning, replace keyword search as primary
3. **Semantic dedup detection** — "You already have a similar task" warnings
4. **AI smart capture** — Paste unstructured text → extracted tasks with metadata
5. **AI task breakdown** — Select a vague task → generate GTD-compliant subtasks
6. **AI review assistant** — Flag stale tasks, suggest re-prioritization, find blocked items
7. **Basic review view** — Show all projects for weekly review walkthrough
8. **Conflict resolution UI** — For sync conflicts (file-level sync edge cases)
9. **Energy level tags** — High/Medium/Low energy per task (GTD engagement criteria)
10. **Time estimate** — Quick estimate per task for "I have 15 minutes, what can I do?"

### Future Consideration (v2+) — "AI-Native Productivity"

Features that are ambitious, valuable, but not critical for initial adoption.

1. **AI project planning** — Goal → structured project with phases, milestones, risks
2. **AI memory / persistent context** — VectorDB-stored patterns improve suggestions over time
3. **MCP server** — External AI agents can read/write task data
4. **Graph DB relationships** — Visualize dependencies, cross-project connections
5. **Advanced review workflow** — Guided weekly review with AI prompts per project
6. **Template projects** — Save project structures as reusable templates
7. **Focus mode** — Filter to one context + Eisenhower Q2 (important not urgent) for deep work
8. **Custom filters / Smart lists** — Saved filter combinations (like OmniFocus perspectives)
9. **Natural language task editing** — "Move this to @home and set due Friday" via text command
10. **Plugin / Extension system** — Community extensions for niche workflows
11. **Import from Todoist/OmniFocus** — Migration tools to reduce switching cost

## Feature Prioritization Matrix

| Feature | User Impact | Build Effort | Strategic Value | Priority |
|---------|-----------|-------------|----------------|----------|
| Inbox + Quick Capture | Critical | Low | Foundation | P0 |
| Inbox Processing (Clarify) | Critical | Medium | GTD differentiator | P0 |
| Projects + Tasks CRUD | Critical | Medium | Foundation | P0 |
| Contexts (first-class) | Critical | Low | GTD differentiator | P0 |
| Context + Eisenhower view | High | High | Core innovation | P0 |
| Due dates / Defer dates | Critical | Medium | Table stakes | P0 |
| Recurring tasks | High | Medium | Table stakes | P0 |
| Keyboard shortcuts | High | Medium | Power user retention | P0 |
| Search (keyword) | High | Low | Table stakes | P0 |
| Dark mode / Theming | Medium | Low | Visual identity | P0 |
| File-level sync | High | High | Privacy differentiator | P0 |
| Subtasks | High | Low | Table stakes | P1 |
| Tags | Medium | Low | Flexibility | P1 |
| Someday/Maybe list | High | Low | GTD essential | P1 |
| Waiting For list | Medium | Low | GTD essential | P1 |
| Next Action surfacing | High | Medium | GTD core mechanic | P1 |
| Areas of Responsibility | Medium | Low | Organization | P1 |
| Notes/descriptions | Medium | Low | Table stakes | P1 |
| Drag and drop | Medium | Medium | Usability | P1 |
| Undo | High | Medium | Safety net | P1 |
| Logbook | Low | Low | Satisfaction | P1 |
| Notifications | Medium | Medium | Reminders | P1 |
| Data export | Medium | Low | Trust/freedom | P1 |
| VectorDB + Semantic search | High | High | Differentiator | P2 |
| AI smart capture | High | High | Differentiator | P2 |
| AI task breakdown | High | High | Differentiator | P2 |
| AI review assistant | Medium | High | Differentiator | P2 |
| Semantic dedup | Medium | High | Differentiator | P2 |
| Review workflow | Medium | Medium | GTD completeness | P2 |
| AI project planning | Medium | Very High | Aspirational | P3 |
| MCP server | Medium | High | Ecosystem play | P3 |
| AI memory / context | Low | Very High | Long-term | P3 |
| Graph DB relationships | Low | Very High | Experimental | P3 |

## Competitor Feature Analysis

### Feature Matrix

| Feature | OmniFocus 4 | Things 3 | Todoist | TickTick | Nirvana | Everdo | GTG |
|---------|------------|---------|--------|---------|---------|-------|-----|
| **Platform** | Apple only | Apple only | All platforms | All platforms | Web + mobile | All desktop + mobile | Linux (GNOME) |
| **GTD Inbox** | Native | Inbox view | Inbox project | Inbox | Native | Native | Basic |
| **Contexts** | Tags (contexts) | Tags | Labels | Tags | Contexts (native) | Contexts (native) | Tags |
| **Next Actions** | Perspective-based | Implicit (first task) | Manual | Manual | Next list (native) | Next list (native) | Workview |
| **Someday/Maybe** | Custom perspective | Someday list | Manual project | Manual | Someday list (native) | Someday list (native) | Not explicit |
| **Waiting For** | Tag-based | Tag-based | Label-based | Tag-based | Native list | Native list | Not explicit |
| **Defer/Start dates** | Defer + Planned + Due | When + Deadline | Due date only | Start + Due | Scheduled + Due | Start + Due | Due date only |
| **Review support** | Review perspective | No | No | No | Partial | No | No |
| **Areas** | Folders | Areas (native) | Not native | Folders | Areas (native) | Areas (native) | Not native |
| **Recurring tasks** | Sophisticated | Good | Excellent (NLP) | Good | Basic | Good | Basic |
| **Subtasks** | Infinite nesting | Headings + checklists | 1 level | Multi-level | 1 level + checklists | Multi-level | Subtasks |
| **Natural language** | No | Basic | Excellent | Good | No | No | No |
| **Eisenhower Matrix** | No | No | No (priority 1-4) | Yes (dedicated view) | No | No | No |
| **AI features** | No | No | Basic (AI assistant) | No | No | No | No |
| **Semantic search** | No | No | No | No | No | No | No |
| **Offline** | Full | Full | Limited | Full | No (web) | Full | Full |
| **Privacy/Local-first** | iCloud sync | iCloud sync | Cloud required | Cloud required | Cloud required | Local-first (optional sync) | Local |
| **Price model** | $10/mo or $150 one-time | $80 one-time (Mac+iOS+iPad) | Free tier / $5/mo | Free tier / $3/mo | Free tier / $5/mo | Free / $30 one-time Pro | Free (open source) |
| **Linux support** | No | No | Yes (Electron) | Yes | Web only | Yes (Electron) | Yes (native GTK) |

### Competitor Deep Dives

**OmniFocus 4** — The GTD gold standard. Most powerful perspectives system, deepest GTD compliance. But Apple-only, complex UI, steep learning curve, expensive. Recent 4.7 update added Planned dates (separate from Defer and Due — 3 date types). Mutually exclusive tags are new. No AI, no semantic search, no Linux. Key takeaway: *steal the GTD rigor, avoid the complexity.*

**Things 3** — Design benchmark. Beautiful, fast, focused. Areas + Projects + Headings structure is elegant. But Apple-only, no collaboration, no advanced filtering, no GTD contexts (just tags), no AI. Hasn't had a major update in years. Key takeaway: *steal the design sensibility and "calm" UX. Their restraint is instructive — they ship less, better.*

**Todoist** — Best cross-platform reach, excellent natural language input, strongest integrations ecosystem (80+). But not truly GTD — no contexts, no next actions, no someday/maybe. Priority system is just P1-P4 numbers, not Eisenhower. Recent AI assistant is basic. Key takeaway: *steal the natural language parsing quality and the "capture anywhere" friction level.*

**TickTick** — Most feature-complete all-in-one: tasks + calendar + Pomodoro + habits + Eisenhower Matrix. Eisenhower view is a proper 4-quadrant grid. But GTD support is weak — no inbox processing, no contexts, no next actions, no defer dates. Feature bloat is a risk for users who want focus. Key takeaway: *TickTick proves Eisenhower Matrix UI works. Study their 4-quadrant view. Avoid their kitchen-sink approach.*

**Nirvana** — Purest GTD implementation besides OmniFocus. Native Next/Waiting/Scheduled/Someday lists, Areas, Contexts. Filter by context + time + energy. But web-only, no desktop app, no AI, dated UI, slow development. Key takeaway: *Nirvana's GTD model is the closest to what TaskGTD should build. Study their data model carefully (Next, Later, Scheduled, Someday as first-class states).*

**Everdo** — Best Linux-native GTD option currently. Local-first, privacy-focused, good GTD compliance (projects, next actions, contexts, areas, someday/maybe, waiting for). Electron-based. But no AI, no semantic search, basic search, small community. Key takeaway: *Everdo is the direct competitor on Linux. TaskGTD must exceed it in every dimension — AI, design, and search are the levers.*

**Getting Things GNOME (GTG)** — Open-source, GTK-native, flexible tagging, subtasks. But very basic, no GTD-specific workflow, no contexts, no Someday/Maybe, minimal development activity. CalDAV sync added in 0.6. Key takeaway: *not a real competitor. GTG is a basic task list, not a GTD system. It validates that Linux users want task management but shows the gap.*

### Competitive Positioning Summary

```
                    More GTD-Pure
                         │
              OmniFocus ─┤
                Nirvana ─┤
                 Everdo ─┤
                         │
    ┌────────────────────┼────────────────────┐
    │ Simpler            │          Feature-rich│
    │                    │                     │
    │        Things 3 ───┤── Todoist           │
    │                    │                     │
    │             GTG ───┤── TickTick          │
    │                    │                     │
    └────────────────────┼────────────────────┘
                         │
                    Less GTD-Pure

TaskGTD target position: Top-right quadrant — GTD-pure AND feature-rich (via AI),
with the warm design sensibility of Things 3.
```

**The gap TaskGTD fills:**
- No GTD app has AI task decomposition or semantic search
- No GTD app combines contexts with Eisenhower ranking
- No GTD desktop app targets Linux with a polished, warm design
- No privacy-first GTD app has AI capabilities (BYO key makes this possible)
- Everdo is the only real Linux GTD competitor, and it has no AI, basic search, and a utilitarian design

## Sources

### HIGH Confidence (Context7 / Official Documentation)
- OmniFocus 4 Reference Manual: https://support.omnigroup.com/documentation/omnifocus/universal/4.8.5/en/welcome/ — Comprehensive feature reference
- OmniFocus 4.7 release notes (Planned Dates, Mutually Exclusive Tags): https://learnomnifocus.com/omnifocus-4-7-planned-dates-mutually-exclusive-tags-repeat-limits/
- Todoist Features page: https://www.todoist.com/features — Official feature listing
- Todoist 2025 Changelog: https://www.todoist.com/help/articles/changelog-entries-from-2025-SsEIOCtjK
- TickTick Features: https://ticktick.com/?language=en_US — Official feature listing
- Nirvana Quick Guide: https://help.nirvanahq.com/category/quick-guide/ — Official GTD workflow
- Nirvana Next Actions: https://help.nirvanahq.com/category/getting-more-from-nirvana/find-your-next-action/
- Everdo Snap / Documentation: https://snapcraft.io/everdo, https://everdo.net/docs/getting-started/
- Getting Things GNOME features: https://snapcraft.io/install/getting-things-gnome/debian

### MEDIUM Confidence (Reviews, verified by multiple sources)
- Asian Efficiency Best GTD Apps 2026: https://www.asianefficiency.com/technology/best-gtd-apps/ — Updated Feb 2026
- ToolFinder Best GTD Apps 2026: https://toolfinder.co/best/gtd-task-management-apps — Updated Feb 2026
- PCMag Things 3 Review: https://au.pcmag.com/productivity/95231/things-3 — Updated May 2025
- PCMag Todoist Review: https://me.pcmag.com/en/productivity-products/3513/todoist — Updated Feb 2025
- OmniFocus Review 2026 (Merazoo): https://merazoo.com/omnifocus-review-2026/
- Things 3 Review (Digital PM): https://thedigitalprojectmanager.com/tools/things-3-review/
- TickTick Review (Digital PM): https://thedigitalprojectmanager.com/tools/ticktick-review/

### LOW Confidence (single source, unverified)
- Task manager abandonment rates (73% within 30 days): https://taskfire.io/ — Single source claim
- Maxim Dorofeev on anti-features in todo apps: https://medium.com/@maxim.dorofeev/ — Opinion piece but well-reasoned
- Todoist GTD methodology guide: https://www.todoist.com/productivity-methods/getting-things-done — Marketing content

### GTD Methodology References
- GTD Complete Guide 2026 (Productivity Stack): https://productivitystack.io/guides/getting-things-done-guide/
- GTD Next Actions guide (Super Productivity): https://super-productivity.com/blog/gtd-next-actions-guide/
- Someday/Maybe management (FacileThings): https://facilethings.com/blog/en/someday-maybe-under-control
- MyLifeOrganized GTD Guide: https://www.mylifeorganized.net/articles/getting-things-done.shtml
