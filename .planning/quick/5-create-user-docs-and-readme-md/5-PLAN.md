---
phase: quick-5
plan: 1
type: execute
wave: 1
depends_on: []
files_modified:
  - docs/USER_GUIDE.md
  - docs/KEYBOARD_SHORTCUTS.md
  - README.md
autonomous: true
requirements: []

must_haves:
  truths:
    - "A new user reading README.md understands what TaskGTD is, how to build/run it, and where to find detailed docs"
    - "User docs cover every major feature area: GTD pipeline, contexts + Eisenhower, habits, focus mode, weekly review, sync, and settings"
    - "Keyboard shortcuts are documented with all available shortcuts grouped by category"
  artifacts:
    - "docs/USER_GUIDE.md — comprehensive user guide covering all features"
    - "docs/KEYBOARD_SHORTCUTS.md — complete keyboard shortcut reference"
    - "README.md — professional project README replacing the default Flutter boilerplate"
  key_links:
    - "README.md links to docs/USER_GUIDE.md and docs/KEYBOARD_SHORTCUTS.md"
---

<objective>
Create user-facing documentation and a proper README.md for TaskGTD.

Purpose: The current README.md is default Flutter boilerplate. The app has shipped 15 phases of features across 3 milestones with no user documentation. Users need a clear entry point (README) that describes what the app is, how to build/run it, and links to detailed feature documentation.

Output: docs/USER_GUIDE.md, docs/KEYBOARD_SHORTCUTS.md, updated README.md
</objective>

<execution_context>
@/home/cam/.config/oc/get-shit-done/workflows/execute-plan.md
@/home/cam/.config/oc/get-shit-done/templates/summary.md
</execution_context>

<context>
@.planning/PROJECT.md
@pubspec.yaml
@lib/features/ (directory listing — feature modules)
@lib/core/ (directory listing — core modules)
</context>

<tasks>

<task type="auto">
  <name>Task 1: Create user documentation in docs/</name>
  <files>docs/USER_GUIDE.md, docs/KEYBOARD_SHORTCUTS.md</files>
  <action>
Create `docs/` directory and write two documentation files:

**docs/USER_GUIDE.md** — Comprehensive user guide covering:

1. **Overview** — What TaskGTD is (GTD desktop task manager for Linux/macOS, local-first, file-sync)
2. **GTD Pipeline** — Capture (quick add, Ctrl+N, natural language dates), Clarify (inbox triage, GTD decision tree), Organize (projects, areas, contexts, tags)
3. **Engage: Context + Eisenhower** — The core innovation: contexts filter what's available, Eisenhower ranks what you should do. Next Actions unified view. Deferred task reveal.
4. **Energy & Time Filtering** — Energy levels (High/Med/Low), time estimates, triple filter (context × energy × time), "show all" reset, null values pass through
5. **Habit Tracking** — Creating habits, daily completions, compassionate streaks with grace periods, heatmap visualization, habit-task bridge
6. **Focus Mode** — Starting a session (duration presets), energy-aware task suggestions, single-task view, countdown timer, pause/resume, session summary
7. **Weekly Review** — 5-step guided wizard (empty inbox → review next actions → review projects → review waiting for → review someday/maybe), dashboard, streak tracking, project health
8. **Sync** — File-level sync via iCloud (macOS) or Syncthing (Linux), no server needed, CRDT conflict resolution, enable/disable in Settings
9. **Settings** — Appearance (theme, density), Workflow (defaults, review day, habit grace), Sync (directory, enable/disable), About
10. **Search** — Global keyword search (Ctrl+/)
11. **Batch Operations** — Multi-select (Ctrl+click, Shift+click range, Ctrl+A), batch actions (complete, delete, move, priority, energy), single undo per batch

Keep tone friendly and practical. Use headers, bullet points, and short paragraphs. No screenshots (this is a markdown doc). Reference keyboard shortcuts where relevant but point to the dedicated shortcuts doc for the full list.

**docs/KEYBOARD_SHORTCUTS.md** — Complete shortcut reference grouped by category:

- **Global** — Ctrl+N (quick capture), Ctrl+/ (search), Ctrl+Z (undo), ? (shortcuts reference)
- **Navigation** — Sidebar section shortcuts
- **Task Management** — Enter/F2 (inline edit), Delete, complete, priority, right-click menu
- **Focus Mode** — Start, pause/resume, end session
- **Weekly Review** — PgUp/PgDown between steps, Enter to mark complete, Escape to exit
- **Batch Operations** — Ctrl+Click (toggle select), Shift+Click (range select), Ctrl+A (select all), Escape (clear selection)

Source shortcut data from the existing keyboard shortcuts panel implementation. Read `lib/features/shell/` and search for `LogicalKeyboardKey` or `SingleActivator` references to capture the actual shortcuts defined in code.
  </action>
  <verify>Confirm both files exist, are non-empty, and contain all major section headers: `ls -la docs/ && head -100 docs/USER_GUIDE.md && head -50 docs/KEYBOARD_SHORTCUTS.md`</verify>
  <done>docs/USER_GUIDE.md covers all 11 feature areas with practical descriptions. docs/KEYBOARD_SHORTCUTS.md lists all shortcuts grouped by category. Both are well-formatted markdown.</done>
</task>

<task type="auto">
  <name>Task 2: Replace README.md with proper project README</name>
  <files>README.md</files>
  <action>
Replace the default Flutter boilerplate README.md with a professional project README containing:

1. **Title + tagline** — "TaskGTD" with a one-line description: "A cross-platform desktop GTD task manager with Context + Eisenhower hybrid views, CRDT sync, habit tracking, and focus mode."
2. **Features** — Bullet list of key features:
   - Full GTD pipeline (Capture → Clarify → Organize → Engage)
   - Context × Energy × Time × Eisenhower priority filtering (the differentiator)
   - Habit tracking with compassionate streaks
   - Time-boxed focus mode with energy-aware task suggestions
   - Weekly review guided wizard + dashboard
   - File-level CRDT sync (iCloud / Syncthing — no server)
   - Local-first, privacy-preserving (all data stays on your device)
   - Warm, Wunderlist-inspired visual design with dark/light themes
   - Keyboard-first with comprehensive shortcuts
3. **Platforms** — Linux and macOS (Flutter desktop)
4. **Getting Started** — Prerequisites (Flutter SDK ≥ 3.11, Dart), clone, `flutter pub get`, `flutter run -d linux` / `flutter run -d macos`
5. **Build** — `flutter build linux` / `flutter build macos`
6. **Documentation** — Links to `docs/USER_GUIDE.md` and `docs/KEYBOARD_SHORTCUTS.md`
7. **Tech Stack** — Flutter, Drift (SQLite), CRDT sync, Riverpod, Freezed, go_router, flex_color_scheme
8. **License** — TBD / placeholder (or check if LICENSE file exists)

Keep it concise — README is the entry point, not the full docs. Point to docs/ for details.
  </action>
  <verify>Confirm README.md exists, is non-empty, and no longer contains "A new Flutter project" boilerplate: `head -30 README.md && ! grep -q "A new Flutter project" README.md && echo "OK"`</verify>
  <done>README.md is a professional project README with features, getting started, and links to docs/. No boilerplate remains.</done>
</task>

</tasks>

<verification>
- `docs/USER_GUIDE.md` exists and covers all major features
- `docs/KEYBOARD_SHORTCUTS.md` exists with categorized shortcut tables
- `README.md` describes TaskGTD accurately with features, setup, and doc links
- No default Flutter boilerplate remains in README.md
- All internal links between README and docs/ are correct relative paths
</verification>

<success_criteria>
- A new user landing on the repo understands what TaskGTD is within 30 seconds of reading README.md
- A user looking for how to use a specific feature can find it in the user guide
- All keyboard shortcuts are documented in one discoverable location
- README links to docs/ for detailed information
</success_criteria>

<output>
After completion, create `.planning/quick/5-create-user-docs-and-readme-md/5-SUMMARY.md`
</output>
