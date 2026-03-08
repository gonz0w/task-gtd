# Research Summary

**Project:** TaskGTD v1.2 — Daily Driver
**Domain:** Energy Levels, Time Estimates, Habit Tracking, Focus Mode, Settings, UX Polish
**Researched:** 2026-03-08
**Confidence:** HIGH

<compact_summary>
**Summary:** TaskGTD v1.2 transforms the app from a GTD organizer into a daily driver by adding the three GTD engage-time filters (energy, time available, context — already has context), habit tracking with compassionate streaks, a time-boxed focus mode that surfaces the right task for right now, comprehensive settings, and cross-cutting UX polish (inline editing, batch operations, expanded context menus). The killer differentiator is GTD-native energy × time × context filtering combined with a focus timer — no competitor does this.

**Stack additions: ZERO new dependencies.** All features build on existing Flutter/Drift/Riverpod/Freezed stack. One optional dep (audioplayers) deferred — use existing flutter_local_notifications for timer completion sound.

**Architecture:** Extend existing feature-based architecture. Two new feature modules (`lib/features/habits/`, `lib/features/focus/`), two new Drift tables (habits, habit_completions), two new columns on tasks table (energyLevel, estimatedMinutes), extended settings keys. No structural changes.

**Top pitfalls:**
1. **CRDT sync breaks cross-version** — ChangesetEngine doesn't filter unknown columns; older devices fail on newer schema changesets. Fix: make column handling defensive before adding any columns.
2. **Habit streaks reset on recurring task completion** — completeRecurringTask() creates new ID, destroying streak continuity. Fix: separate habits table with stable identity; compute streaks from completion history.
3. **Focus timer drifts when app loses focus** — Timer.periodic stops ticking on unfocused/minimized desktop windows. Fix: store absolute end DateTime, recalculate remaining on window focus-gained.

**Suggested phases:**
1. Phase 1: Data Foundation (energy/time columns + migration + CRDT sync hardening)
2. Phase 2: Filtering + Context Views (energy/time filter bar — the GTD value proposition)
3. Phase 3: Habit Tracking (tables, streaks, grace periods, habit list UI)
4. Phase 4: Focus Mode (timer, task surfacing, session flow)
5. Phase 5: Settings Consolidation (expanded settings page, sync toggle, defaults)
6. Phase 6: UX Polish (inline edit, batch ops, context menus, keyboard shortcuts)

**Confidence:** HIGH | **Gaps:** Focus mode task suggestion UX needs design iteration; audioplayers Linux desktop untested (deferred)
</compact_summary>

---

## 1. Stack Additions

### Key Finding: Zero New Dependencies

v1.2 adds **no new pub dependencies**. Every feature builds on the existing stack:

| Feature | Implementation | Why No New Dep |
|---------|---------------|----------------|
| Energy levels | Drift column + Dart enum + Freezed field | Data model extension |
| Time estimates | Drift column + int minutes + Freezed field | Data model extension |
| Habit tracking | New Drift tables + domain logic + Riverpod | Standard CRUD feature |
| Streak calculation | Pure Dart backward date scan | ~30 lines of code |
| Focus mode timer | `dart:async` Timer.periodic + Riverpod Notifier | Flutter SDK primitive |
| Circular timer UI | Custom `CustomPainter` (~50 lines) | Flutter SDK primitive |
| Settings expansion | Existing Settings KV table + new keys | Extend existing pattern |
| Right-click menus | Already implemented (showMenu + onSecondaryTapDown) | Already built |
| Batch operations | Riverpod Notifier + Set<String> state | State management |
| Inline editing | TextEditingController + FocusNode | Flutter SDK primitives |

**One optional dependency deferred:** `audioplayers` ^5.3.1 for focus timer completion sound. Linux desktop support (GStreamer) is documented but not battle-tested. Use existing `flutter_local_notifications` (v19.0.0, already in project) for timer completion alert instead.

