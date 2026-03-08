# Architecture Patterns

**Domain:** v1.2 Daily Driver — Energy Levels, Time Estimates, Habits, Focus Mode, Settings, UX Polish
**Researched:** 2026-03-08

## Recommended Architecture

The v1.2 features divide into two categories: **data-model extensions** (energy, time estimates on tasks; habit tracking table) and **new feature modules** (focus mode, comprehensive settings). No structural changes to the existing feature-based architecture are needed — new features get new feature folders, existing features get column additions and UI enhancements.

### Architecture Principle: Extend, Don't Restructure

The existing pattern is solid:
- **Drift table → DAO → Repository → Riverpod Provider → Widget** pipeline works for all new features
- **Freezed models** for domain objects, `@riverpod` codegen for providers
- **CrdtColumns mixin** on synced tables, device-local Settings table for preferences
- **Shell + StatefulShellRoute** with indexed branches for navigation

Every v1.2 feature fits this pattern. The key decisions are: what's a new column vs. new table, what syncs vs. stays local, and what's a new route branch vs. existing UI enhancement.

---

## Component Map: New vs. Modified

### NEW Feature Modules

```
lib/features/habits/
├── data/
│   └── habit_repository.dart          # CRUD for habits + completions
├── domain/
│   ├── habit_model.dart               # Freezed: HabitModel
│   └── habit_completion_model.dart    # Freezed: HabitCompletionModel
│   └── streak_calculator.dart         # Pure function: completions → streak
└── presentation/
    ├── pages/
    │   └── habits_page.dart           # List of habits with streaks
    ├── widgets/
    │   ├── habit_row.dart             # Single habit with streak badge
    │   ├── habit_calendar_heatmap.dart # Weekly/monthly completion grid
    │   └── habit_detail_panel.dart    # Edit habit, see history
    └── providers/
        └── habit_providers.dart        # Stream providers, mutations

lib/features/focus/
├── domain/
│   └── focus_session_model.dart       # Freezed: FocusSessionModel (ephemeral)
└── presentation/
    ├── pages/
    │   └── focus_mode_page.dart       # Duration picker → task list → timer
    ├── widgets/
    │   ├── duration_picker.dart        # Quick-pick: 15/25/45/60min + custom
    │   ├── focus_task_list.dart        # Filtered tasks that fit the timebox
    │   └── focus_timer.dart           # Countdown display with controls
    └── providers/
        └── focus_providers.dart        # Session state, filtered task queries
```

### MODIFIED Existing Modules

```
lib/core/database/
├── tables/
│   ├── tasks_table.dart               # +2 columns: energyLevel, estimatedMinutes
│   ├── habits_table.dart              # NEW table (synced, CrdtColumns)
│   └── habit_completions_table.dart   # NEW table (synced, CrdtColumns)
├── daos/
│   ├── task_dao.dart                  # +filtering by energy/time queries
│   └── habit_dao.dart                 # NEW DAO
└── database.dart                      # +tables, +daos, schemaVersion → 7 (or 8)

lib/features/tasks/
├── domain/
│   └── task_model.dart                # +energyLevel, +estimatedMinutes fields
├── data/
│   └── task_repository.dart           # +energy/time in create/update flows
└── presentation/
    ├── providers/
    │   └── task_detail_provider.dart   # +updateEnergyLevel, +updateEstimate
    └── widgets/
        ├── task_detail_panel.dart      # +energy picker, +time estimate field
        └── task_row.dart              # +energy/time badges in trailing area

lib/features/engage/
└── presentation/
    ├── providers/
    │   └── engage_providers.dart       # +energy/time filtered variants
    └── pages/
        └── next_actions_page.dart      # +energy/time filter controls

lib/features/settings/
├── domain/
│   └── settings_model.dart            # +sync_enabled, +default_energy, etc.
├── data/
│   └── settings_repository.dart       # +sync toggle, +new preference accessors
└── presentation/
    ├── pages/
    │   └── settings_page.dart         # Restructure into tabbed/sectioned layout
    └── providers/
        └── settings_providers.dart     # +new setting providers

lib/core/routing/
└── app_router.dart                    # +2 branches: /habits, /focus
```

---

## Data Model Changes

### Tasks Table: +2 Columns (Schema v7)

```dart
// tasks_table.dart — additions
/// Energy level required: 'high', 'medium', 'low'. Nullable (unset = any).
TextColumn get energyLevel => text().nullable()();

/// Estimated time in minutes. Nullable (unset = unknown).
IntColumn get estimatedMinutes => integer().nullable()();
```

