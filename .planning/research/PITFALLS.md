# Domain Pitfalls

**Domain:** Adding energy levels, time estimates, habit tracking, focus mode, settings consolidation, and UX polish to an existing Flutter desktop GTD app (TaskGTD v1.2)
**Researched:** 2026-03-08
**Confidence:** HIGH (based on codebase analysis of database schema, sync engine, task model, settings architecture, undo system, existing migration patterns, and prior milestone verification reports)

---

## Critical Pitfalls

Mistakes that cause data loss, sync corruption, or rewrites.

### Pitfall 1: drift_crdt Schema Migration Breaks Sync Between Devices on Different Versions

**What goes wrong:** Adding `energyLevel` and `timeEstimate` columns to the `tasks` table creates a schema version mismatch. Device A upgrades to schema v7 and starts writing rows with the new columns. Device B is still on v6. The `ChangesetEngine` uses raw `SELECT * FROM tasks` and raw `INSERT INTO tasks` with dynamic column lists (see `changeset_engine.dart:199`). When Device B receives a changeset containing columns it doesn't have (`energy_level`, `time_estimate`), the `INSERT` statement fails because the column doesn't exist in the v6 schema.

**Why it happens:** The existing `ChangesetEngine._insertRow()` and `_updateRow()` methods build SQL dynamically from all keys in the incoming changeset row map. They don't filter out unknown columns. The `_tableOrder` list is hardcoded but the column handling is not defensive. This was never a problem before because both devices ran the same app version — but with v1.2 rolling out, there will be a window where devices are on different schema versions.

**Consequences:** Sync between devices on different schema versions silently fails or throws exceptions. If both devices have been making changes, one device's data is lost. The periodic sync (every 30s) will repeatedly fail, exhausting error handling.

**Prevention:**
1. Make `ChangesetEngine._insertRow()` and `_updateRow()` filter incoming row keys against the actual table columns (query `PRAGMA table_info(tableName)` on first use, cache the result). Unknown columns should be silently ignored.
2. New columns MUST have defaults or be nullable. Never add a non-nullable column without a default to a CRDT-synced table.
3. Test the exact scenario: v6 DB receives changeset from v7 DB, and vice versa.
4. Consider adding a `schemaVersion` field to the changeset JSON envelope so receiving nodes can log warnings about version mismatches.

**Detection:** Integration tests that create two databases at different schema versions and sync between them. Monitor sync error logs for `SqliteException` during merge.

**Phase to address:** First phase (schema migration) — must be solved before any new columns are added.

**Confidence:** HIGH — verified by reading `changeset_engine.dart` lines 195-228, confirmed the raw SQL dynamic column pattern.

---

### Pitfall 2: Adding Columns to CRDT Tables Without Coordinating with drift_crdt Query Hijacking

**What goes wrong:** The `drift_crdt` package "hijacks" SQL queries to manage CRDT functions (from drift_crdt docs: "At the moment migrations are not supported. This is because the CRDT implementation hijacks the SQL queries and modifies them to manage the CRDT functions"). Standard `m.addColumn()` in the Drift migration strategy may not work correctly because drift_crdt intercepts and modifies the SQL statements.

**Why it happens:** The project uses `drift_crdt` from a git ref (`Jei-sKappa/drift_crdt` main branch). This is a community package with explicit documentation stating migrations are not supported out-of-the-box. However, the existing codebase has successfully added columns 5 times (schema v1→v6), using plain `m.addColumn()` in the `onUpgrade` callback — so the project has a proven working pattern.

**Consequences:** If the pattern diverges (e.g., using step-by-step migrations instead of the existing raw pattern, or trying `m.alterTable()` for something more complex), the CRDT interceptor may fail silently. Data written to new columns on one device doesn't propagate to other devices.

