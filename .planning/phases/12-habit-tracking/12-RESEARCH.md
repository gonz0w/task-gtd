# Phase 12: Habit Tracking - Research

**Researched:** 2026-03-08
**Domain:** Habit tracking (data layer, streak algorithms, heatmap visualization, CRDT sync)
**Confidence:** HIGH

## Summary

Phase 12 introduces habits as a first-class entity with dedicated database tables, daily completion tracking, compassionate streak computation with grace periods, and a GitHub-style heatmap visualization. The data model requires two new CRDT-synced tables (`habits` and `habit_completions`) added via schema migration v8, with careful registration into the existing `ChangesetEngine._tableOrder` for sync compatibility.

The core architectural challenge is the bidirectional link between habits and recurring tasks: completing a habit auto-completes the linked task and vice versa. This requires cross-repository coordination via Riverpod providers, not direct coupling between repositories. Streaks MUST be computed from completion history (never stored as a column) per the roadmap's explicit decision to avoid CRDT sync drift.

**Primary recommendation:** Follow the existing feature module pattern (`lib/features/habits/` with data/domain/presentation layers), build the heatmap via CustomPainter (~100 lines) using the warm palette rather than adding a third-party package, and compute all streak/rate statistics client-side from the completions table.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Dedicated habits page as top-level nav item, PLUS dashboard widget and weekly review summary
- Dashboard widget: progress summary style — "3/5 done today" with progress ring/bar, tap to expand
- Weekly review: both this week's completion grid AND streak health summary
- Habit page header: date + progress count ("Monday, Jan 20 — 3/7 done")
- Each habit in list shows: today's completion checkbox, current streak (chain link icon, medium emphasis), mini 7-day dot indicator, best streak
- Habits ordered: incomplete first, completed sink to bottom; within groups: user-controlled drag-and-drop
- Visual grouping by time of day: Anytime (default/top), Morning, Afternoon, Evening
- Filter bar with tag/category filter AND completion status filter (All / Done / Not done)
- Habits support optional tags/categories for grouping and filtering
- Each habit gets a user-chosen emoji via emoji picker
- Tapping a habit opens full detail page (heatmap as hero, stats, edit fields, badges)
- Two creation paths: convert existing recurring task to habit, OR create standalone
- Supported frequencies: daily, weekdays (Mon-Fri), weekly
- Weekly habits: counter-per-week model ("2/3 this week"), mark +1 each time
- Archive + delete: archive preserves history, delete removes everything
- Single-tap completion with checkbox fill + subtle scale/bounce animation
- Undo via snackbar toast (NOT toggle behavior)
- Backfill: can mark completions up to 3 days back
- Streak counter animates inline on completion
- Confetti when ALL habits for the day are completed
- Long-press for optional completion note
- Bidirectional task-habit link: completing habit auto-completes linked task and vice versa
- Time-of-day tags: Anytime (default), Morning, Afternoon, Evening — section headers, no auto-filtering
- Chain link icon (🔗) for streak, medium emphasis
- On streak break: "New start! Your best was 14 days" — compassionate tone
- At-risk warning when streak in grace period using warm palette colors
- Mini 7-day indicator: filled/empty/dimmed dots
- Skip days: intentional rest, streak continues, configurable 1-2 per week, dimmed visual state
- Skip days excluded from completion rate denominator
- Completion rate shown everywhere: list, detail, review, dashboard
- Milestone celebrations at 7, 30, 60, 100, 365 days — animation AND permanent badge
- Per-habit + global achievements
- Badges displayed below heatmap on detail page

