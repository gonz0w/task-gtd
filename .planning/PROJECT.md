# TaskGTD

## What This Is

A cross-platform desktop task and project manager built on GTD (Getting Things Done) methodology, targeting Linux and macOS. Think Wunderlist's warmth and approachability married to a rigorous GTD workflow pipeline, with deep AI integration for task breakdown, smart capture, and project planning. Built with Flutter, local-first with file-level sync.

## Core Value

Every task flows through a real GTD pipeline — Capture, Clarify, Organize, Engage — so nothing falls through the cracks and you always know what to do next in your current context.

## Current Milestone: v1.2 Daily Driver

**Goal:** Make the app viable for daily use — add GTD workflow features (energy, time, habits, focus), consolidate all settings, and polish rough UX edges so it feels complete enough to use as a primary task manager.

**Target features:**
- Energy levels (high/medium/low) and time estimates on tasks, with context-aware filtering
- Habit tracking with streaks and recurring task improvements
- Time-boxed focus mode: pick duration, see fitting tasks, countdown timer
- Comprehensive settings page: sync config, review day, theme, density — all in one place
- Sync enable/disable UI (deferred from v1.0 Phase 4)
- UX polish: inline task editing, navigation improvements, right-click menus, batch operations
- Visual consistency pass across remaining rough views

## Requirements

### Validated

<!-- Shipped and confirmed valuable. v1.0 milestone. -->

- [x] Full GTD pipeline: Inbox capture → Clarify (actionable?) → Organize (contexts/lists) → Engage (surface next actions)
- [x] Eisenhower matrix priority ranking within context-filtered views (context narrows, Eisenhower ranks)
- [x] Projects as folder/grouping of tasks with basic project management (dependencies, structure)
- [x] List-based UI only — no kanban boards
- [x] Wunderlist-inspired visual design: friendly, warm, themeable, approachable
- [x] File-level sync: iCloud on macOS, Syncthing cross-platform, self-hosted storage option
- [x] Flutter desktop app targeting Linux and macOS (no web version)
- [x] Search, theming (dark/light), keyboard shortcuts, multi-level undo
- [x] GTD Weekly Review: guided wizard + dashboard mode for the Reflect stage
- [x] Visual polish: transitions, motion, page animations, completion effects
- [x] Component warmth: warm amber theme, WarmthTheme extension, Wunderlist aesthetic
- [x] Layout & spacing consistency with density tokens

### Active

<!-- Current scope. Building toward these. -->

- [ ] Energy levels and time estimates on tasks with context-aware filtering
- [ ] Habit tracking with streaks and recurring task improvements
- [ ] Time-boxed focus mode with duration selection and countdown
- [ ] Comprehensive settings page with all configuration in one place
- [ ] Sync enable/disable UI
- [ ] UX polish: inline editing, navigation, right-click menus, batch operations
- [ ] Visual consistency pass across remaining views

### Out of Scope

<!-- Explicit boundaries. Includes reasoning to prevent re-adding. -->

- Web version — desktop-only by design, no browser deployment
- Mobile app — desktop-first, mobile deferred to future
- Kanban/board views — lists only, per user preference
- Cloud-hosted sync backend — no SaaS server, file-level sync only
- Windows support — Linux and macOS are primary targets
- AI features (smart capture, task breakdown, review assistant) — deferred to v2.0
- VectorDB / semantic search — deferred to v2.0
- MCP agent integration — deferred to v2.0
- Energy levels / time estimates — deferred to future milestone
- In-app conflict resolution UI — auto-resolution only in v1.x

## Context

- **GTD + Eisenhower hybrid:** GTD contexts filter what's available (what CAN you do), Eisenhower quadrants rank within that filtered set (what SHOULD you do). This is the core UX innovation — most GTD apps ignore priority, most priority apps ignore context.
- **Inspirations:** Todoist (functional density), Wunderlist (warmth and approachability), Things 3 (polish). The visual target is Wunderlist's friendly aesthetic with GTD's workflow rigor.
- **AI is load-bearing:** Not a feature bolt-on. AI handles task decomposition, messy input parsing, review intelligence, and project planning. The MCP architecture makes AI capabilities extensible.
- **Sync without servers:** File-level sync (iCloud, Syncthing) means the data format must be conflict-resilient. CRDTs or operational transforms may be needed. No user accounts, no authentication server.
- **VectorDB role:** Semantic search across tasks/projects (find by meaning, not keywords), duplicate detection (similar tasks across projects), and persistent AI memory (past decisions inform future suggestions).

## Constraints

- **Platform**: Flutter desktop — Linux and macOS primary targets
- **Data storage**: Local-first, file-level sync (no backend server)
- **LLM access**: BYO API key model — no hosted inference costs
- **Privacy**: All data stays on user's device or their own sync infrastructure
- **UI paradigm**: Lists only, no kanban/board views

## Key Decisions

<!-- Decisions that constrain future work. Add throughout project lifecycle. -->

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Flutter for GUI | Cross-platform Linux+macOS from single codebase, native rendering, good desktop support | — Pending |
| Context-first then Eisenhower | GTD contexts filter availability, Eisenhower ranks within — combines both methodologies cleanly | — Pending |
| File-level sync (iCloud/Syncthing) | No backend server to maintain, privacy-preserving, user controls their data | — Pending |
| BYO API key + local fallback | No LLM hosting costs, user choice of provider, offline capability via Ollama | — Pending |
| VectorDB for semantic layer | Enables semantic search, dedup, and AI memory without external services | — Pending |
| Graph DB — deferred to research | Potentially useful for dependencies/relationships but may be overkill — let research evaluate | — Pending |

---
*Last updated: 2026-03-08 after milestone v1.2 definition*