**Why nullable:** Same pattern as `eisenhowerQuadrant` — existing tasks get null (treated as "unset"), new tasks optionally set a value. No data migration needed for existing rows.

**Sync:** These columns are on the `Tasks` table which has `CrdtColumns` — they sync automatically. The `modified` HLC timestamp updates on any column change.

### TaskModel: +2 Fields

```dart
// task_model.dart — additions
/// Energy level: 'high', 'medium', 'low', or null (unset).
String? energyLevel,

/// Estimated time in minutes, or null (unknown).
int? estimatedMinutes,
```

### Habits Table: NEW (Schema v7 or v8)

```dart
// habits_table.dart — NEW
class Habits extends Table with CrdtColumns {
  TextColumn get id => text()();                    // UUIDv7
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get frequency => text()();             // 'daily', 'weekly', 'weekdays'
  IntColumn get targetCount => integer().withDefault(const Constant(1))();
  TextColumn get color => text().nullable()();       // Optional accent color
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
```

### Habit Completions Table: NEW

```dart
// habit_completions_table.dart — NEW
class HabitCompletions extends Table with CrdtColumns {
  TextColumn get id => text()();                    // UUIDv7
  TextColumn get habitId => text().references(Habits, #id)();
  DateTimeColumn get completedAt => dateTime()();   // When it was done
  DateTimeColumn get date => dateTime()();           // Calendar date (no time)

  @override
  Set<Column> get primaryKey => {id};
}
```

**Design decision: Separate completions table vs. RRULE-based recurring tasks.**
Habits are NOT recurring tasks. Recurring tasks complete and spawn the next instance. Habits are tracked daily/weekly without creating task instances. This is a fundamental domain distinction:
- **Recurring task:** "Water the plants" — creates a task, you complete it, next one spawns
- **Habit:** "Exercise 30min" — you check it off on a calendar, no task creation needed

The completions table stores one row per completion event. Streak calculation is a pure function over the sorted completions list — no stored streak count that could drift out of sync.

### Settings Table: No Schema Change

The existing key-value `Settings` table (device-local, no CRDT) accommodates new settings keys without a migration. Just add new `SettingsKeys` constants:

```dart
// settings_model.dart — additions
static const String syncEnabled = 'sync_enabled';
static const String syncDirectory = 'sync_directory';
static const String defaultEnergyLevel = 'default_energy_level';
static const String defaultFocusDuration = 'default_focus_duration';
static const String habitReminderTime = 'habit_reminder_time';
```

### Focus Sessions: Ephemeral (No Table)

Focus mode sessions are **not persisted**. Rationale:
1. A focus session is a timer — if the app closes, the session ends
2. No historical focus data is needed for v1.2 (analytics deferred to v2.0)
3. Avoids another synced table for minimal value

The session state lives in a Riverpod `@riverpod class FocusSession` notifier — ephemeral, in-memory only.

---

## Database Migration Strategy

```dart
// database.dart — migration additions
if (from < 7) {
  // Add energy and time estimate columns to tasks
  await m.addColumn(tasks, tasks.energyLevel);
  await m.addColumn(tasks, tasks.estimatedMinutes);

  // Create habit tracking tables
  await m.createTable(habits);
  await m.createTable(habitCompletions);
}
```

**CRDT sync impact:** New columns on existing synced tables are safe — the changeset engine serializes all column values. Remote devices with older schemas will ignore unknown columns in JSON changesets, and upgrading their schema adds the columns. The `modified` HLC on the row-level ensures last-write-wins works across all columns.

---

## Data Flow Changes

### Energy + Time Filtering Flow

```
User selects energy filter (e.g., "Low energy") in Next Actions
    │
    ▼
selectedEnergyFilterProvider (new) emits {'low'}
    │
    ▼
filteredNextActionTasks watches nextActionTasks + energy + time filters
    │ Applies client-side filter: task.energyLevel ∈ selectedEnergies
    │ AND (if time filter active): task.estimatedMinutes ≤ maxMinutes
    ▼
Filtered list renders in NextActionsPage
```

**Client-side vs. SQL filtering:** Energy/time filtering should be **client-side** (Dart `.where()`), not new DAO queries. Rationale:
1. The task list is already loaded by the existing `watchNextActionTasks()` stream
2. Next actions rarely exceed ~50-100 items — no performance concern
3. Avoids duplicating every DAO query with energy/time variants
4. Filter state is ephemeral (not persisted), matching the existing `SelectedContextFilter` pattern