### Agent's Discretion
- Exact spacing, typography, and component sizing
- Loading skeleton design
- Error state handling
- Exact animation implementations (confetti, scale/bounce, streak counter)
- Stats card compression on smaller screens
- Badge icon/visual design
- Nudge copy variations
- Exact app theme color mapping for streak states

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| HAB-01 | Mark recurring task as habit, distinct tracking (completion = done today) | Schema design with `habits` table + `linkedTaskId` FK; HabitRepository with bidirectional completion logic |
| HAB-02 | Dedicated habit list with today's status and current streak | HabitListPage with computed streak providers; time-of-day grouping; completion status filtering |
| HAB-03 | Current and best streak counts computed from history | StreakEngine pure Dart class computing streaks from `habit_completions` with grace period + skip day logic |
| HAB-04 | Single-tap completion without affecting recurring schedule | HabitRepository.completeForDate() inserts into `habit_completions` only; cross-completion bridge notifies TaskRepository |
| HAB-05 | Configurable grace periods (0-2 missed days) | Per-habit `graceDays` column (0/1/2); streak algorithm treats missed days within grace as non-breaking |
| HAB-06 | Visual streak heatmap (calendar-style grid) | CustomPainter HeatmapGrid widget using warm palette ContributionEntry data model |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| drift | ^2.32.0 | Database tables + DAOs for habits/completions | Already in use; migration pattern established through 7 versions |
| drift_crdt | git:main | CrdtColumns mixin for sync | Required for all synced tables; existing pattern |
| freezed | ^3.2.5 | Domain models (HabitModel, HabitCompletionModel) | Project-wide pattern for all domain models |
| riverpod_annotation | ^4.0.2 | Providers + repository DI | Project-wide pattern; @riverpod annotation |
| flutter_riverpod | ^3.2.1 | State management | Existing stack |
| go_router | ^17.1.0 | Routing for habit pages | Existing StatefulShellRoute pattern |
| uuid | ^4.5.3 | UUIDv7 for habit/completion IDs | Project-wide ID generation |
| confetti | ^0.8.0 | All-habits-complete celebration | Already in pubspec, used in review celebrations |
| intl | ^0.20.2 | Date formatting for heatmap/headers | Already in pubspec |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| flutter_animate | ^4.5.2 | Scale/bounce completion animation | Already used for list stagger animations |
| rrule | ^0.2.18 | Parse habit frequency from RRULE | Already used for recurring tasks; reuse for weekday detection |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| CustomPainter heatmap | contribution_heatmap package | Package adds dependency, styling may clash with warm palette, ~100 lines CustomPainter gives full control over colors and interaction |
| CustomPainter heatmap | flutter_heatmap_calendar | Last updated 2023, lower quality, fewer downloads |
| Stored streak counters | Computed streaks | Computed avoids CRDT drift, costs ~1ms for 365 completions query |

**Installation:**
No new packages needed. All dependencies already in pubspec.yaml.

## Architecture Patterns

### Recommended Project Structure
```
lib/features/habits/
├── data/
│   ├── habit_repository.dart          # HabitRepository + Riverpod provider
│   └── habit_repository.g.dart
├── domain/
│   ├── habit_model.dart               # Freezed HabitModel
│   ├── habit_model.freezed.dart
│   ├── habit_completion_model.dart    # Freezed HabitCompletionModel
│   ├── habit_completion_model.freezed.dart
│   ├── habit_frequency.dart           # HabitFrequency enum (daily/weekdays/weekly)
│   ├── streak_engine.dart             # Pure Dart streak computation
│   └── time_of_day_tag.dart           # TimeOfDayTag enum (anytime/morning/afternoon/evening)
├── presentation/
│   ├── pages/
│   │   ├── habit_list_page.dart       # Main habit list with grouping
│   │   └── habit_detail_page.dart     # Detail page with heatmap hero
│   ├── providers/
│   │   ├── habit_providers.dart       # Stream providers, mutations, computed stats
│   │   └── habit_providers.g.dart
│   └── widgets/
│       ├── habit_row.dart             # Single habit row (checkbox, streak, 7-day dots)
│       ├── habit_creation_dialog.dart # Create/convert dialog
│       ├── heatmap_grid.dart          # CustomPainter heatmap
│       ├── streak_badge.dart          # Chain link icon + count
│       ├── habit_stats_cards.dart     # Stat cards row (streak, best, rate, total, skips)
│       ├── milestone_badges.dart      # Badge display below heatmap
│       ├── habit_filter_bar.dart      # Tag filter + completion status filter
│       ├── mini_week_dots.dart        # 7-day dot indicator
│       ├── habit_dashboard_widget.dart # Dashboard progress ring widget
│       └── habit_review_widget.dart   # Weekly review habit summary
```