**Prevention:**
1. Follow the EXACT same pattern used in existing migrations (see `database.dart:64-97`). Use `m.addColumn(tasks, tasks.newColumn)` directly in the `if (from < N)` block.
2. New columns should be **nullable with defaults** to match the CrdtColumns mixin behavior. The existing pattern (e.g., `eisenhowerQuadrant` added in v3→v4) uses `text().withDefault(const Constant('q2')).nullable()()` — follow this exactly for `energyLevel` and `timeEstimate`.
3. After migration, verify the column appears in `SELECT * FROM tasks` output AND that the CRDT `modified` timestamp updates when the new column is changed.
4. Run the existing sync integration tests after adding columns to verify round-trip behavior.

**Detection:** Write a migration test that: (a) creates a v6 database, (b) runs migration to v7, (c) inserts a task with new fields, (d) exports changeset, (e) verifies new fields appear in exported JSON.

**Phase to address:** First phase (schema migration).

**Confidence:** HIGH — drift_crdt docs explicitly warn about migration limitations; project has a proven workaround that has worked 5 times.

---

### Pitfall 3: Habit Streak Data Lost Across Recurring Task Completions

**What goes wrong:** The existing `completeRecurringTask()` in `task_repository.dart` creates a NEW task with a new UUIDv7 ID when completing a recurring task. If habit/streak data is stored on the task row (e.g., `currentStreak`, `longestStreak`, `lastCompletedDate`), the streak counter resets to zero on every completion because the new task instance is a fresh row with no historical connection to the completed one.

**Why it happens:** The recurring task model creates a chain of completed→new instances. Each completed instance has a unique ID. There's no concept of a "habit identity" that persists across completions. See `task_repository.dart:251-326` — the new task copies title, notes, recurrence rule, project, context, status, and notesFormat, but any habit-specific fields would need to be explicitly carried forward AND the streak would need to survive the identity boundary.

**Consequences:** Users see their 30-day streak reset to 0 every time they check off a habit. This is the most user-visible and frustrating bug possible for a habit tracking feature. The "chain" psychology that makes habit tracking motivating is destroyed.

**Prevention:**
1. **Do NOT store streak data on the task row.** Create a separate `habit_completions` table that records completion timestamps keyed by a stable habit identifier.
2. The stable identifier options: (a) add a `habitId` field to tasks that persists across recurring completions — the `completeRecurringTask()` method copies this to the new instance, OR (b) use a separate `habits` table with its own ID, linked to the current active task instance.
3. Streak calculation should be **computed from completion history**, not stored as a counter. Compute current streak = count consecutive days with a completion entry, working backwards from today. This is resilient to timezone changes, out-of-order syncs, and data repair.
4. The `completeRecurringTask()` method must record a completion entry in the habit table BEFORE creating the new task instance.
5. Research finding: Multiple sources (Duolingo, Jerry Seinfeld method) agree that streaks should use date-based history, not a simple counter, to handle edge cases (timezone changes, multiple completions per day, late-night logging).

**Detection:** Test: create recurring daily task as habit → complete 5 consecutive days → verify streak shows 5 → verify streak persists across app restart.

**Phase to address:** Habit tracking phase — data model design is the critical first decision.

**Confidence:** HIGH — verified the recurring task flow in `task_repository.dart:251-326` creates a new ID on each completion.

---

## Moderate Pitfalls

### Pitfall 4: Settings Consolidation Creates Two Sources of Truth

**What goes wrong:** The current settings system uses a device-local key-value table (`Settings` table, `SettingsDao`, 5 `SettingsKeys` constants). New v1.2 settings (sync enable/disable, focus mode defaults, energy level defaults, default time estimate, habit notification preferences) could be stored in a mix of: the existing `Settings` table, new per-task columns, Riverpod state that's never persisted, or hardcoded constants. When settings come from multiple sources, changing a setting in one place doesn't update the other.

**Why it happens:** The existing settings architecture is clean but minimal — only 5 keys (`theme_mode`, `reminder_offset`, `density_mode`, `review_day`, `last_review_notified`). Adding 8-12 new settings keys tempts developers to "just add one more key somewhere" without following the established pattern. The `SettingsPage` currently has 3 sections (Appearance, Weekly Review, Notifications) — adding 4+ new sections could make it feel crowded, tempting a split into sub-pages with their own state management.