```dart
// engage_providers.dart — new provider (mirrors existing pattern)
@riverpod
class SelectedEnergyFilter extends _$SelectedEnergyFilter {
  @override
  Set<String> build() => {};  // Empty = show all

  void toggle(String level) { /* same pattern as SelectedContextFilter */ }
  void clear() { state = {}; }
}

@riverpod
class SelectedTimeFilter extends _$SelectedTimeFilter {
  @override
  int? build() => null;  // null = no max, otherwise max minutes

  void setMax(int? minutes) { state = minutes; }
}
```

### Focus Mode Task Selection Flow

```
User picks focus duration (e.g., 25 min) on FocusModePage
    │
    ▼
focusDurationProvider emits 25
    │
    ▼
focusCandidateTasks provider:
    1. Watches nextActionTasks (existing provider)
    2. Filters: estimatedMinutes != null AND estimatedMinutes ≤ remaining time
    3. Sorts by eisenhower priority, then shortest task first
    │
    ▼
User selects tasks from candidates → focusSessionTasks
    │
    ▼
Focus timer starts → focusTimerProvider (CountdownTimer)
    │
    ▼
User completes tasks during focus → standard completeTask flow
    │
    ▼
Timer expires → session summary (tasks completed, time spent)
```

### Habit Tracking Flow

```
HabitsPage loads
    │
    ▼
habitListProvider: Stream<List<HabitModel>> from HabitDao.watchAllHabits()
    │
    ▼
For each habit: habitCompletionsProvider(habitId, dateRange)
    │ Queries completions for current week/month
    ▼
streakCalculator(completions, frequency) → current streak, longest streak
    │ Pure function — no stored state
    ▼
HabitRow renders: title, streak badge, today's checkbox, mini heatmap
    │
    ▼
User taps checkbox → habitMutationsProvider.toggleCompletion(habitId, today)
    │ Inserts or soft-deletes a HabitCompletion row
    ▼
Stream updates → UI refreshes streak count
```

---

## Component Boundaries

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| **TaskModel (extended)** | Domain model with energy + time fields | TaskRepository, all task presentation |
| **EnergyLevel enum** | 3-level energy enum with icons/colors | TaskDetailPanel, TaskRow, engage filters |
| **SelectedEnergyFilter** | Ephemeral filter state for engage views | NextActionsPage, ContextViewPage |
| **SelectedTimeFilter** | Ephemeral max-minutes filter | NextActionsPage, FocusModePage |
| **HabitRepository** | CRUD for habits + completions | HabitDao, habit presentation |
| **StreakCalculator** | Pure function: completions → streak data | HabitProviders (computed) |
| **FocusSession notifier** | Ephemeral timer state + selected tasks | FocusModePage, standard task mutations |
| **SettingsPage (expanded)** | Unified settings with sections | SettingsRepository, all setting consumers |

---

## New UI Components

### Energy Level Picker (TaskDetailPanel)

```
Location: task_detail_panel.dart — new section below Eisenhower picker
Pattern: Same as _EisenhowerField — DropdownButton with colored icons
Values: high (⚡ red-orange), medium (☀ amber), low (🌙 blue-grey), unset (— grey)
```

Follows the existing inline field pattern in `TaskDetailPanel`:
- Icon + label row
- DropdownButton with colored options
- Calls `taskDetailMutationsProvider.updateEnergyLevel()`

### Time Estimate Field (TaskDetailPanel)

```
Location: task_detail_panel.dart — new section below energy picker
Pattern: Quick-pick chips (5, 15, 25, 45, 60, 90 min) + custom input
UI: Row of _QuickChip widgets (reuse existing pattern from date picker) + TextField
```

### Energy/Time Badges (TaskRow)

```
Location: task_row.dart — trailing Row, after Eisenhower icon, before recurrence
Pattern: Small colored icon + text, same density as existing badges

Energy badge: colored dot (⚡/☀/🌙) — 14px icon, no text (too dense)
Time badge: "15m" text in secondary color — matches due date badge style
```

### Focus Mode Page

```
Location: New route /focus (branch index 15)
Layout: Three-phase wizard-like flow:
  Phase 1: Duration picker (SegmentedButton or chip grid)
  Phase 2: Task selection (filtered list with checkboxes)
  Phase 3: Active timer (large countdown + selected task list with checkboxes)
```