### New Database Tables
```
lib/core/database/tables/
├── habits_table.dart               # Habits table with CrdtColumns
└── habit_completions_table.dart    # HabitCompletions table with CrdtColumns

lib/core/database/daos/
├── habit_dao.dart                  # CRUD + watch queries for habits
└── habit_completion_dao.dart       # Completion insert/query/backfill
```

### Pattern 1: Schema Migration v8 — New Tables with CrdtColumns
**What:** Two new tables (habits, habit_completions) added at schema version 8
**When to use:** When adding entirely new synced entities (not just columns)
**Example:**
```dart
// Source: Existing pattern in database.dart lines 64-102
// In database.dart — add to @DriftDatabase tables list:
@DriftDatabase(
  tables: [
    // ... existing tables ...
    Habits,
    HabitCompletions,
  ],
  daos: [
    // ... existing DAOs ...
    HabitDao,
    HabitCompletionDao,
  ],
)
class TasksDatabase extends _$TasksDatabase {
  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        // ... existing migrations (from < 2 through from < 7) ...
        if (from < 8) {
          await m.createTable(habits);
          await m.createTable(habitCompletions);
        }
      },
    );
  }
}
```

### Pattern 2: Habits Table Definition
**What:** Drift table with CrdtColumns mixin for CRDT sync
**When to use:** All synced entity tables
**Example:**
```dart
// Source: Pattern from tasks_table.dart and reviews_table.dart
class Habits extends Table with CrdtColumns {
  TextColumn get id => text()();                          // UUIDv7
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get emoji => text().withDefault(const Constant(''))(); // User emoji
  TextColumn get frequency => text().withDefault(const Constant('daily'))(); // daily/weekdays/weekly
  IntColumn get weeklyTarget => integer().withDefault(const Constant(1))(); // For weekly: target per week
  IntColumn get graceDays => integer().withDefault(const Constant(1))(); // 0, 1, or 2
  IntColumn get maxSkipsPerWeek => integer().withDefault(const Constant(1))(); // 1 or 2
  TextColumn get timeOfDay => text().withDefault(const Constant('anytime'))(); // anytime/morning/afternoon/evening
  TextColumn get linkedTaskId => text().nullable()();     // FK to tasks.id (nullable for standalone habits)
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
```

### Pattern 3: Habit Completions Table
**What:** Log-style table recording each daily completion
**When to use:** Append-only completion history for streak computation
**Example:**
```dart
class HabitCompletions extends Table with CrdtColumns {
  TextColumn get id => text()();                          // UUIDv7
  TextColumn get habitId => text()();                     // FK to habits.id
  DateTimeColumn get completedDate => dateTime()();       // The DATE completed for (not necessarily today)
  TextColumn get type => text().withDefault(const Constant('completed'))(); // completed/skipped
  TextColumn get note => text().withDefault(const Constant(''))(); // Optional completion note

  @override
  Set<Column> get primaryKey => {id};
}
```

### Pattern 4: ChangesetEngine Registration (CRITICAL)
**What:** New tables MUST be added to `_tableOrder` in changeset_engine.dart
**When to use:** Every time a new CRDT-synced table is added
**Example:**
```dart
// Source: changeset_engine.dart line 58-66
// MUST add in dependency order (habits before habit_completions — FK constraint)
static const _tableOrder = [
  'areas',
  'projects',
  'contexts',
  'tags',
  'tasks',
  'subtasks',
  'task_tags',
  'habits',              // NEW — no FK deps except tasks (optional)
  'habit_completions',   // NEW — FK to habits
];
```