**Packages explicitly avoided:**

| Package | Why Not | Use Instead |
|---------|---------|-------------|
| circular_countdown_timer | Conflicts with Riverpod timer state management | CustomPainter (50 lines) |
| shared_preferences | Redundant with existing Drift Settings table | SettingsDao |
| hive / isar | Second database engine = architectural confusion | Drift tables |
| habit_tracker (any) | Opinionated full-app solutions, not composable | Custom domain models |
| flutter_heatmap_calendar | Mobile-oriented, overkill for sidebar streaks | 7-dot row + Container |
| file_picker | Native plugin for a one-time-use feature | Text field for sync path |

**Current stack versions confirmed current:** Drift ^2.32, Riverpod ^3.2.1, Freezed ^3.2.5, flutter_animate ^4.5.2, go_router ^17.1.0, flutter_local_notifications ^19.0.0.

---

## 2. Feature Landscape

### Table Stakes (Must Have)

| Category | Feature | Complexity | Notes |
|----------|---------|------------|-------|
| **Energy** | Three-level model (High/Medium/Low) | Low | Matches GTD canon, industry standard (Todoist, OmniFocus) |
| **Energy** | Energy filter in context views | Medium | The whole point of tracking energy |
| **Energy** | Energy indicator on task row | Low | Subtle icon badge, don't compete with Eisenhower |
| **Energy** | Energy picker in detail panel | Low | Segmented button, mirrors Eisenhower picker |
| **Time** | Duration estimate on tasks (int minutes) | Low | Every major GTD app has this |
| **Time** | Time estimate display + filter | Medium | "I have 30 minutes — show matching tasks" |
| **Time** | Time estimate picker (presets + custom) | Low | 5m/15m/30m/1h/2h chips |
| **Habits** | Habits as distinct concept (not recurring tasks) | Medium | Different lifecycle than tasks |
| **Habits** | Streak tracking (current + best) | Medium | Core motivation mechanic |
| **Habits** | Daily completion (done today, resets tomorrow) | Medium | Different from task completion |
| **Habits** | Grace periods (1 miss ≠ streak reset) | Medium | Behavioral science best practice |
| **Focus** | Duration picker to start session | Low | Presets (15/25/45/60min) + custom |
| **Focus** | Task suggestions (time + energy + context) | High | Core value proposition of focus mode |
| **Focus** | Countdown timer with pause/resume | Medium | CustomPainter + Riverpod Notifier |
| **Focus** | Session completion summary | Low | "3 tasks in 45 minutes" |
| **Settings** | Categorized settings (sections, not tabs) | Medium | Scrollable sections, not tab bar |
| **Settings** | Sync enable/disable toggle | Medium | Deferred from v1.0 Phase 4 |
| **UX** | Inline task title editing (double-click) | Medium | Standard in Todoist, Things 3 |
| **UX** | Expanded right-click context menu | Medium | Add Complete, Priority, Energy, Duplicate |
| **UX** | Batch/multi-select operations | High | Shift+click range, Cmd+click individual |
| **UX** | Keyboard shortcuts reference ("?") | Low | Standard pattern |

### Differentiators (Set App Apart)

| Feature | Why It's Unique | Priority |
|---------|----------------|----------|
| **GTD-native energy × time × context filtering** | No major GTD app combines all three GTD engage filters in one view. This is GTD done right. | HIGH — build in v1.2 |
| **Focus mode with GTD-aware task surfacing** | Combines timer (Pomodoro apps) with task knowledge (GTD apps). "Start focus, tell me your energy — here's what to work on." | HIGH — build in v1.2 |
| **Compassionate streak design** | Grace periods + "streak saved" feedback. Aligns with GTD's stress-free philosophy. Most trackers are punitive. | MEDIUM — build in v1.2 |
| **Smart task suggestions in focus** | Top-result recommendation within filtered tasks, sorted by Eisenhower priority. | MEDIUM — natural extension of filtering |
| **Focus session history + analytics** | Energy correlation insights. | LOW — defer to v1.3 |
| **Visual streak heatmap** | GitHub-style contribution grid. | LOW — defer to v1.3 |

