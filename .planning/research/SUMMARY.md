# Project Research Summary

**Project:** TaskGTD
**Domain:** GTD Desktop Task Manager with AI
**Researched:** 2026-03-06
**Confidence:** HIGH (core GTD + Flutter + SQLite), MEDIUM (AI/vector/sync integration)

<compact_summary>
TaskGTD is a local-first GTD desktop app (Linux + macOS) with AI-powered task breakdown, semantic search, and file-level sync. The core innovation is Context + Eisenhower hybrid: GTD contexts filter availability, Eisenhower ranks priority within. No competitor occupies this niche.

**Stack:** Flutter 3.38+ / Dart 3.10+ / Riverpod 3.x / Drift 2.x + SQLite / sqlite_vector 0.9.x / llm_dart 0.10.x / mcp_dart 2.0 / drift_crdt 2.2.x. Skip graph DB entirely — SQLite recursive CTEs handle all hierarchy/dependency needs.

**Architecture:** Feature-first Clean Architecture (inbox/clarify/organize/engage). GTD pipeline as finite state machine. MCP dual-role (client for LLM calls, server for agent access). Single SQLite engine for relational + vector, but separate DB files (tasks.db, vectors.db). CRDT operation-log sync over iCloud/Syncthing.

**Top pitfalls:** (1) iCloud sync is architecturally broken for app data — must design CRDT from Phase 1 or face rewrite. (2) Flutter Linux is least stable platform — budget 30%+ extra QA. (3) GTD apps die when users lose trust — zero-friction capture and explicit Clarify step are non-negotiable. (4) AI will hallucinate subtasks — suggest-not-commit pattern mandatory. (5) sqlite_vector is very new (Feb 2026) — have fallback plan. (6) Eisenhower+GTD cognitive overload — use progressive disclosure, Eisenhower as sort order not visible matrix.

**Suggested phases:** (1) Foundation — data model, database, CRDT schema, project scaffold. (2) GTD Pipeline — capture, clarify, organize, engage without AI. (3) Context+Eisenhower — the differentiating hybrid view. (4) Sync — CRDT operation log, iCloud/Syncthing, conflict resolution. (5) AI Integration — LLM providers, task breakdown, smart capture, review assistant. (6) Vector/Semantic — embedding pipeline, semantic search, dedup. (7) Polish — theming, keyboard shortcuts, notifications, export, Linux QA.

**Confidence gaps:** sqlite_vector stability (MEDIUM — very new, 0 likes, segfault reports on sqlite-vec), drift_crdt maturity (MEDIUM — 16 likes, migration limitations), iCloud sync reliability (LOW — academic paper documents fundamental flaws), llm_dart stability (LOW-MEDIUM — pre-v1, unverified publisher).
</compact_summary>

## Executive Summary

TaskGTD targets an unoccupied niche: a GTD-pure desktop app with AI capabilities, local-first architecture, and a warm Wunderlist-inspired design. Research confirms no competitor combines GTD pipeline + Eisenhower ranking + AI task breakdown + semantic search. The closest competitors are OmniFocus (Apple-only, no AI), Everdo (Linux but basic), and Nirvana (web-only, dated). The Context + Eisenhower hybrid — where GTD contexts filter *what you can do* and Eisenhower quadrants rank *what you should do* — is a genuinely novel UX pattern that should ship from day one.

The recommended stack centers on Flutter desktop with Riverpod state management and Drift/SQLite for persistence. All four research streams (stack, features, architecture, pitfalls) agree: skip a separate graph database entirely — SQLite recursive CTEs handle task hierarchies and dependency graphs at personal-task-manager scale. The unified SQLite approach (relational + vector in one engine) simplifies sync dramatically. The most critical architectural decision is designing CRDT-based sync from Phase 1: the pitfalls research documents extensive evidence (academic papers, Obsidian/Joplin/Logseq bug reports) that iCloud file sync is fundamentally unreliable for structured data, and retrofitting CRDTs onto an existing schema is effectively a rewrite.

The AI layer (LLM task breakdown, smart capture, review assistant, MCP server) is strategically important but must be additive, not foundational. The core GTD pipeline — capture, clarify, organize, engage — must work flawlessly without any AI. AI enhances each step but users must never be blocked by AI unavailability. The BYO API key + Ollama fallback model ensures zero hosting costs while maintaining offline capability.

## Key Findings

### Recommended Stack