### Pattern 5: Computed Streak Algorithm
**What:** Pure Dart function computing current/best streaks from completion history
**When to use:** Wherever streak data is needed; never store streaks
**Example:**
```dart
// Source: Conceptual, pattern similar to review_repository.dart computeStreak()
abstract final class StreakEngine {
  /// Computes streak data for a habit from its completion history.
  ///
  /// Parameters:
  /// - [completions]: All completions for this habit, sorted by date descending
  /// - [frequency]: daily, weekdays, or weekly
  /// - [graceDays]: 0, 1, or 2 missed days allowed without breaking streak
  /// - [skips]: Skip entries (type='skipped') — streak continues through skips
  ///
  /// Returns (current, best) streak counts.
  static ({int current, int best}) compute({
    required List<HabitCompletionModel> completions,
    required HabitFrequency frequency,
    required int graceDays,
  }) {
    // 1. Build a Set<DateTime> of completion dates (date-only, no time)
    // 2. Build a Set<DateTime> of skip dates
    // 3. Walk backwards from today, day by day:
    //    - If date is in completions: streak++
    //    - If date is in skips: streak++ (skips don't break)
    //    - If date is NOT an expected day (weekend for weekdays freq): skip
    //    - If date is missed: grace counter++
    //      - If grace counter > graceDays: streak broken
    // 4. Track best streak across all contiguous runs
    // 5. Return (current: currentRun, best: maxRun)
  }
}
```

### Pattern 6: Bidirectional Task-Habit Completion Bridge
**What:** Cross-repository coordination when completing habits or linked tasks
**When to use:** When a habit has a `linkedTaskId`
**Example:**
```dart
// In habit_providers.dart — mutation notifier
Future<void> completeHabitForToday(String habitId) async {
  final habit = await ref.read(habitRepositoryProvider).getHabit(habitId);
  
  // 1. Insert completion record
  await ref.read(habitRepositoryProvider).completeForDate(
    habitId: habitId,
    date: DateTime.now(),
  );

  // 2. If linked task exists, auto-complete it
  if (habit?.linkedTaskId != null) {
    final taskRepo = ref.read(taskRepositoryProvider);
    final task = await taskRepo.watchTaskById(habit!.linkedTaskId!).first;
    if (task != null && !task.isCompleted) {
      if (task.recurrenceRule != null) {
        await taskRepo.completeRecurringTask(task.id);
      } else {
        await taskRepo.completeTask(task.id);
      }
      // Show cross-completion toast
    }
  }

  // 3. Check if ALL habits are done today → confetti
}
```

### Anti-Patterns to Avoid
- **Storing streak counts as columns:** CRDT sync, undo, timezone changes ALL cause drift. Compute from completions every time (~1ms for 365 rows).
- **Direct repository coupling:** Don't import TaskRepository in HabitRepository. Use provider-level coordination in the presentation layer.
- **Using `completeRecurringTask()` UUID for streak tracking:** `completeRecurringTask()` creates a NEW UUIDv7 for the next occurrence. If habits tracked via task IDs, the ID changes every completion. Habits need their own stable ID.
- **Toggle completion behavior:** CONTEXT.md explicitly says undo via snackbar toast, NOT tap-to-toggle. Second tap on completed habit does nothing (or opens detail page).
- **Hardcoded green/amber/red for streak states:** CONTEXT.md says use warm palette colors from app theme.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| RRULE parsing for weekday detection | Custom weekday frequency parser | `rrule` package (already in pubspec) | RFC 5545 compliance, handles edge cases |
| Confetti celebration | Custom particle system | `confetti` package (already in pubspec) | Already used in review celebrations, proven pattern |
| Date arithmetic edge cases | Manual DateTime math | `DateTime.difference()` + careful date normalization | Timezone, DST transitions, leap years |
| UUIDv7 ID generation | Custom ID generator | `uuid` package `Uuid().v7()` | Project-wide pattern, time-ordered IDs |
| CRDT metadata stamping | Manual HLC management | `CrdtMetadata.stamp(_hlcService)` | Existing pattern used in all repositories |