**Consequences:** Settings appear to save but don't take effect (value read from wrong source). Settings page shows wrong current values after restart (ephemeral Riverpod state not persisted). Sync toggle saved in one place but read from another.

**Prevention:**
1. All v1.2 settings should go through the SAME `SettingsDao.setValue()` / `watchValue()` pattern. No exceptions.
2. Add ALL new settings keys to the `SettingsKeys` class immediately. No hardcoded string keys anywhere else.
3. Explicitly categorize each new setting: the `Settings` table has NO CrdtColumns — it's device-local by design. All settings remain device-local (sync config, theme, density, focus preferences are per-device by nature).
4. The comprehensive settings page should be a single scrollable page with sections, not a nested navigation structure. Each section watches its values via existing `SettingsDao.watchValue()` streams.
5. For new settings that need a non-string type (e.g., default focus duration as int), store as string and parse on read — the existing `reminderOffset` pattern stores duration as a string key.

**Detection:** Grep for any settings string key not defined in `SettingsKeys`. Test: change setting → kill app → restart → verify value persisted.

**Phase to address:** Settings consolidation phase.

**Confidence:** HIGH — verified current architecture in `settings_table.dart` (no CrdtColumns), `settings_dao.dart` (pure KV store), `settings_model.dart` (5 keys).

---

### Pitfall 5: Focus Mode Timer Stops or Drifts When App Loses Focus on Desktop

**What goes wrong:** A `Timer.periodic()` based countdown in Flutter stops ticking or drifts significantly when the app window loses focus, is minimized, or the OS throttles the process. On Linux, window manager compositors may deprioritize unfocused windows. On macOS, App Nap aggressively throttles background apps. A 25-minute focus timer could silently stop at 18:32 and only resume when the window regains focus.

**Why it happens:** Flutter desktop relies on the platform's event loop. `Timer.periodic()` uses `dart:async` timers that depend on the isolate's event loop being serviced. Unlike mobile (where background execution is a known, well-documented problem), desktop developers assume the app always runs — but modern desktops DO throttle unfocused apps. A documented Flutter Timer.periodic issue shows timers jumping from "25:00" to "16:34" when the process is throttled.

**Consequences:** Timer shows wrong remaining time. User thinks they have 10 minutes left when they actually have 0. Timer completion callback fires minutes late, breaking the "time's up" notification and the entire focus mode UX.

**Prevention:**
1. **Store the end-time as an absolute `DateTime`, not a decrementing counter.** Display remaining = `endTime.difference(DateTime.now())`. This self-corrects when the app regains focus.
2. Use `Timer.periodic(Duration(seconds: 1), ...)` only for UI refresh — the tick triggers a rebuild that recalculates from wall clock time. Timer "accuracy" doesn't matter; only the display math matters.
3. The existing `WidgetsBindingObserver` pattern in `sync_lifecycle.dart` shows the project already handles app lifecycle. Focus mode should use `didChangeAppLifecycleState(resumed)` to force a recalculation.
4. For desktop window focus: use `window_manager` (already a dependency at v0.5.1) to detect window focus/blur events and recalculate on focus-gained.
5. Send a system notification when timer completes using `flutter_local_notifications` (already a dependency at v19.0.0), even if the app is unfocused.

**Detection:** Test: start 2-minute timer → minimize app for 3 minutes → restore → verify timer shows completed (not negative time or frozen at the minimize point).

**Phase to address:** Focus mode phase.

**Confidence:** HIGH — Timer drift is documented Flutter issue; `window_manager` and `flutter_local_notifications` already in pubspec.yaml.

---

### Pitfall 6: Batch Operations Don't Integrate with Multi-Level Undo System