| Technology | Purpose | Confidence | Risk |
|------------|---------|------------|------|
| **Flutter 3.38+ / Dart 3.10+** | Desktop UI framework (Linux + macOS) | HIGH | Linux stability (CP-2) |
| **Riverpod 3.x** | State management | HIGH | None significant |
| **Drift 2.x + SQLite** | Primary database, reactive streams | HIGH | None significant |
| **sqlite_vector 0.9.x** | Vector search in SQLite | MEDIUM | Very new (Feb 2026), low adoption, potential segfaults |
| **llm_dart 0.10.x** | Unified LLM API client | LOW-MEDIUM | Pre-v1, unverified publisher |
| **mcp_dart 2.0** | MCP protocol (client + server) | HIGH | None significant |
| **ollama_dart 1.2.x** | Local LLM integration | HIGH | None significant |
| **drift_crdt 2.2.x** | CRDT conflict resolution | MEDIUM | Small community (16 likes), migration limitations |
| **window_manager 0.5.x** | Window management | HIGH | Mature (1.1k likes) |
| **freezed 2.x** | Immutable data classes | HIGH | None significant |

**Key decision: No graph DB.** All four researchers agree SQLite recursive CTEs handle task dependencies and project hierarchies. Adding a graph DB would double sync complexity for no measurable benefit at personal-task-manager scale (<50K tasks).

**Fallback plan for sqlite_vector:** If it proves unstable, fall back to sqlite-vec (brute-force, works for <10K tasks) or ObjectBox (mature HNSW, but adds second DB engine).

### Expected Features

**v1 — "GTD That Works" (24 features):**
- Full GTD pipeline: Inbox + Quick Capture, Inbox Processing (Clarify), Projects, Contexts (first-class), Next Actions
- Context + Eisenhower hybrid view (core differentiator — ship from day one)
- Due dates, defer/start dates, recurring tasks, subtasks, tags, notes
- Someday/Maybe, Waiting For, Areas of Responsibility, Logbook
- Search (keyword), keyboard shortcuts, drag-and-drop, undo
- Dark mode + warm theming, data export, notifications
- File-level sync (iCloud + Syncthing), CRDT conflict resolution

**v1.x — "AI-Powered GTD" (10 features):**
- VectorDB + semantic search, semantic dedup detection
- AI smart capture, AI task breakdown, AI review assistant
- Basic review view, conflict resolution UI
- Energy level tags, time estimates

**v2+ — "AI-Native Productivity":**
- AI project planning, AI memory, MCP server, advanced review, templates, focus mode, custom filters, NLP editing, plugin system, import tools

**Anti-features (explicitly excluded):** Kanban boards, collaboration, time tracking, habit tracking, calendar view, infinite nesting, custom fields, Gantt charts, web version, gamification, email integration.

### Architecture Approach

**Pattern:** Feature-first Clean Architecture (Presentation → Domain → Data) with Riverpod state management.

**GTD as Finite State Machine:** Task states (inbox → clarified → organized → active → completed) with typed transitions. Invalid transitions are prevented at the domain level.

**Project structure:**
- `lib/features/` — inbox, clarify, organize, engage, projects, search, settings
- `lib/core/` — database, sync, AI, vector, theme, routing
- Each feature has domain/data/presentation layers

**Database strategy:** Separate SQLite files from day one:
- `tasks.db` — core task/project data (small, frequently synced)
- `vectors.db` — embeddings (large, rebuildable, infrequently synced)
- `settings.db` — user preferences
- `ai_memory.db` — AI context/history