### Anti-Features (Do NOT Build)

- Gamification beyond streaks (conflicts with GTD stress-free philosophy)
- Pomodoro-locked intervals (allow any duration)
- Ambient sounds / white noise (feature creep)
- App/website blocking (separate tools do this better)
- Social features (local-first constraint)
- >3 energy levels (decision fatigue)
- AI-powered recommendations (v2.0 per PROJECT.md)
- Detailed time tracking / timesheets (different product category)

---

## 3. Architecture

### Integration Points

**Extend, don't restructure.** The existing pipeline works for all new features:
```
Drift Table → DAO → Repository → Riverpod Provider → Widget
```

#### New Feature Modules

```
lib/features/habits/     — NEW (data/, domain/, presentation/)
lib/features/focus/      — NEW (domain/, presentation/ — no data/ layer, ephemeral state)
```

#### Modified Modules

| Module | Changes |
|--------|---------|
| `core/database/tables/tasks_table.dart` | +2 columns: energyLevel (TEXT NULL), estimatedMinutes (INT NULL) |
| `core/database/database.dart` | +2 tables, +1 DAO, schema v7→v8 |
| `features/tasks/domain/task_model.dart` | +2 Freezed fields |
| `features/tasks/presentation/widgets/task_row.dart` | +energy/time badges in trailing area |
| `features/tasks/presentation/widgets/task_detail_panel.dart` | +energy picker, +time estimate field |
| `features/engage/presentation/providers/` | +energy/time filter providers (client-side) |
| `features/engage/presentation/pages/` | +filter controls in context views |
| `features/settings/domain/settings_model.dart` | +8-12 new SettingsKeys |
| `features/settings/presentation/pages/settings_page.dart` | Restructure into sectioned layout |
| `core/routing/app_router.dart` | +2 branches: /habits, /focus |

#### Key Data Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Habits: separate table vs task flag | **Separate table** | Habits have different lifecycle (no GTD pipeline), need per-day completions, don't need contexts/Eisenhower/projects |
| Streaks: stored counter vs computed | **Computed from completions** | Stored counters drift with CRDT sync, undo, timezone changes. Compute is correct-by-construction. |
| Focus sessions: persisted vs ephemeral | **Ephemeral (Riverpod only)** | Timer dies with app. Session history deferred to v2.0. Avoids another synced table. |
| Energy/time filtering: SQL vs client | **Client-side** | Task lists already loaded; ≤100 items; avoids DAO query explosion (2^N filter combos) |
| Settings storage: new table vs extend | **Extend existing KV table** | Settings table has no CrdtColumns (device-local). Just add new SettingsKeys. |
| New tables: sync or local | **Sync (CrdtColumns)** | Habits and completions should sync between devices |

#### CRDT Sync: New Table Registration

New tables MUST be added to `ChangesetEngine._tableOrder`:
```
Current: areas → projects → contexts → tags → tasks → subtasks → task_tags
New:     areas → projects → contexts → tags → tasks → subtasks → task_tags → habits → habit_completions
```

#### Database Migration Strategy

| Version | Changes |
|---------|---------|
| v7 | Add `energyLevel` TEXT NULL + `estimatedMinutes` INT NULL to tasks |
| v8 | Create `habits` + `habit_completions` tables |

Decoupled migrations: if either fails, the other is independent. Follow existing `m.addColumn()` / `m.createTable()` pattern exactly (proven 5 times in v1→v6).

### Build Order (Dependency-Driven)