**What goes wrong:** Adding batch operations (select multiple tasks → delete all / move all / change energy level) without recording proper undo actions. The existing `UndoService` records individual `UndoAction` objects per mutation. A batch "delete 15 tasks" creates 15 separate undo entries, so the user must press Ctrl+Z fifteen times to undo one conceptual action.

**Why it happens:** The existing `UndoAction` hierarchy (`DeleteTaskUndo`, `CompleteTaskUndo`, `MoveTaskUndo`, `ClarifyRouteUndo`) each handle a single task. There's no `BatchUndoAction`. The `UndoService` has a fixed `maxDepth` of 30 — a batch delete of 31 tasks would overflow the undo stack, making some tasks permanently unrecoverable even if the user immediately tries to undo.

**Consequences:** Undo feels broken for batch operations. Users delete 10 tasks, press Ctrl+Z, only one comes back. Or worse, the most important task is the one that fell off the stack.

**Prevention:**
1. Create a `BatchUndoAction` that wraps a `List<UndoAction>` and reverses them all in its `undo()` method, within a DB transaction.
2. A batch operation pushes ONE `BatchUndoAction` onto the stack, not N individual actions.
3. The description should say "Deleted 15 tasks" not "Deleted 'Buy groceries'".
4. Batch mutations should run in a DB transaction for atomicity — currently only `reorderTasks()` uses a transaction for multi-row operations.
5. Consider whether `maxDepth: 30` needs to increase — with batch undo counting as 1, it's probably fine, but document the decision.

**Detection:** Test: select 5 tasks → batch delete → Ctrl+Z once → verify all 5 reappear.

**Phase to address:** UX polish phase (batch operations).

**Confidence:** HIGH — verified `undo_service.dart` (maxDepth: 30, simple Queue) and `undo_action.dart` (single-task actions only).

---

### Pitfall 7: Energy Level Filtering Creates Empty Views That Confuse Users

**What goes wrong:** Adding energy level filtering (high/medium/low) to existing context-filtered views creates a multiplicative filter effect. User has 20 next actions, filters to @Office context (8 tasks), then filters to "low energy" (1 task). The view looks empty — "where did all my tasks go?" Users think tasks are deleted.

**Why it happens:** Each filter independently narrows the result set. The existing DAO queries already filter by status, isDeleted, deferred, and context. Adding energy level creates a 5th filter dimension. The intersection can easily be empty, especially early on when most tasks have no energy level assigned (null).

**Consequences:** Empty state confusion. Users abandon the energy level feature because it "doesn't work." Or they think tasks are lost. The feature that was supposed to make the app more useful makes it feel broken.

**Prevention:**
1. **Null energy level = shows in ALL energy filters.** Tasks without an energy level should appear regardless of energy filter. Only tasks with an EXPLICIT energy level get filtered. This means the energy filter is opt-in per task, not a hard gate.
2. Show a contextual empty state: "No low-energy tasks in @Office. [Show all] or [Clear filter]" — one-click filter reset.
3. Show filter count in the UI: "3 of 20 tasks shown (filtered by: low energy)" so users understand filtering is active.
4. Consider energy level as a **sort criterion** (not a hide filter) — show all tasks but sort matching-energy tasks to the top. This is arguably more GTD-aligned: you see everything available, prioritized for your current energy.
5. The Focus Mode task suggestions should search across ALL contexts if the current context has no matches for the energy/time combination — don't just show "no tasks."

**Detection:** Test: create 10 tasks with no energy level → apply "low energy" filter → verify all 10 still appear. Test with zero-result filter → verify helpful empty state.

**Phase to address:** Energy levels phase.

**Confidence:** MEDIUM — based on GTD UX best practices and TaskModel analysis.

---

### Pitfall 8: Right-Click Context Menu Dismissal Issues on Flutter Desktop