### Habits Page

```
Location: New route /habits (branch index 16 — or reuse an existing hidden branch)
Layout: List of habits with:
  - Each row: checkbox (today), title, streak badge, mini week heatmap
  - Tapping row → detail panel (edit habit, full calendar heatmap)
  - FAB or top button → add new habit
```

### Settings Page (Restructured)

```
Current: Simple ListView with 3 sections (Appearance, Weekly Review, Notifications)
New: Tabbed or scrollable sections layout:
  - Appearance: theme, density (existing)
  - GTD Workflow: review day (existing), default energy, default Eisenhower
  - Habits: habit reminder time, week start day
  - Sync: enable/disable toggle, sync directory path, last sync status
  - Notifications: reminder timing (existing)
  - About: version, licenses
```

The settings page stays as a single `ListView` with clearly separated sections (not tabs) — consistent with the existing pattern and simpler than a TabBar for ~6 sections. Sections are separated by `Divider` and section headers, same as current.

---

## Router Changes

```dart
// app_router.dart — additions
// 15: Focus Mode
StatefulShellBranch(
  routes: [
    GoRoute(
      path: '/focus',
      pageBuilder: (context, state) => _fadeThroughOrNone(
        context: context,
        state: state,
        child: const FocusModePage(),
      ),
    ),
  ],
),
// 16: Habits
StatefulShellBranch(
  routes: [
    GoRoute(
      path: '/habits',
      pageBuilder: (context, state) => _fadeThroughOrNone(
        context: context,
        state: state,
        child: const HabitsPage(),
      ),
    ),
  ],
),
```

**Sidebar additions:** Focus Mode and Habits get entries in the top group, after Dashboard. Focus uses a timer/target icon, Habits uses a calendar/check icon.

---

## Patterns to Follow

### Pattern 1: Enum with Display Properties (Energy Level)

**What:** Define energy levels as a Dart enum with icon, color, label, dbValue — same pattern as `Eisenhower` enum.
**When:** Any new categorical field on tasks.

```dart
// lib/features/engage/domain/energy_level.dart
enum EnergyLevel {
  high(
    label: 'High Energy',
    dbValue: 'high',
    icon: Icons.bolt_rounded,
    color: AppColors.energyHigh,  // warm orange/red
  ),
  medium(
    label: 'Medium Energy',
    dbValue: 'medium',
    icon: Icons.wb_sunny_rounded,
    color: AppColors.energyMedium,  // warm amber
  ),
  low(
    label: 'Low Energy',
    dbValue: 'low',
    icon: Icons.nightlight_rounded,
    color: AppColors.energyLow,  // cool blue-grey
  );

  const EnergyLevel({...});
  // ... same pattern as Eisenhower: label, dbValue, icon, color, fromString
}
```

### Pattern 2: Client-Side Filter Stacking

**What:** Layer multiple ephemeral filters on top of a single DAO stream.
**When:** Adding energy/time filters to existing context-filtered views.

```dart
// Stack filters: context → energy → time
// Don't: Create watchNextActionTasksByContextAndEnergyAndTime in DAO
// Do: Filter in the provider chain

@riverpod
Stream<List<TaskModel>> engageFilteredTasks(Ref ref) {
  final contextIds = ref.watch(selectedContextFilterProvider);
  final energyLevels = ref.watch(selectedEnergyFilterProvider);
  final maxMinutes = ref.watch(selectedTimeFilterProvider);

  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchNextActionTasks().map((tasks) {
    var filtered = tasks;
    if (contextIds.isNotEmpty) {
      filtered = filtered.where((t) =>
        t.contextId != null && contextIds.contains(t.contextId)).toList();
    }
    if (energyLevels.isNotEmpty) {
      filtered = filtered.where((t) =>
        t.energyLevel != null && energyLevels.contains(t.energyLevel)).toList();
    }
    if (maxMinutes != null) {
      filtered = filtered.where((t) =>
        t.estimatedMinutes != null && t.estimatedMinutes! <= maxMinutes).toList();
    }
    return filtered;
  });
}
```

This replaces the current `filteredNextActionTasks` provider with a more general version. The existing `selectedContextFilterProvider` continues to work alongside the new filters.

### Pattern 3: Pure Streak Calculator

**What:** Calculate streaks as a pure function, never store them.
**When:** Any computed metric derived from event logs.

