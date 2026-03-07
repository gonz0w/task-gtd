# TaskGTD

## What This Is

A cross-platform desktop task and project manager built on GTD (Getting Things Done) methodology, targeting Linux and macOS. Think Wunderlist's warmth and approachability married to a rigorous GTD workflow pipeline, with deep AI integration for task breakdown, smart capture, and project planning. Built with Flutter, local-first with file-level sync.

## Core Value

Every task flows through a real GTD pipeline — Capture, Clarify, Organize, Engage — so nothing falls through the cracks and you always know what to do next in your current context.

## Requirements

### Validated

<!-- Shipped and confirmed valuable. -->

(None yet — ship to validate)

### Active

<!-- Current scope. Building toward these. -->

- [ ] Full GTD pipeline: Inbox capture → Clarify (actionable?) → Organize (contexts/lists) → Engage (surface next actions)
- [ ] Eisenhower matrix priority ranking within context-filtered views (context narrows, Eisenhower ranks)
- [ ] Projects as folder/grouping of tasks with basic project management (dependencies, structure)
- [ ] List-based UI only — no kanban boards
- [ ] Wunderlist-inspired visual design: friendly, warm, themeable, approachable
- [ ] AI-powered task breakdown ("Build website" → subtasks, estimates, dependencies)
- [ ] AI smart capture: paste messy text/notes, extract actionable tasks with contexts
- [ ] AI review assistant: flag stale tasks, suggest re-prioritization, detect blocked items
- [ ] AI project planning: structure projects, suggest phases, identify risks
- [ ] BYO API key for LLM providers (OpenAI, Anthropic, etc.) with local model fallback (Ollama)
- [ ] MCP (Model Context Protocol) architecture for agent integration
- [ ] VectorDB for semantic search, task deduplication, and AI memory/context
- [ ] Graph DB for relationship mapping (evaluate during research — dependencies, hierarchies, connections)
- [ ] File-level sync: iCloud on macOS, Syncthing cross-platform, self-hosted storage option
- [ ] In-app conflict resolution for sync conflicts
- [ ] Flutter desktop app targeting Linux and macOS (no web version)

### Out of Scope

<!-- Explicit boundaries. Includes reasoning to prevent re-adding. -->

- Web version — desktop-only by design, no browser deployment
- Mobile app — desktop-first, mobile deferred to future
- Kanban/board views — lists only, per user preference
- Weekly review (GTD Reflect stage) — not in v1, may add later
- Cloud-hosted sync backend — no SaaS server, file-level sync only
- Windows support — Linux and macOS are primary targets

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
*Last updated: 2026-03-06 after initial project definition*