**Sync architecture:** Custom CRDT operation log (Tonsky's file-per-device pattern). Each device writes to its own directory; file sync (iCloud/Syncthing) replicates between devices; merge engine applies CRDT resolution. Never sync the raw SQLite file.

**AI integration:** MCP dual-role — client (calling LLMs for task breakdown/capture) and server (exposing task data to external AI agents). LLM provider abstraction via llm_dart. Graceful degradation: Cloud LLM → Ollama → Cached → Manual.

### Critical Pitfalls

| ID | Pitfall | Severity | Phase Impact |
|----|---------|----------|--------------|
| **CP-1** | iCloud sync is architecturally broken for app data — academic paper documents it, Obsidian/Joplin/Logseq all have data loss issues | CRITICAL | Must design CRDT from Phase 1; retrofitting = rewrite |
| **CP-2** | Flutter Linux desktop is least stable — segfaults, blank windows, X11 freezes, snap build failures | HIGH | Budget 30%+ extra QA; test 3+ distros from first build |
| **CP-3** | GTD apps fail when users lose trust — leaky capture, vague next actions, zombie Someday/Maybe | CRITICAL | Zero-friction capture and explicit Clarify step are non-negotiable |
| **CP-4** | AI task breakdown will hallucinate subtasks — 5-30% incorrect outputs | HIGH | Suggest-not-commit pattern; never auto-create tasks |
| **UX-1** | Eisenhower + GTD creates cognitive overload | HIGH | Progressive disclosure; Eisenhower as sort order, not visible matrix |
| **PT-3** | sqlite-vec storage bloat (3.7GB for 80K rows) | MEDIUM | Separate vectors.db; periodic rebuild; 384-dim embeddings |
| **TD-1** | Single SQLite file for everything becomes unsyncable/unrecoverable | CRITICAL | Separate DB files from start |
| **SM-1** | API keys stored in plain text | HIGH | flutter_secure_storage from day one |
| **IG-4** | sqlite_vector extension loading fails per-platform | MEDIUM | Bundle pre-compiled binaries; pure-Dart fallback |
| **PT-1** | SQLite locking blocks Flutter UI | HIGH | NativeDatabase.createInBackground; WAL mode; read pools |

## Implications for Roadmap

### Suggested Phase Structure

**Phase 1: Foundation + Data Model**
*Goal:* A running Flutter desktop app with the database schema, CRDT-ready columns, and project scaffold.
*Delivers:* App launches on Linux and macOS. SQLite database created with all GTD entity tables (tasks, projects, contexts, tags, areas). CRDT metadata columns (HLC timestamps, device IDs) baked in from the start. Separate DB files for tasks vs vectors vs settings. Basic navigation shell.
*Addresses:* TD-1 (separate DBs), CP-1 (CRDT schema from day one), PT-1 (background isolates, WAL mode), CP-2 (Linux launch verification).
*Rationale:* CRDT schema must be present from the very first migration. Adding HLC columns and device IDs later requires migrating all existing data. This phase validates Flutter desktop works on both platforms before investing in features.

**Phase 2: GTD Pipeline (No AI)**
*Goal:* A complete, working GTD workflow — capture through engage — without any AI features.
*Delivers:* Quick Capture with global hotkey. Explicit Clarify step (the decision tree UI). Organize: assign contexts, projects, Eisenhower quadrant, due/defer dates, tags. Engage: view active tasks filtered by context, sorted by Eisenhower. Someday/Maybe, Waiting For, Logbook. Subtasks, recurring tasks, notes. Keyword search.
*Addresses:* CP-3 (GTD trust — the pipeline must work perfectly without AI), UX-4 (explicit Clarify step), UX-2 (inbox anxiety).
*Rationale:* Feature research emphasizes the core GTD pipeline must work without AI before layering AI on top. This is the "GTD That Works" foundation. If this phase isn't solid, nothing else matters.

**Phase 3: Context + Eisenhower Hybrid View**
*Goal:* The core UX differentiator ships and feels intuitive.
*Delivers:* Context-filtered views where Eisenhower quadrant drives sort order. Progressive disclosure — Eisenhower ranking is implicit (priority-sorted list), not an overwhelming 2×2 matrix. Default priority assignment (Q2: Important, Not Urgent). The "pick your context, see what matters" workflow.
*Addresses:* UX-1 (cognitive overload — progressive disclosure), the core innovation identified in all research.
*Rationale:* This is what makes TaskGTD different from every competitor. Must ship early to validate the hypothesis. Could be folded into Phase 2 if scope allows, but keeping separate ensures it gets the UX attention it deserves.

**Phase 4: Sync Infrastructure**
*Goal:* Two devices can edit tasks independently (including offline) and converge to a consistent state.
*Delivers:* CRDT operation log (file-per-device pattern). iCloud Drive adapter (macOS). Syncthing adapter (Linux/cross-platform). Conflict detection and auto-resolution. Conflict UI for unresolvable cases. Rolling backups of DB state.
*Addresses:* CP-1 (iCloud unreliability — CRDT merge, never sync raw SQLite), TD-4 (offline testing).
*Rationale:* Sync is the hardest technical challenge. The CRDT schema was designed in Phase 1 — this phase builds the sync engine on top. Placed before AI because sync bugs corrupt data; AI bugs just produce bad suggestions.

**Phase 5: AI Integration**
*Goal:* AI enhances every GTD step without ever blocking it.
*Delivers:* BYO API key setup wizard with validation and cost estimation. Ollama local model detection and fallback. AI smart capture (paste messy text → extracted tasks). AI task breakdown (suggest-not-commit pattern). AI review assistant (flag stale tasks, suggest re-prioritization). AI-assisted clarification suggestions. Secure API key storage.
*Addresses:* CP-4 (hallucination — suggest-not-commit), IG-1 (Ollama availability), IG-2 (API key UX), SM-1 (key security), SM-3 (privacy warnings for cloud LLM).
*Rationale:* AI features build on the working GTD pipeline from Phases 2-3. The graceful degradation chain (Cloud → Ollama → Manual) ensures the app never breaks when AI is unavailable.

**Phase 6: Semantic Search + Vector**
*Goal:* Users find tasks by meaning, not just keywords, and get warned about duplicates.
*Delivers:* Embedding pipeline (generate on task create/edit, store in vectors.db). Semantic search replacing keyword search as primary. Duplicate detection ("You already have a similar task"). Model versioning for future embedding model migration. DB size monitoring.
*Addresses:* PT-3 (vector storage bloat — separate DB, 384-dim, periodic rebuild), TD-3 (embedding model lock-in — store model ID), IG-4 (extension loading — fallback plan), PT-2 (embedding blocks UI — background isolate).
*Rationale:* Depends on AI integration (Phase 5) for embedding generation. Separated from AI phase because vector search has distinct technical risks (sqlite_vector maturity, storage management) that benefit from focused attention.

**Phase 7: Polish + Platform Hardening**
*Goal:* The app feels polished, professional, and reliable on both platforms.
*Delivers:* Wunderlist-inspired warm theming (flex_color_scheme). Comprehensive keyboard shortcuts. Drag-and-drop reordering. Multi-level undo. OS-native notifications. Data export (JSON). System tray integration. Linux multi-distro testing (Ubuntu, Fedora, Arch × X11/Wayland). AppImage/Flatpak distribution. Crash recovery. Startup time optimization.
*Addresses:* CP-2 (Linux stability — multi-distro QA), PT-4 (startup time), IG-3 (desktop plugin gaps).
*Rationale:* Polish comes last because it's applied to stable features. Linux QA is in this phase because it requires testing the complete app, not individual features.

### Phase Ordering Rationale

```
Phase 1: Foundation → Phase 2: GTD Pipeline → Phase 3: Eisenhower Hybrid
                                                        ↓
Phase 7: Polish ← Phase 6: Vector/Semantic ← Phase 5: AI ← Phase 4: Sync
```

**Why this order:**
1. **Foundation before everything** — CRDT schema must exist from the first migration
2. **GTD Pipeline before AI** — the core workflow must work perfectly without AI (feature research is emphatic on this)
3. **Eisenhower early** — the core differentiator, validates the product hypothesis before investing in sync/AI
4. **Sync before AI** — sync bugs corrupt data (catastrophic); AI bugs produce bad suggestions (recoverable)
5. **AI before Vector** — vector search depends on embedding generation which requires LLM provider infrastructure
6. **Polish last** — applied to the complete, stable feature set

### Research Flags

| Phase | Flag | Action |
|-------|------|--------|
| Phase 1 | drift_crdt migration limitations | Evaluate if custom HLC columns on plain Drift are safer than drift_crdt dependency |
| Phase 1 | Flutter Linux launch reliability | Smoke-test on 3 distros before proceeding; if launch fails, investigate immediately |
| Phase 4 | iCloud sync strategy | May need to test file-per-device pattern on actual iCloud before committing to the approach |
| Phase 5 | llm_dart stability | If pre-v1 API breaks, fall back to separate openai_dart + ollama_dart packages |
| Phase 6 | sqlite_vector maturity | If extension fails to load or segfaults, fall back to sqlite-vec (brute-force) or defer semantic search |
| Phase 6 | Vector storage growth | Monitor DB size during development; if bloat is severe, investigate binary quantization early |
| Phase 7 | Linux Wayland support | Flutter's Wayland support is improving but not guaranteed stable; X11 may be the safe default |

## Confidence Assessment

| Area | Confidence | Rationale |
|------|-----------|-----------|
| Flutter desktop (macOS) | HIGH | Stable since Flutter 3.0, used in production apps |
| Flutter desktop (Linux) | MEDIUM | Stable but documented P2 issues with X11/Wayland, GPU drivers |
| Riverpod + Drift | HIGH | Community consensus, excellent docs, battle-tested |
| SQLite for all storage | HIGH | Universal, proven, single-file simplicity |
| Skip graph DB | HIGH | All 4 research streams agree; recursive CTEs sufficient |
| GTD pipeline UX | HIGH | Well-documented methodology, clear competitor analysis |
| Context + Eisenhower hybrid | HIGH (concept), MEDIUM (UX) | Novel — no competitor does this, so no validation data |
| CRDT sync design | MEDIUM | Proven pattern (Tonsky), but drift_crdt is immature and iCloud is unreliable |
| sqlite_vector | LOW-MEDIUM | Very new (Feb 2026), 0 likes, segfault reports on related sqlite-vec |
| llm_dart | LOW-MEDIUM | Pre-v1, unverified publisher, but functional and actively maintained |
| AI task breakdown quality | MEDIUM | LLMs are capable but hallucination is documented; UX patterns can mitigate |
| MCP integration | HIGH | mcp_dart 2.0 is solid, official Flutter docs reference MCP server |
| iCloud sync reliability | LOW | Academic paper + multi-app evidence of fundamental flaws |
| File-level sync (Syncthing) | HIGH | Proven, reliable, well-understood |

### Gaps to Address

1. **sqlite_vector vs sqlite-vec real-world testing** — Need to load the extension in a Flutter desktop app on both platforms and run vector operations before committing. The Feb 2026 release date and 0 pub.dev likes are concerning.
2. **drift_crdt migration story** — drift_crdt warns about migration limitations. Need to evaluate whether custom HLC columns on plain Drift tables are more reliable than the drift_crdt abstraction.
3. **iCloud file-per-device pattern validation** — The CRDT operation log pattern is proven in theory (Tonsky), but needs testing with actual iCloud Drive behavior (eviction, throttling, conflict handling).
4. **Eisenhower UX validation** — The Context + Eisenhower hybrid is novel but unproven. Need user testing early (Phase 3) to validate the progressive disclosure approach works.
5. **Ollama model availability on Linux** — Need to verify which embedding models run well on consumer hardware (8GB RAM minimum). nomic-embed-text at 270MB may be too heavy for some users.
6. **Flutter Linux distribution strategy** — Snap has issues on non-Ubuntu. AppImage and Flatpak need evaluation as primary Linux distribution channels.

## Sources

### Stack Research
- Context7: Flutter desktop docs, Drift docs, Riverpod 3.x docs, ObjectBox docs
- pub.dev: sqlite_vector 0.9.85, llm_dart 0.10.6, mcp_dart 2.0.0, ollama_dart 1.2.0, drift_crdt 2.2.2, window_manager 0.5.1
- Community: "Best Flutter State Management 2026" (foresightmobile.com), "State of Vector Search in SQLite" (Marco Bambini)

### Feature Research
- Official docs: OmniFocus 4 Reference Manual, Todoist Features, TickTick, Nirvana Quick Guide, Everdo, GTG
- Reviews: Asian Efficiency Best GTD Apps 2026, PCMag Reviews (Things 3, Todoist), ToolFinder 2026
- GTD methodology: ProductivityStack GTD Guide, Super Productivity Next Actions Guide

### Architecture Research
- Flutter Official Architecture Guide (docs.flutter.dev)
- Context7: Riverpod, BLoC, Drift, mcp_dart (595 snippets), LangChain.dart (1178 snippets)
- sqlite-vector GitHub (sqliteai/sqlite-vector)
- Tonsky's CRDT file sync pattern (tonsky.me)
- codewithandrea.com Flutter project structure

### Pitfalls Research
- Academic: Borrill "Why iCloud Fails" (arxiv 2602.19433v2, Feb 2026), Meta HalluLens (Apr 2025), MIT CSAIL CRDT integrity (PaPoC 2022)
- Flutter tracker: #169470, #170937, #178977, #180729, #180614 (all Linux-specific)
- sqlite-vec issues: #220 (VACUUM bloat), #245 (segfault on insert)
- Community: Carlo Zottmann iCloud deep dive, "Why GTD Fails" (smartremotegigs.com), Addy Osmani on AI productivity
- App-specific: Obsidian LiveSync #553, Joplin #12777, Logseq #10499 (all iCloud sync failures)