```
Schema Migration (energy/time columns)
    │
    ├──→ Energy/Time on TaskModel, TaskRow, TaskDetailPanel
    │       │
    │       └──→ Energy/Time Filter Providers + Context View UI
    │               │
    │               └──→ Focus Mode (needs time+energy data + filter logic)
    │
    └──→ Settings Keys (parallel — no dependency)

Habit Tables (independent of above)
    │
    └──→ Habit Domain + UI + Streak Logic
            │
            └──→ Settings: Habit preferences

UX Polish (independent — after features structurally complete)
```

---

## 4. Critical Pitfalls & Prevention

### CRITICAL (data loss / sync corruption / rewrite risk)

| # | Pitfall | Phase | Prevention |
|---|---------|-------|------------|
| P1 | **CRDT sync breaks cross-version.** ChangesetEngine builds SQL from all incoming changeset keys. Device on schema v6 receiving v7 changeset with unknown columns (`energy_level`) → INSERT fails → sync silently breaks. | Schema migration | Make `_insertRow()` / `_updateRow()` filter incoming keys against `PRAGMA table_info()`. New columns MUST be nullable. Test: v6 DB ↔ v7 DB sync round-trip. |
| P2 | **drift_crdt migration interception.** drift_crdt "hijacks" SQL queries. Standard `m.addColumn()` might not work. | Schema migration | Follow EXACT pattern from existing 5 successful migrations (`database.dart:64-97`). Use `m.addColumn(tasks, tasks.newColumn)` in `if (from < N)` block. Verify CRDT `modified` timestamp updates on new column change. |
| P3 | **Habit streaks reset on recurring task completion.** `completeRecurringTask()` creates new UUIDv7 → streak counter on task row resets to 0. | Habit tracking | Separate `habits` table with stable identity. Compute streaks from `habit_completions` history. NEVER store streak as a column. |

### MODERATE (broken UX / wrong behavior)

| # | Pitfall | Phase | Prevention |
|---|---------|-------|------------|
| P4 | **Settings: two sources of truth.** New settings stored in mix of Settings table, Riverpod state, hardcoded constants. | Settings | ALL settings through SettingsDao. ALL keys in SettingsKeys class. No exceptions. |
| P5 | **Focus timer drifts when unfocused.** Timer.periodic stops on minimized/unfocused desktop windows (macOS App Nap, Linux compositor throttling). | Focus mode | Store absolute `endTime` DateTime. Display = `endTime - DateTime.now()`. Timer.periodic only triggers UI refresh. Use `window_manager` focus events to recalculate. |
| P6 | **Batch operations overflow undo stack.** 15-task batch delete creates 15 undo entries. `maxDepth: 30` can lose tasks permanently. | UX polish | Create `BatchUndoAction` wrapping `List<UndoAction>`. One undo entry per conceptual operation. Run batch mutations in DB transaction. |
| P7 | **Energy filter creates empty views.** Context (8 tasks) × energy "low" (1 task) → view looks empty. Users think tasks are deleted. | Filtering | Null energy = shows in ALL filters. Show "3 of 20 shown (filtered: low energy)". Provide one-click "Show all" reset. |
| P8 | **Right-click menu dismissal bugs.** Flutter's showMenu has documented desktop issues (flutter/flutter#136706, #139555). More menu items = more bug surface. | UX polish | Keep menus flat (no cascading beyond existing Move To). Test on both platforms. Consider MenuAnchor API. Add `mounted` checks. |
| P9 | **Stale time estimates on recurring tasks.** Time estimate copies forever via completeRecurringTask() — never adjusts. | Focus mode | Keep estimates static + manually editable for v1.2. Use as sorting signal, not hard filter. Show actual elapsed in session summary. |
| P10 | **New habit tables not added to sync engine.** `_tableOrder` is hardcoded. Forgetting habits/habit_completions → data never syncs. | Habit tracking | Checklist: CrdtColumns mixin ✓, _tableOrder entry ✓, @DriftDatabase tables ✓, DAO ✓, migration ✓. Write sync round-trip integration test. |

### MINOR (polish / UX friction)