**Key insight:** The heatmap grid IS worth hand-building (~100 lines CustomPainter) because third-party packages don't match the warm palette and interaction model (cell tap → completion note). The project already uses CustomPainter patterns in the celebration overlay.

## Common Pitfalls

### Pitfall 1: Forgetting ChangesetEngine._tableOrder Registration
**What goes wrong:** New tables are created but data never syncs between devices
**Why it happens:** `_tableOrder` whitelist controls which tables are exported/imported; tables not listed are invisible to sync
**How to avoid:** Add `'habits'` and `'habit_completions'` to `_tableOrder` in dependency order (habits before habit_completions)
**Warning signs:** Habits work on one device but don't appear on synced device

### Pitfall 2: Date Normalization for Streak Computation
**What goes wrong:** Same-day completions counted as different days; timezone shift creates phantom gaps
**Why it happens:** `DateTime.now()` includes time component; comparing full DateTimes fails
**How to avoid:** Always normalize to date-only: `DateTime(dt.year, dt.month, dt.day)` before comparisons. Store `completedDate` as the date the user is completing FOR (which may be up to 3 days back for backfill), not the wall-clock timestamp.
**Warning signs:** Streak breaks at midnight, streak miscounts with backfill

### Pitfall 3: Recurring Task Completion Creating New UUIDs
**What goes wrong:** `completeRecurringTask()` marks the current task complete and creates a new task with a new UUIDv7. If the habit tracks the old task ID, the link breaks.
**Why it happens:** The recurring task pattern is designed for one-off completions, not persistent identity
**How to avoid:** The habit's `linkedTaskId` must be updated to point to the NEW task ID after `completeRecurringTask()` returns the new ID. Or: the bidirectional bridge finds the linked task by looking at the habit's `linkedTaskId`, completes it, gets the new ID, and updates `linkedTaskId` on the habit.
**Warning signs:** Habit shows linked task that's already completed; completing task doesn't mark habit done

### Pitfall 4: Weekly Habit Streak Logic Differs from Daily
**What goes wrong:** Weekly habits ("3 times per week") need per-week counting, not per-day gap detection
**Why it happens:** Daily streak = consecutive days; weekly streak = consecutive weeks meeting target
**How to avoid:** StreakEngine must branch on frequency: daily/weekdays → day-based gap walking; weekly → week-based counting (ISO week boundaries, count completions per week, compare against `weeklyTarget`)
**Warning signs:** Weekly habit with 3/3 completions on Mon/Wed/Fri shows streak=1 instead of continuing

### Pitfall 5: Skip Days Interacting with Grace Period
**What goes wrong:** Skip days consume grace period, causing unexpected streak breaks
**Why it happens:** Both skip days and grace days handle "missing" days but with different semantics
**How to avoid:** Skip days (type='skipped' in completions table) are treated as "present" — they don't consume grace days. Grace days only activate for days with NO entry (neither completed nor skipped). Skip day limit (1-2 per week) is enforced at the UI/validation layer, not the streak engine.
**Warning signs:** User skips a day, misses next day, grace period appears to be shorter than configured

### Pitfall 6: @DriftDatabase Tables List Not Updated
**What goes wrong:** Code generation fails or tables aren't accessible via the database
**Why it happens:** Drift requires ALL tables listed in the `@DriftDatabase` annotation
**How to avoid:** Add `Habits` and `HabitCompletions` to the `tables:` list, and `HabitDao` + `HabitCompletionDao` to the `daos:` list, then run `dart run build_runner build`
**Warning signs:** Compilation errors about unknown table references

### Pitfall 7: Branch Index Collision in Router
**What goes wrong:** Adding a new branch to StatefulShellRoute at wrong index shifts all existing branch indices
**Why it happens:** Branch indices 0-14 are hardcoded in sidebar.dart
**How to avoid:** Add Habits as branch index 15 (after Settings at 14). Update sidebar.dart to reference the correct index for the new Habits item. This pattern was established when adding Dashboard, Clarify, etc.
**Warning signs:** Tapping Habits navigates to Settings; sidebar highlights wrong item