```dart
// lib/features/habits/domain/streak_calculator.dart
class StreakResult {
  final int currentStreak;
  final int longestStreak;
  final bool completedToday;
}

StreakResult calculateStreak({
  required List<DateTime> completionDates,  // sorted descending
  required String frequency,  // 'daily', 'weekdays', 'weekly'
  required DateTime today,
}) {
  // Pure function — no DB access, no side effects
  // Easy to test, impossible to get out of sync with actual data
}
```

### Pattern 4: Ephemeral Session State (Focus Mode)

**What:** Use a Riverpod `@riverpod class` notifier for state that doesn't survive app restart.
**When:** Focus timer, active wizard state that doesn't need persistence.

```dart
@freezed
class FocusSessionState with _$FocusSessionState {
  const factory FocusSessionState.idle() = _Idle;
  const factory FocusSessionState.selecting({
    required int durationMinutes,
  }) = _Selecting;
  const factory FocusSessionState.active({
    required int durationMinutes,
    required List<String> selectedTaskIds,
    required DateTime startedAt,
    required Duration remaining,
  }) = _Active;
  const factory FocusSessionState.completed({
    required int durationMinutes,
    required int tasksCompleted,
    required Duration actualDuration,
  }) = _Completed;
}
```

This uses Freezed's union types for explicit state machine phases — prevents impossible states (e.g., timer running with no tasks selected).

---

## Anti-Patterns to Avoid

### Anti-Pattern 1: Stored Streak Counts

**What:** Adding a `currentStreak` column to the Habits table and updating it on every completion.
**Why bad:** Gets out of sync if completions are edited, deleted (undo), or arrive via CRDT merge from another device. The streak count becomes a denormalized cache that requires careful invalidation.
**Instead:** Always compute from completions. The completions table is small (365 rows/year per habit). Compute on every stream emission.

### Anti-Pattern 2: Habits as Recurring Tasks

**What:** Creating habit entries as recurring tasks that spawn next instances on completion.
**Why bad:** Clutters the task views with habit items. Habits don't have due dates, contexts, projects, or Eisenhower quadrants. They're a different domain model.
**Instead:** Separate Habits table and UI. Habits are tracked by completion calendar, not by task completion pipeline.

### Anti-Pattern 3: DAO Query Explosion for Filters

**What:** Creating `watchNextActionTasksByEnergy()`, `watchNextActionTasksByEnergyAndTime()`, `watchNextActionTasksByContextAndEnergy()`, etc.
**Why bad:** Combinatorial explosion. N filter dimensions = 2^N query methods in the DAO. Each duplicates the base query logic with slight variations.
**Instead:** One base DAO query (`watchNextActionTasks`), client-side filter stacking in providers. The existing `filteredNextActionTasks` already demonstrates this pattern for context filtering.

### Anti-Pattern 4: Global Timer Singleton

**What:** Creating a global timer service that runs in the background for focus mode.
**Why bad:** Leaks resources when focus mode isn't active. Hard to test. Riverpod autoDispose handles cleanup.
**Instead:** Focus timer lives inside the `FocusSession` notifier. When the user leaves focus mode, the notifier disposes and the timer stops. Use `ref.onDispose()` for cleanup.

### Anti-Pattern 5: Settings Page Tab Bar

**What:** Converting the settings page to a TabBar with separate pages for each section.
**Why bad:** Over-engineering for ~6 sections of 2-3 controls each. Tab bars add navigation complexity and break the scrollable flow.
**Instead:** Keep the single-page `ListView` pattern. Use section headers with `Divider` separators. All settings visible by scrolling — no hidden tabs.

---

## Suggested Build Order

The build order is driven by **dependency chains** and **risk reduction**:

### Phase 1: Energy Levels + Time Estimates

**Why first:** These are column additions to the existing Tasks table — the lowest-risk change. They establish the data model foundation that Focus Mode depends on. No new tables, no new routes.

1. Schema migration (v7): add `energyLevel`, `estimatedMinutes` columns
2. TaskModel + TaskRepository: add fields, update create/update/mapping flows
3. EnergyLevel enum (mirrors Eisenhower pattern)
4. TaskDetailPanel: add energy picker + time estimate field
5. TaskRow: add energy/time badges
6. Engage filter providers: energy + time filter state
7. NextActionsPage + ContextViewPage: add filter UI controls

**Risk:** Low. Column additions, no structural changes.

### Phase 2: Comprehensive Settings

**Why second:** Settings consolidation is needed before adding sync toggle (which other features reference), and it's self-contained UI work.