| # | Pitfall | Phase | Prevention |
|---|---------|-------|------------|
| P11 | **Inline edit gesture conflict.** Click-to-edit vs click-to-open-detail-panel. | UX polish | Double-click or F2 to enter edit mode. Single click = detail panel (existing). |
| P12 | **Focus auto-completes unfinished tasks.** Timer end ≠ task completion. | Focus mode | Never auto-complete. Prompt: "Did you finish [task]?" → Complete / Continue / Done for now. |
| P13 | **Visual consistency breaks warm theme.** Using `colorScheme.surface` instead of `AppColors.surface` loses warm amber. | UX polish | Use WarmthTheme extension for all styling. Before/after screenshots. Test both light + dark mode. |
| P14 | **Sync toggle during in-progress operation.** Disabling sync mid-merge leaves partial state. | Settings | Check `syncEnabled` flag between files in import loop. Show "Finishing sync…" briefly. |

---

## 5. Recommended Phase Ordering

### Phase Structure (6 phases)

Derived from dependency chains and risk reduction:

| Phase | Name | Goal | Key Dependencies | Risk |
|-------|------|------|-----------------|------|
| 1 | **Data Foundation** | Tasks carry energy and time metadata; CRDT sync handles schema evolution safely | None (first) | Low (column adds, proven pattern) — but P1/P2 sync hardening is critical |
| 2 | **Filtering & Context Views** | Users filter tasks by energy + time in context views — the core GTD value proposition | Phase 1 (energy/time data must exist) | Low (client-side filtering, existing provider pattern) |
| 3 | **Habit Tracking** | Users track daily habits with streaks and compassionate grace periods | None (independent of phases 1-2, but needs schema migration coordination) | Medium (new tables, CRDT sync registration, streak algorithm) |
| 4 | **Focus Mode** | Users start a timed focus session and the app surfaces the right task for right now | Phase 1 (time estimates), Phase 2 (filter logic) | Medium (timer lifecycle, task suggestion UX is novel) |
| 5 | **Settings Consolidation** | All app preferences accessible from one organized settings page | Phases 1-4 (all settings categories known) | Low (extends existing KV pattern) |
| 6 | **UX Polish** | Task management feels fast and professional with inline editing, batch ops, keyboard shortcuts | Phases 1-4 (polish feature-complete app) | Low per-item, medium aggregate (many files) |

### Phase Ordering Rationale

1. **Data Foundation first** — Lowest-risk change (column additions), but unblocks everything. Energy/time data must exist before filtering or focus mode can use it. CRDT sync hardening (P1) must happen before any new columns ship. Getting users to annotate tasks early means data is ready when focus mode arrives.

2. **Filtering second** — This IS the GTD value proposition extension. Once tasks have energy/time data, the combined filter bar (context × energy × time × Eisenhower sort) makes that data useful. Also provides the filter logic that focus mode reuses.

3. **Habits third** — Self-contained feature with its own tables. No dependency on energy/time, but schema migration should coordinate with Phase 1 (v7 vs v8). Can be built in parallel with Phase 2 if desired.

4. **Focus Mode fourth** — Depends on time estimates (Phase 1) and ideally filtering logic (Phase 2). The flagship differentiating feature — needs its foundation first. Timer lifecycle and task suggestion UX need the most design iteration.

5. **Settings fifth** — Cleanest after all features exist so all settings categories are known. Self-contained UI restructuring.

6. **UX Polish last** — Cross-cutting changes that touch widgets across all features. Best applied after features are structurally complete for consistent treatment. Batch operations and inline editing are the highest-value items.

### Research Flags