## Code Examples

### Habits Table Definition (verified pattern)
```dart
// Source: Pattern from tasks_table.dart (project convention)
import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';

class Habits extends Table with CrdtColumns {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get emoji => text().withDefault(const Constant(''))();
  TextColumn get frequency => text().withDefault(const Constant('daily'))();
  IntColumn get weeklyTarget => integer().withDefault(const Constant(1))();
  IntColumn get graceDays => integer().withDefault(const Constant(1))();
  IntColumn get maxSkipsPerWeek => integer().withDefault(const Constant(1))();
  TextColumn get timeOfDay => text().withDefault(const Constant('anytime'))();
  TextColumn get linkedTaskId => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
```

### HabitModel Domain Object (verified pattern)
```dart
// Source: Pattern from task_model.dart, review_session_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'habit_model.freezed.dart';

@freezed
abstract class HabitModel with _$HabitModel {
  const factory HabitModel({
    required String id,
    required String title,
    required DateTime createdAt,
    @Default('') String emoji,
    @Default('daily') String frequency,
    @Default(1) int weeklyTarget,
    @Default(1) int graceDays,
    @Default(1) int maxSkipsPerWeek,
    @Default('anytime') String timeOfDay,
    String? linkedTaskId,
    @Default(0) int sortOrder,
    @Default(false) bool isArchived,
  }) = _HabitModel;
}
```

### HeatmapGrid CustomPainter (recommended approach)
```dart
// Source: Agent recommendation — CustomPainter pattern from celebration_overlay.dart
class HeatmapGrid extends StatelessWidget {
  const HeatmapGrid({
    required this.completions,  // Map<DateTime, CompletionType> — date-only keys
    this.weeks = 16,            // Number of weeks to show
    this.cellSize = 14.0,
    this.cellSpacing = 3.0,
    this.onCellTap,
    super.key,
  });

  final Map<DateTime, CompletionType> completions;
  final int weeks;
  final double cellSize;
  final double cellSpacing;
  final ValueChanged<DateTime>? onCellTap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(
        weeks * (cellSize + cellSpacing),
        7 * (cellSize + cellSpacing),
      ),
      painter: _HeatmapPainter(
        completions: completions,
        weeks: weeks,
        cellSize: cellSize,
        cellSpacing: cellSpacing,
        isDark: AppColors.isDark(context),
      ),
    );
  }
}

// CompletionType determines cell color:
// completed → warmAmber (full opacity)
// skipped → warmAmber (dimmed, ~30% opacity)
// missed → background color (empty cell)
// today → border highlight
```

### Repository Provider Pattern (verified pattern)
```dart
// Source: Pattern from task_repository.dart, review_repository.dart
@riverpod
HabitRepository habitRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final hlcService = ref.watch(hlcServiceProvider);
  final syncHook = ref.watch(syncHookProvider);
  return HabitRepository(
    db.habitDao,
    db.habitCompletionDao,
    hlcService,
    onMutation: syncHook,
  );
}
```