1. New SettingsKeys for all new preferences
2. SettingsRepository: add new watch/set methods
3. SettingsProviders: new providers for each setting
4. SettingsPage: restructure into expanded sectioned layout
5. Sync enable/disable UI (reads/writes sync_enabled setting)

**Risk:** Low. Extends existing key-value pattern, no data model changes.

### Phase 3: Habit Tracking

**Why third:** New table + new feature module, independent of other v1.2 features. Needs its own schema migration (can combine with Phase 1 in v7 or separate as v8).

1. Schema: create `habits` + `habit_completions` tables
2. HabitDao: CRUD + completion queries
3. HabitRepository + HabitModel + HabitCompletionModel
4. StreakCalculator: pure function with unit tests
5. HabitProviders: stream providers, mutations
6. HabitsPage + HabitRow: list view with streaks
7. HabitDetailPanel: edit + calendar heatmap
8. Router: add /habits branch, sidebar entry

**Risk:** Medium. New table requires careful CRDT sync testing. Calendar heatmap widget has UI complexity.

### Phase 4: Focus Mode

**Why fourth:** Depends on time estimates (Phase 1) being on tasks. Mostly presentation-layer work with ephemeral state.

1. FocusSessionState (Freezed union type)
2. FocusSession notifier (timer logic)
3. Focus candidate tasks provider (filters by time estimate)
4. DurationPicker widget
5. FocusTaskList widget (task selection with checkboxes)
6. FocusTimer widget (countdown display)
7. FocusModePage (orchestrates the 3-phase flow)
8. Router: add /focus branch, sidebar entry

**Risk:** Medium. Timer lifecycle management needs careful attention. Testing timer behavior is tricky.

### Phase 5: UX Polish

**Why last:** Polish is cross-cutting — it touches widgets across all features. Best done after new features are structurally complete so polish can be applied consistently everywhere, including new UI.

1. Inline task editing (title edit directly in TaskRow)
2. Right-click context menus (extend existing _showContextMenu in TaskRow)
3. Batch operations (multi-select with Shift+Click, bulk move/complete/delete)
4. Navigation improvements (breadcrumbs, back navigation in sub-routes)
5. Visual consistency pass (audit all pages for spacing, color, typography)

**Risk:** Low per-item, medium in aggregate (many small changes across many files).

---

## Scalability Considerations

| Concern | At 100 habits | At 1K completions | At 10K completions |
|---------|---------------|--------------------|--------------------|
| Streak calculation | Instant (100 items) | ~1ms (sort + scan) | ~10ms — consider caching in provider |
| Habit completions query | Single index scan | Fine with date range | Add index on (habitId, date) |
| Focus candidate filtering | Trivial (50 tasks) | Trivial | N/A (tasks don't grow that fast) |
| Settings key-value reads | Instant | N/A | N/A |
| Energy/time filter (client-side) | Trivial | N/A | N/A |

**Index recommendation:** Add a composite index on `habit_completions(habit_id, date DESC)` for efficient streak queries.

---

## CRDT Sync Implications

### Synced (CrdtColumns)
- `tasks` table energy/time columns → sync via existing changeset engine
- `habits` table → new table, needs registration in changeset engine's table list
- `habit_completions` table → new table, needs registration

### Not Synced (Device-Local)
- `settings` table → already device-local (no CrdtColumns)
- Focus session state → ephemeral (not persisted)
- Filter selections → ephemeral (Riverpod notifiers)

### Changeset Engine Update

The `ChangesetEngine` processes tables in dependency order. New tables need insertion:

```
Current order: areas → projects → contexts → tags → tasks → subtasks → task_tags
New order:     areas → projects → contexts → tags → tasks → subtasks → task_tags → habits → habit_completions
```

Habits have no FK dependencies on existing tables (they're their own domain), so they go at the end. `habit_completions` depends on `habits` via FK, so `habits` must come first.

---

## Sources

- Existing codebase analysis: all patterns observed in current `lib/` code (HIGH confidence)
- Drift schema migration: follows existing migration pattern in database.dart (HIGH confidence)
- Riverpod filter provider pattern: matches existing `SelectedContextFilter` + `filteredNextActionTasks` (HIGH confidence)
- CRDT column extension safety: follows eisenhowerQuadrant nullable column precedent from schema v4 (HIGH confidence)
- Freezed union types for state machines: established Dart pattern (HIGH confidence)
- Settings key-value extension: existing pattern, no migration needed (HIGH confidence)