| Phase | Status | Flag |
|-------|--------|------|
| Phase 1: Data Foundation | Standard patterns | **Flag:** CRDT sync hardening (P1) is critical-path — must be addressed before any columns added |
| Phase 2: Filtering | Standard patterns | **Flag:** Empty-state UX for multi-filter intersection (P7) needs careful design |
| Phase 3: Habits | Standard patterns | **Flag:** Sync engine registration (P10) is easy to forget — use checklist |
| Phase 4: Focus Mode | **Novel UX** | **Flag:** Task suggestion UX has limited prior art — no major GTD app does this well. Timer drift (P5) needs wall-clock approach. Never auto-complete tasks (P12). |
| Phase 5: Settings | Standard patterns | No flags |
| Phase 6: UX Polish | Standard patterns | **Flag:** Batch undo (P6) and gesture conflicts (P11) need careful implementation |

---

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack (zero new deps) | HIGH | Every feature verified implementable with existing packages |
| Energy/time data model | HIGH | Follows proven Eisenhower column pattern from v1.0 |
| Habit tracking architecture | HIGH | Separate table + computed streaks is industry consensus |
| Focus mode timer | HIGH | dart:async Timer.periodic + Riverpod is canonical pattern |
| Focus mode task suggestion UX | MEDIUM | Novel — limited prior art. Filtering is clear, presentation needs iteration |
| CRDT sync with new columns | HIGH | 5 prior migrations prove the pattern, but cross-version sync (P1) needs hardening |
| Settings expansion | HIGH | Extends existing KV store, no structural changes |
| Batch operations | MEDIUM | Selection state + undo integration is complex. UX pattern is clear but implementation needs care |
| Phase ordering | HIGH | Driven by hard dependency chains, not arbitrary structure |

## Gaps to Address

- **Focus mode task suggestion UX:** No major GTD app combines timer + task surfacing. The filtering logic is clear, but the presentation (how to show "here's what to work on") needs design iteration during build.
- **audioplayers Linux desktop:** Deferred. MEDIUM confidence on Linux/GStreamer support. Use flutter_local_notifications instead.
- **Cross-version sync testing:** No existing test infrastructure for two databases at different schema versions syncing. Must be built as part of Phase 1.
- **Habit frequency beyond daily:** 'daily' is the 90% case. 'weekdays' and 'weekly' frequencies need streak algorithm adaptation (skip non-applicable days). Design during Phase 3.

## Sources

### Codebase Analysis (HIGH confidence)
- `changeset_engine.dart` — raw SQL column handling, hardcoded `_tableOrder` (7 tables)
- `database.dart` — schema v6, 5 successful prior migrations
- `task_repository.dart` — recurring task completion flow (new UUIDv7 on complete)
- `task_model.dart` — Freezed model, all current fields
- `tasks_table.dart` — CrdtColumns mixin, nullable column pattern
- `settings_model.dart` — 5 settings keys, string-typed KV store
- `task_row.dart` — trailing section badges, gesture handlers, right-click menu
- `warmth_theme_extension.dart` — WarmthTheme ThemeExtension pattern
- `undo_action.dart` — 4 single-task undo types, no batch support

### Library Documentation (HIGH confidence)
- Drift migrations: Context7 /simolus3/drift — addColumn, createTable patterns
- Riverpod Timer: Context7 /rrousselgit/riverpod — Timer.periodic + ref.onDispose
- drift_crdt: "migrations are not supported" warning; proven workaround in codebase
- Flutter CustomPainter: SDK docs for circular progress

### Feature Research (HIGH confidence)
- GTD energy/time/context: David Allen's "Getting Things Done" — canonical filtering framework
- Habit streaks: Smashing Magazine (Feb 2026), Mind the Product, BJ Fogg's Tiny Habits
- Settings patterns: Zed blog (Dec 2025), Firefox Acorn, GitLab Pajamas
- Competitor analysis: Todoist, Things 3, OmniFocus 4, Amazing Marvin, Akiflow

### Known Flutter Issues (MEDIUM confidence)
- flutter/flutter#136706: TapRegion doesn't detect right-click
- flutter/flutter#139555: MenuAnchor doesn't close on outside right-click
- Timer.periodic drift on unfocused desktop windows: documented across multiple sources
