# Intent: TaskGTD

## Objective

A desktop GTD task manager that combines rigorous workflow methodology with AI-powered intelligence, so nothing falls through the cracks and you always know what to work on next.

## Desired Outcomes

- **DO-01 [P1]**: GTD pipeline works end-to-end — Capture, Clarify, Organize, Engage flows seamlessly with zero friction
- **DO-02 [P1]**: AI makes tasks actionable — task breakdown, smart capture, review assistance, and project planning are genuinely useful, not gimmicky
- **DO-03 [P1]**: ~~Context + Eisenhower surfacing~~ — ACHIEVED v1.0. Context-filtered views with Eisenhower quadrant ranking shipped in Phase 3
- **DO-04 [P2]**: ~~Warm approachable design~~ — ACHIEVED v1.1. Warm amber theme, WarmthTheme extension, component polish shipped in Phases 6-7
- **DO-05 [P2]**: Cross-platform parity — Linux and macOS feel equally native and polished
- **DO-06 [P2]**: ~~Sync just works~~ — ACHIEVED v1.0. CRDT file-level sync via iCloud/Syncthing shipped in Phase 4
- **DO-07 [P1]**: Daily driver readiness — energy levels, time estimates, and habits make the app viable for real daily GTD practice
- **DO-08 [P2]**: Focus mode — time-boxed work sessions help users engage with tasks intentionally
- **DO-09 [P2]**: Complete settings — all app configuration accessible and editable in one place, including sync setup

## Success Criteria

- **SC-01**: Full GTD flow completes in under 30 seconds — capture a task, clarify it, assign context, see it surface in Engage view
- **SC-02**: AI breaks down a real project — feed a vague project idea, get useful subtasks, estimates, and structure back
- **SC-03**: Semantic search finds related tasks — VectorDB search surfaces related tasks by meaning, not just keywords
- **SC-04**: App launches and runs natively on Linux and macOS without web views or embedded browsers
- **SC-05**: User can filter tasks by energy level and available time — "I have 15 minutes and low energy" surfaces appropriate tasks
- **SC-06**: Focus session completes with timer — user picks duration, works through tasks, gets completion summary
- **SC-07**: Habits maintain streaks — daily recurring tasks with visible streak counts drive consistency

## Constraints

- **Platform**: Flutter desktop with native rendering (Skia/Impeller) — no web views, no HTML/JS inside the app
- **Performance**: Lightweight and fast — snappy UI, minimal resource usage
- **Data**: Local-first, file-level sync only (iCloud, Syncthing, self-hosted). No backend server.
- **LLM**: BYO API key with local model fallback (Ollama). No hosted inference.
- **Privacy**: All data on user's device or their own sync infrastructure
- **Tech taste**: No JavaScript or HTML in the stack — real desktop libraries only

## Users

- Productivity-focused individuals who know and practice GTD
- Power users who want AI assistance without giving up data control
- Linux and macOS desktop users who prefer native apps over web apps

## Health Metrics

- GTD flow completion time: < 30 seconds capture-to-engage
- AI task breakdown usefulness: user accepts > 70% of suggested subtasks
- Semantic search relevance: top-3 results contain the sought item > 80% of time
- App startup time: < 2 seconds cold start
- Memory usage: < 200MB baseline

---
*Captured: 2026-03-06 during project initialization*
*Updated: 2026-03-07 — marked DO-03, DO-06 as achieved for v1.1 milestone*
*Updated: 2026-03-08 — marked DO-04 achieved; added DO-07 (daily driver), DO-08 (focus), DO-09 (settings); added SC-05, SC-06, SC-07 for v1.2 milestone*