**What goes wrong:** Flutter's `showMenu()` / `PopupMenuButton` has documented issues with dismissal on desktop platforms. The existing right-click context menu in `task_row.dart` already uses `showMenu()` with a `addPostFrameCallback` workaround for cascading submenus. Adding more context menu items (batch operations, energy level quick-set, time estimate, "Set as habit") makes the menu larger and more likely to trigger known Flutter bugs: menus don't dismiss on right-click outside (flutter/flutter#136706), `TapRegion` doesn't detect right-click (flutter/flutter#136706), `MenuAnchor` doesn't close on outside right-click (flutter/flutter#139555).

**Why it happens:** Flutter's menu system was designed primarily for mobile. Desktop right-click patterns (cascading submenus, dismiss-on-click-outside including right-clicks, keyboard navigation within menus) are partially implemented. The existing `_showMoveToSubmenu()` already uses a workaround that works but is fragile.

**Consequences:** Menus get stuck open. Right-clicking another task while a menu is open creates overlapping menus. The professional desktop feel degrades.

**Prevention:**
1. Test every context menu path on both Linux and macOS before shipping. Menu behavior differs between platforms and Flutter versions.
2. Keep the context menu flat where possible. The existing "Move to → [submenu]" is already at the reliability limit — don't add more cascading levels.
3. Consider using `MenuAnchor` + `MenuItemButton` (newer Flutter API designed for desktop, available since Flutter 3.7+) instead of raw `showMenu()`. These handle more dismissal edge cases — but test the specific right-click dismissal bug.
4. Add a `mounted` check before every async menu callback (partially done in existing code but not consistently — see `task_row.dart:533`).
5. For batch operations, consider a toolbar/action bar that appears when items are selected, rather than overloading the right-click menu.

**Detection:** Manual testing matrix: right-click → select → verify close. Right-click A → right-click B → verify A closes. Right-click → Escape → verify close. Right-click outside menu → verify close.

**Phase to address:** UX polish phase.

**Confidence:** MEDIUM — known Flutter issues documented; existing workarounds functional but fragile.

---

### Pitfall 9: Time Estimate Copying Creates Stale Data on Recurring Tasks

**What goes wrong:** Adding a `timeEstimate` column to the tasks table. For recurring tasks, the time estimate is copied to every new instance via `completeRecurringTask()` (which copies title, notes, recurrence, project, context, status to the new instance). A static time estimate on the original task propagates forever, making Focus Mode task suggestions increasingly inaccurate as the user's actual completion time diverges from the estimate.

**Why it happens:** The existing `completeRecurringTask()` (lines 280-303) copies fields from the completed task to the new instance. A `timeEstimate` field would be copied identically. There's no mechanism to adjust estimates based on actual focus session durations.

**Consequences:** Focus Mode suggests "you have 25 minutes, here are tasks that fit" but the time estimates are wrong. Users stop trusting the suggestions and abandon Focus Mode.

**Prevention:**
1. For v1.2, keep it simple: time estimates are static and manually editable. Don't try to auto-learn or average.
2. Make time estimate a **sorting signal** for Focus Mode, not a hard filter. A 25-minute session should show 30-minute tasks too (marked as "slightly over budget"), not hide them.
3. In `completeRecurringTask()`, copy the time estimate to the new instance. If the user changed it on the current instance, copy the changed value (not the original).
4. Show actual elapsed time in Focus Mode completion summary so users can manually adjust estimates.
5. Defer smart estimate adjustment to v2.0 (AI features milestone).

**Detection:** Test: create recurring task with 15min estimate → complete → verify new instance has 15min → change new instance to 30min → complete → verify next instance has 30min.

**Phase to address:** Energy/time estimates + Focus mode phases.

**Confidence:** MEDIUM — UX design consideration based on Pomodoro timer app patterns.

---

### Pitfall 10: New Habit/Completion Tables Not Added to Sync Engine

**What goes wrong:** If new tables are created for habit tracking (e.g., `habits`, `habit_completions`), they must be added to `ChangesetEngine._tableOrder` (currently hardcoded: `areas, projects, contexts, tags, tasks, subtasks, task_tags`). If forgotten, habit data never syncs between devices. The app works perfectly on a single device — habit streaks accumulate locally — but switching to another device shows zero habits and zero streaks.

**Why it happens:** The `_tableOrder` list is a hardcoded constant in `changeset_engine.dart:53-61`. It's easy to forget when adding a new table. The `Settings` table was intentionally excluded from sync (no CrdtColumns), which establishes a precedent that "some tables don't sync" — a developer might unconsciously assume new tables follow the same pattern.

**Consequences:** Habit streaks exist on one device but not the other. The user completes habits on their laptop all week, opens the desktop, and sees zero streaks. Data integrity is broken silently.

**Prevention:**
1. **Checklist for every new table:** (a) Add `CrdtColumns` mixin if it should sync, (b) Add to `_tableOrder` in ChangesetEngine, (c) Add to `@DriftDatabase(tables: [...])` annotation, (d) Create DAO, (e) Write migration step in `onUpgrade`, (f) Insert FK-safe position in `_tableOrder`.
2. New habit tables should come AFTER `tasks` in `_tableOrder` (since they'll have FK references to tasks).
3. Write a sync integration test that creates habit data on "Device A" and verifies it appears on "Device B."
4. Consider adding an assertion test that verifies `_tableOrder` contains all tables with CrdtColumns mixin — prevents future omissions automatically.

**Detection:** Sync integration test: create habit + completions on Device A → export changeset → import on Device B → verify habit data exists.

**Phase to address:** Habit tracking phase.

**Confidence:** HIGH — verified `changeset_engine.dart` hardcoded 7-element `_tableOrder` list and its critical role in sync.

---

## Minor Pitfalls

### Pitfall 11: Inline Task Editing Conflicts with Click-to-Select Gesture

**What goes wrong:** Adding inline task editing (edit title directly in the list row) conflicts with the existing `InkWell(onTap: widget.onTap)` click handler that opens the detail panel. Users click to edit the title but the detail panel slides open instead. Or they click to see details but accidentally start editing inline.

**Why it happens:** The existing `TaskRow` wraps the entire row in a `GestureDetector` for secondary tap (right-click) and an `InkWell` for primary tap. An inline `TextField` also needs primary tap to gain focus. These gesture recognizers conflict — Flutter's gesture arena can't disambiguate "tap to select row" from "tap to edit text in row."

**Prevention:**
1. Use double-click-to-edit pattern on desktop (F2 key is also standard). Single click = select/open detail panel, double click = inline edit mode.
2. Alternatively: the detail panel ALREADY supports debounced title editing (`task_detail_panel.dart` lines 195-214). Skip inline editing in the list view entirely — it may not add enough value to justify the gesture complexity.
3. If implementing inline edit: make it a distinct mode triggered by keyboard (F2 or Enter on selected task). Show a visible text cursor to indicate edit mode. Suppress the detail panel tap during edit mode.

**Detection:** Manual testing: click task → verify correct behavior. Double-click → verify correct behavior. Click during inline edit → verify no panel opening.

**Phase to address:** UX polish phase (inline editing).

**Confidence:** HIGH — verified `task_row.dart` gesture handler structure.

---

### Pitfall 12: Focus Mode Auto-Completes Unfinished Tasks

**What goes wrong:** Focus Mode marks tasks as completed when the timer ends, even if the user didn't actually finish the task. Or conversely: Focus Mode doesn't complete anything, and the user has to manually navigate to each task after the session to mark it complete. Both extremes frustrate users.

**Why it happens:** Confusion between "the focus session ended" (a time event) and "the task is complete" (a work event). These are semantically different. A 25-minute focus session on "Write quarterly report" doesn't mean the report is finished.

**Consequences:** Auto-completion: Incomplete work appears in the Logbook as "done," breaking GTD integrity. No-completion: Focus Mode adds an extra step after every session, making it feel like overhead rather than help.

**Prevention:**
1. When the timer ends, prompt: "Did you finish [task]?" with options: Complete / Continue (start another session on same task) / Done for now (leave task incomplete).
2. Focus session history should be separate from task completion — store focus sessions (task ID, start time, duration, completed?) in the device-local settings or a non-synced table.
3. If a task receives multiple focus sessions before completion, track cumulative focus time (useful for improving time estimates, deferred to v2.0 AI features).
4. Never auto-complete. Always prompt. Respect the user's judgment about whether work is done.

**Detection:** Test: start 1-minute focus session → timer ends → verify task is NOT auto-completed → verify prompt appears.

**Phase to address:** Focus mode phase.

**Confidence:** MEDIUM — UX design decision, consistent with Pomodoro best practices research.

---

### Pitfall 13: Visual Consistency Pass Breaks Existing Warm Theme

**What goes wrong:** The "visual consistency pass" touches many widgets. The project has a carefully crafted warm amber theme (`WarmthTheme` extension, `AppColors`, `warmth_theme_extension.dart`). Replacing custom-styled widgets with standard Material widgets (e.g., `Card()` instead of `Container(decoration: warmth.cardShadow)`) loses the warm aesthetic and makes the app look cold and generic.

**Why it happens:** The warm theme uses `ThemeExtension<WarmthTheme>` accessed via `Theme.of(context).extension<WarmthTheme>()!`. Standard Material widgets don't know about this extension. If a developer uses `Theme.of(context).colorScheme.surface` instead of `AppColors.surface`, they get Material's default surface color, not the warm amber variant.

**Prevention:**
1. Create a visual style checklist: card shadows use `warmth.cardShadow`, surfaces use `AppColors.surface` (not `colorScheme.surface`), text uses `AppColors.textPrimary` with `isDark` check.
2. Do the consistency pass section-by-section with before/after screenshots. Don't batch changes.
3. Refer to `WarmthTheme` extension fields for all styling. Add new styles to `WarmthTheme` rather than hardcoding.
4. Run the app in BOTH light and dark mode after every visual change. Dark mode is where theme regressions are most visible.

**Detection:** Before/after screenshots of every modified view, compared side by side.

**Phase to address:** UX polish phase (visual consistency).

**Confidence:** HIGH — verified `warmth_theme_extension.dart` usage patterns across the codebase.

---

### Pitfall 14: Sync Enable/Disable UI Doesn't Handle In-Progress Operations

**What goes wrong:** User opens settings and toggles sync off while a sync operation is in progress. The `SyncOrchestrator` is mid-merge of a changeset. Disabling sync cancels the file watcher and periodic timer, but the in-progress database transaction may be left in an ambiguous state.

**Why it happens:** The existing `SyncOrchestrator` has a `_syncLock` boolean that prevents concurrent operations, but there's no graceful cancellation mechanism. The enable/disable toggle operates at the lifecycle level, not the transaction level.

**Consequences:** Partially applied sync state (though the DB transaction should provide atomicity for individual merges). The multi-file import loop (`importChanges()` processes multiple changeset files sequentially) is the real risk — disabling mid-loop means some files are processed and others aren't.

**Prevention:**
1. The disable action should set a flag that the import loop checks between files: `if (!syncEnabled) break;`
2. Show a brief "Finishing sync…" state if a merge is in progress when the user toggles off.
3. Since `mergeChangeset()` runs in a DB transaction, individual file merges are atomic. The risk is only at the multi-file level.
4. Test: start sync with 10 changeset files → toggle off after file 3 → verify DB is consistent.

**Detection:** Stress test with large number of changeset files + mid-sync toggle.

**Phase to address:** Settings consolidation phase (sync enable/disable UI).

**Confidence:** MEDIUM — DB transaction provides safety for individual merges; multi-file loop is the actual risk surface.

---

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Energy/Time Schema | P1: Sync breaks cross-version, P2: drift_crdt migration | Add columns as nullable with defaults; make ChangesetEngine column-aware; test cross-version sync |
| Energy/Time Filtering | P7: Empty filtered views | Null energy = shows in all filters; show filter count; provide "show all" reset |
| Habit Tracking Data Model | P3: Streaks reset on completion | Separate habits table with stable identity; compute streaks from completion history |
| Habit Tracking Sync | P10: Tables not in sync engine | Add to `_tableOrder`; sync integration test; automated check for completeness |
| Focus Mode Timer | P5: Timer drift when unfocused | Store absolute end time; recalculate on focus-gained via window_manager |
| Focus Mode Completion | P12: Auto-completing unfinished tasks | Timer end ≠ task completion; always prompt user |
| Focus Mode Suggestions | P9: Stale time estimates | Sort by estimate fit, don't hard-filter by exact match |
| Settings Consolidation | P4: Multiple settings sources | All settings through SettingsDao; all keys in SettingsKeys; watch() not getValue() |
| Sync Enable/Disable | P14: Mid-sync toggle | Check enabled flag between files; show "finishing" state |
| UX - Context Menus | P8: Menu dismissal bugs | Consider MenuAnchor API; test on both platforms; keep menus flat |
| UX - Batch Operations | P6: Undo stack overflow | BatchUndoAction wrapper; one undo per conceptual action |
| UX - Inline Editing | P11: Gesture conflicts | Double-click or F2 to edit; or skip inline edit (detail panel already supports it) |
| UX - Visual Consistency | P13: Warm theme regression | Use WarmthTheme extension; before/after screenshots; test both themes |

## Sources

### Codebase Analysis (HIGH confidence)
- `lib/core/sync/changeset_engine.dart` — raw SQL column handling lines 195-228, hardcoded `_tableOrder` lines 53-61
- `lib/core/database/database.dart` — migration strategy schema v6, 5 successful prior migrations lines 56-100
- `lib/features/tasks/data/task_repository.dart` — recurring task completion flow lines 251-326, sync hook integration lines 22-28
- `lib/features/tasks/domain/task_model.dart` — Freezed model, 54 lines, all current fields
- `lib/core/database/tables/tasks_table.dart` — CrdtColumns mixin, nullable Eisenhower column pattern
- `lib/features/settings/domain/settings_model.dart` — 5 settings keys, all string-typed
- `lib/core/database/tables/settings_table.dart` — no CrdtColumns (device-local by design)
- `lib/core/undo/undo_action.dart` — 4 single-task undo action types, no batch support
- `lib/features/tasks/presentation/widgets/task_row.dart` — gesture handling, right-click context menu with submenu workaround
- `lib/core/theme/warmth_theme_extension.dart` — WarmthTheme ThemeExtension pattern
- `.planning/phases/04-sync-infrastructure/04-VERIFICATION.md` — sync architecture verified, auto-export gap documented

### Library Documentation (HIGH confidence)
- drift_crdt GitHub README (Jei-sKappa/drift_crdt): "At the moment migrations are not supported" — explicit warning
- Drift official docs (simolus3/drift): `addColumn()` requires nullable or defaulted columns; `alterTable` for complex migrations
- drift PR #3037: `addColumn` fails when column already exists in later schema version — confirms migration ordering matters

### Flutter Desktop Issues (MEDIUM confidence)
- flutter/flutter#136706: TapRegion doesn't detect right-click — affects menu dismissal
- flutter/flutter#139555: MenuAnchor doesn't close on outside right-click
- flutter/flutter#98272: Desktop right-click menu doesn't work outside text fields
- Flutter Timer.periodic background/unfocused drift: documented in Google Groups (2017) and Medium articles (2025), consistent behavior across reports

### Habit/Streak Design (MEDIUM confidence)
- Multiple streak implementation guides (Spring Boot, Swift, React): unanimous on date-based history over counter-based; unanimous on timezone-aware day boundaries
- Duolingo streak system analysis: streak freeze, calendar history, computed from completion log not counter
- "Why Most Habit Trackers Fail" (Medium): binary tracking insufficient; streaks need graceful failure handling