### Sidebar Integration (verified pattern)
```dart
// Source: Pattern from sidebar.dart — add as branch 15
// In sidebar.dart top group:
_buildItem(
  index: 15,  // New branch index
  icon: Icons.loop_rounded,  // Or a chain link icon
  label: 'Habits',
),

// In app_router.dart — add branch 15:
// 15: Habits
StatefulShellBranch(
  routes: [
    GoRoute(
      path: '/habits',
      pageBuilder: (context, state) => _fadeThroughOrNone(
        context: context,
        state: state,
        child: const HabitListPage(),
      ),
      routes: [
        GoRoute(
          path: ':habitId',
          pageBuilder: (context, state) {
            final habitId = state.pathParameters['habitId']!;
            return _sharedAxisOrNone(
              context: context,
              state: state,
              child: HabitDetailPage(habitId: habitId),
            );
          },
        ),
      ],
    ),
  ],
),
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Stored streak counters | Computed from history | Always best practice for CRDT apps | Avoids sync drift, undo inconsistency |
| Punitive streak resets | Grace periods + compassionate tone | Modern habit apps (2023+) | Better user retention, aligns with GTD stress-free philosophy |
| External heatmap packages | CustomPainter (~100 lines) | Project convention | Full control over warm palette, interaction model, no dependency risk |
| Habits as task metadata | Separate habits table | Phase 12 architecture decision | Stable identity (tasks get new UUIDs on recurrence completion) |

**Deprecated/outdated:**
- `withOpacity()` — use `withValues(alpha:)` instead (Flutter 3.x deprecation, project decision from 10-03)
- `activeColor` on Switch — use `activeThumbColor` (project decision from 11-02)
- `asData?.value?.length` — use `asData?.value.length` (value is non-null when asData is non-null, project decision 11-03)

## Open Questions

1. **Emoji Picker Implementation**
   - What we know: CONTEXT.md says "user-chosen emoji via emoji picker"
   - What's unclear: No emoji picker package in pubspec. Options: `emoji_picker_flutter` package or a simple curated grid of ~50 habit-relevant emojis
   - Recommendation: Start with a curated grid of 30-50 emojis in a dialog (exercise, reading, meditation, water, sleep, etc.) — avoids adding a heavy package dependency. Can upgrade to full picker later if users want it.

2. **Habit Tags/Categories Storage**
   - What we know: CONTEXT.md says "habits support optional tags/categories for grouping and filtering"
   - What's unclear: Whether to reuse existing `tags` table with a `habit_tags` junction table, or use a simpler JSON array column on the habits table
   - Recommendation: Use the existing `tags` table + new `habit_tags` junction table (mirrors `task_tags` pattern). This keeps tag management unified and reuses existing tag CRUD.

3. **Dashboard Widget Integration Point**
   - What we know: Dashboard widget goes on the review dashboard page, weekly review needs habit summary
   - What's unclear: Whether to modify `review_dashboard_page.dart` directly or create a composable widget
   - Recommendation: Create `HabitDashboardWidget` as a standalone widget imported into `review_dashboard_page.dart`. Create `HabitReviewWidget` for the review wizard. Both consume the same habit providers.

## Sources

### Primary (HIGH confidence)
- Project source code — `database.dart`, `changeset_engine.dart`, `task_repository.dart`, `review_repository.dart`, `settings_repository.dart`, `app_router.dart`, `sidebar.dart` (verified patterns for all architectural decisions)
- Project `ROADMAP.md` — Phase 12 notes with critical P3, P10 flags about stable identity and sync registration
- Project `12-CONTEXT.md` — All user decisions locked

### Secondary (MEDIUM confidence)
- `/simolus3/drift` Context7 — Migration API (`m.createTable()`, `m.addColumn()`) verified
- `contribution_heatmap` pub.dev — Evaluated as alternative; decided against (warm palette customization, dependency weight)
- `flutter_heatmap_calendar` pub.dev — Evaluated; unmaintained (2023), poor quality

### Tertiary (LOW confidence)
- None — all findings verified against primary sources

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all libraries already in pubspec, patterns proven through 11 phases
- Architecture: HIGH — follows established feature module pattern, schema migration v1-v7 all successful
- Streak algorithm: HIGH — pure Dart computation, well-understood problem domain, similar to review streak already implemented
- Heatmap widget: HIGH — CustomPainter is standard Flutter, warm palette colors already defined in AppColors
- Bidirectional link: MEDIUM — novel cross-repository pattern, needs careful provider-level coordination to avoid circular dependencies
- Pitfalls: HIGH — all based on actual codebase analysis (UUIDv7 rotation in `completeRecurringTask`, `_tableOrder` whitelist, branch indices)

**Research date:** 2026-03-08
**Valid until:** 2026-04-08 (stable — all dependencies pinned, patterns established)
