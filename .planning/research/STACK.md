# Technology Stack — v1.2 Daily Driver

**Project:** TaskGTD
**Milestone:** v1.2 — Energy, Time Estimates, Habits, Focus Mode, Settings, UX Polish
**Researched:** 2026-03-08
**Overall Confidence:** HIGH

<stack_compact>
**v1.2 adds ZERO new pub dependencies.** All features build on existing stack.

| Feature | Implementation Approach | New Dependencies |
|---------|------------------------|------------------|
| Energy levels | Drift column + enum + Freezed field | None |
| Time estimates | Drift column + int minutes + Freezed field | None |
| Habit tracking + streaks | New Drift tables + domain logic + Riverpod providers | None |
| Focus mode timer | `dart:async` Timer.periodic + Riverpod Notifier | None |
| Circular countdown UI | Custom `CustomPainter` (50 lines) | None |
| Timer completion sound | `audioplayers` ^5.3.1 | **One new dep** (optional) |
| Comprehensive settings | Extend existing Settings KV table + SettingsKeys | None |
| Right-click context menus | Already implemented (showMenu + onSecondaryTapDown) | None |
| Batch operations | Riverpod Notifier + multi-select state | None |
| Inline editing | TextEditingController + FocusNode in existing TaskRow | None |

**One optional new dependency:** `audioplayers` ^5.3.1 for focus timer completion sound. Can be deferred — system notification bell via `flutter_local_notifications` (already in project) is an alternative.

**Avoid:** circular_countdown_timer (pulls in unnecessary widget for a 50-line CustomPainter), shared_preferences (redundant with existing Drift Settings table), any habit-tracking packages (too opinionated, need GTD-integrated model), flutter_heatmap_calendar (overkill for streak display).
</stack_compact>

---

## Executive Summary

v1.2's features are primarily **domain logic and data model extensions**, not UI infrastructure. The existing stack (Flutter 3.41, Drift 2.32, Riverpod 3.x, Freezed 3.x, flutter_animate 4.5.2, fl_chart 1.1.1) already covers every UI need. The work is in Drift schema migrations, new Freezed models, Riverpod providers, and widget composition — not new library integration.

The only genuinely new capability gap is **audio playback** for the focus timer completion sound. Even this is optional since the existing `flutter_local_notifications` package can trigger a system notification bell.

---

## Schema Changes (Drift)

### Tasks Table — Add Energy & Time Estimate Columns

**Schema version: 7** (currently at 6)

```dart
// In tasks_table.dart — add to Tasks class:

/// Energy level required: 'high', 'medium', 'low'. Nullable for
/// backwards compatibility — null treated as unset (medium default in UI).
TextColumn get energyLevel => text().nullable()();

/// Estimated time in minutes. Nullable — null means "no estimate".
/// Stored as integer, displayed as "5m", "15m", "30m", "1h", "2h", "4h+".
IntColumn get estimatedMinutes => integer().nullable()();
```

**Migration:**

```dart
if (from < 7) {
  await m.addColumn(tasks, tasks.energyLevel);
  await m.addColumn(tasks, tasks.estimatedMinutes);
}
```

**Rationale:** These are simple nullable columns with no default — existing tasks get `null` (displayed as "unset" in UI). No data backfill needed. Energy is a text column (not int) because the enum values ('high', 'medium', 'low') are more readable in the database and match the existing pattern for `status` and `eisenhowerQuadrant`. Time estimate is integer minutes because all arithmetic (filtering, summing for focus mode) is numeric.

**Confidence:** HIGH — follows exact same pattern as eisenhowerQuadrant column added in migration v4.

### New Tables — Habit Tracking

**Schema version: 8** (or combined with v7)

```dart
// New table: habits.dart
/// Habit definitions — what habits the user is tracking.
/// Uses CrdtColumns for sync since habits should sync across devices.
class Habits extends Table with CrdtColumns {
  TextColumn get id => text()();              // UUIDv7
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().withDefault(const Constant(''))();
  
  /// Frequency: 'daily', 'weekly', 'weekdays', or RRULE string
  /// for custom schedules. Daily is the common case.
  TextColumn get frequency => text().withDefault(const Constant('daily'))();
  
  /// Optional target count per period (e.g., "drink 8 glasses").
  /// Null means boolean completion (done/not done).
  IntColumn get targetCount => integer().nullable()();
  
  /// Sort order for habit list display.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  
  /// When the habit was created (for streak anchoring).
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  
  /// Optional link to a recurring task that triggers this habit.
  TextColumn get linkedTaskId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// New table: habit_completions.dart
/// Daily completion records for habits.
/// Each row = "habit X was completed on date Y".
/// Uses CrdtColumns for sync.
class HabitCompletions extends Table with CrdtColumns {
  TextColumn get id => text()();              // UUIDv7
  TextColumn get habitId => text().references(Habits, #id)();
  
  /// Date of completion (date only, no time — stored as midnight UTC).
  DateTimeColumn get completedDate => dateTime()();
  
  /// For count-based habits: how many units completed that day.
  /// For boolean habits: always 1.
  IntColumn get count => integer().withDefault(const Constant(1))();
  
  /// Optional notes for the day's completion.
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Migration:**

```dart
if (from < 8) {
  await m.createTable(habits);
  await m.createTable(habitCompletions);
}
```

**Rationale for separate tables (not reusing Tasks):**
- Habits have different lifecycle: they don't flow through GTD pipeline (Inbox → Clarify → Organize)
- Habits need per-day completion records (many-to-one with habit), tasks have single completion
- Streak calculation requires querying completion dates — separate table enables efficient SQL
- Habits sync via CRDT (same as tasks) but don't need contexts, Eisenhower, projects, etc.
- The `linkedTaskId` FK allows connecting a habit to a recurring task for users who want both

**Confidence:** HIGH — follows Drift table patterns established in the codebase.

### Settings Keys — New Entries

No schema change needed. The existing `Settings` key-value table handles this:

```dart
// Add to settings_model.dart SettingsKeys:

/// Whether sync is enabled: 'true' or 'false'. Default 'false'.
static const String syncEnabled = 'sync_enabled';

/// Sync directory path (platform-specific). Default empty.
static const String syncDirectory = 'sync_directory';

/// Sync transport type: 'icloud' or 'syncthing'. Default empty.
static const String syncTransport = 'sync_transport';

/// Focus mode default duration in minutes: '25', '50', '90'. Default '25'.
static const String focusDefaultDuration = 'focus_default_duration';

/// Whether to play sound on focus timer completion: 'true' or 'false'.
static const String focusCompletionSound = 'focus_completion_sound';

/// Whether to show energy level badges on task rows: 'true' or 'false'.
static const String showEnergyBadges = 'show_energy_badges';

/// Whether to show time estimate badges on task rows: 'true' or 'false'.
static const String showTimeBadges = 'show_time_badges';

/// Habit tracking widget position: 'sidebar' or 'dashboard'. Default 'sidebar'.
static const String habitWidgetPosition = 'habit_widget_position';
```

**Confidence:** HIGH — extends existing pattern, no migration needed.

---

## Domain Models (Freezed)

### Energy Level Enum

```dart
// New file: lib/features/tasks/domain/energy_level.dart

/// GTD energy level for task filtering.
///
/// Used in Focus Mode to match available energy to task requirements,
/// and in context-filtered views to further narrow "what can I do right now?"
enum EnergyLevel {
  high,
  medium,
  low;

  String get label => switch (this) {
    EnergyLevel.high => 'High',
    EnergyLevel.medium => 'Medium',
    EnergyLevel.low => 'Low',
  };

  String get dbValue => switch (this) {
    EnergyLevel.high => 'high',
    EnergyLevel.medium => 'medium',
    EnergyLevel.low => 'low',
  };

  IconData get icon => switch (this) {
    EnergyLevel.high => Icons.bolt_rounded,
    EnergyLevel.medium => Icons.battery_std_rounded,
    EnergyLevel.low => Icons.battery_1_bar_rounded,
  };

  Color get color => switch (this) {
    EnergyLevel.high => const Color(0xFFE8A838),  // warm amber
    EnergyLevel.medium => const Color(0xFF4A90D9), // primary blue
    EnergyLevel.low => const Color(0xFF8E9AAF),    // muted gray
  };

  static EnergyLevel? fromString(String? value) => switch (value) {
    'high' => EnergyLevel.high,
    'medium' => EnergyLevel.medium,
    'low' => EnergyLevel.low,
    _ => null,
  };
}
```

**Pattern:** Mirrors `Eisenhower` enum exactly — `.fromString()`, `.dbValue`, `.label`, `.icon`, `.color`.

### TaskModel Extension

```dart
// Add to TaskModel factory:
/// Energy level: high, medium, low. Null = unset.
String? energyLevel,

/// Estimated time in minutes. Null = no estimate.
int? estimatedMinutes,
```

### HabitModel & HabitCompletionModel

```dart
// New Freezed models following existing conventions:

@freezed
abstract class HabitModel with _$HabitModel {
  const factory HabitModel({
    required String id,
    required String name,
    @Default('') String description,
    @Default('daily') String frequency,
    int? targetCount,
    @Default(0) int sortOrder,
    required DateTime createdAt,
    String? linkedTaskId,
    // Computed fields (not stored):
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    @Default(false) bool completedToday,
  }) = _HabitModel;
}

@freezed
abstract class HabitCompletionModel with _$HabitCompletionModel {
  const factory HabitCompletionModel({
    required String id,
    required String habitId,
    required DateTime completedDate,
    @Default(1) int count,
    @Default('') String notes,
  }) = _HabitCompletionModel;
}
```

**Confidence:** HIGH — follows existing TaskModel/SubtaskModel pattern exactly.

---

## State Management (Riverpod)

### Focus Mode Timer

The countdown timer is a classic Riverpod `Notifier` with `Timer.periodic`:

```dart
// lib/features/focus/presentation/providers/focus_timer_provider.dart

@freezed
abstract class FocusTimerState with _$FocusTimerState {
  const factory FocusTimerState({
    @Default(25) int durationMinutes,
    @Default(0) int elapsedSeconds,
    @Default(false) bool isRunning,
    @Default(false) bool isCompleted,
    String? activeTaskId,
  }) = _FocusTimerState;
}

@riverpod
class FocusTimer extends _$FocusTimer {
  Timer? _timer;

  @override
  FocusTimerState build() {
    ref.onDispose(() => _timer?.cancel());
    return const FocusTimerState();
  }

  void start(int durationMinutes, {String? taskId}) {
    _timer?.cancel();
    state = FocusTimerState(
      durationMinutes: durationMinutes,
      activeTaskId: taskId,
      isRunning: true,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final totalSeconds = state.durationMinutes * 60;
      if (state.elapsedSeconds >= totalSeconds - 1) {
        _timer?.cancel();
        state = state.copyWith(
          elapsedSeconds: totalSeconds,
          isRunning: false,
          isCompleted: true,
        );
      } else {
        state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
      }
    });
  }

  void pause() { /* ... */ }
  void resume() { /* ... */ }
  void reset() { /* ... */ }
}
```

**Why NOT a StreamProvider:** The timer needs imperative control (start/pause/resume/reset). A `Notifier` with internal `Timer.periodic` is the established Riverpod pattern — confirmed in Riverpod docs (ref.onDispose for cleanup).

**Why NOT a separate timer package:** `dart:async` `Timer.periodic` is 3 lines of code. Packages like `circular_countdown_timer` couple the timer logic to a specific UI widget, preventing reuse across focus mode views.

**Confidence:** HIGH — Riverpod Tick example in official docs uses exactly this pattern.

### Batch Selection State

```dart
@riverpod
class BatchSelection extends _$BatchSelection {
  @override
  Set<String> build() => {};

  void toggle(String taskId) {
    if (state.contains(taskId)) {
      state = {...state}..remove(taskId);
    } else {
      state = {...state, taskId};
    }
  }

  void selectAll(List<String> taskIds) => state = taskIds.toSet();
  void clear() => state = {};
  bool get isActive => state.isNotEmpty;
}
```

**Pattern:** Simple `Set<String>` state. Batch operations (move, delete, set energy, set context) read this set and apply mutations via existing repository methods in a loop with `batch()`.

### Habit Streak Calculation

```dart
// Pure Dart domain logic — no external package needed.
abstract final class StreakCalculator {
  /// Calculate current streak from a sorted list of completion dates.
  static int currentStreak(List<DateTime> completionDates) {
    if (completionDates.isEmpty) return 0;
    
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    var streak = 0;
    var checkDate = todayDate;
    
    final dateSet = completionDates
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet();
    
    while (dateSet.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    
    return streak;
  }
  
  static int longestStreak(List<DateTime> completionDates) {
    // Similar backward scan tracking max consecutive run
  }
}
```

**Why not store streak as a column:** Streaks are derived data. Storing them creates sync conflicts (two devices complete on the same day, streak column conflicts). Computing from `habit_completions` is correct-by-construction and CRDT-safe.

**Confidence:** HIGH — standard algorithm, no library needed.

---

## UI Components

### Circular Timer Widget (Focus Mode)

```dart
// Custom painter — ~50 lines, no package needed.
class CircularTimerPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color backgroundColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    
    // Background circle
    canvas.drawCircle(center, radius, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = backgroundColor);
    
    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // Start from top
      2 * pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = progressColor,
    );
  }
}
```

**Why not circular_countdown_timer package (607 likes):** It's a full widget with its own controller, text formatting, and state management. We already have Riverpod managing timer state. Adding the package means fighting two state management systems. A 50-line CustomPainter reads from the Riverpod provider's `elapsedSeconds / totalSeconds` — simpler, more maintainable, fully themeable.

### Streak Visualization

Options (all built-in, no packages):

1. **Row of dots** — Last 7 days, filled/unfilled circles. Simple Row + Container with BoxDecoration.
2. **Number badge** — "🔥 12" with the streak count. Text widget + emoji or Icon.
3. **Mini heatmap** — 4-week grid using GridView + Container with color intensity. ~30 lines.

**Recommendation:** Start with the dot row (7 days) + number badge. Add heatmap only if users want it. All implementable with Flutter primitives.

**Why not flutter_heatmap_calendar:** GitHub-style full-year heatmap is overkill for daily habit streaks in a task manager. The package is also designed for mobile scroll, not desktop sidebar.

### Right-Click Context Menus

**Already implemented** in `task_row.dart` line 481 (`_showContextMenu`). The current implementation uses:

```dart
GestureDetector(
  onSecondaryTapDown: (details) {
    _showContextMenu(details.globalPosition);
  },
  child: /* row content */,
)
```

with `showMenu<String>()` for the popup. This pattern is correct for desktop and matches Flutter's recommended approach.

**v1.2 enhancement plan:**
- Extract reusable `TaskContextMenu` widget from `TaskRow._showContextMenu()`
- Add energy level, time estimate, and batch selection items to the menu
- Share the same menu builder between task list pages
- No new package needed — `showMenu` + `PopupMenuItem` + `PopupMenuDivider` cover all cases

### Inline Editing

Pattern: Replace the task title `Text` widget with a `TextField` on double-click.

```dart
// In TaskRow — toggle between display and edit mode:
GestureDetector(
  onDoubleTap: () => setState(() => _isEditing = true),
  child: _isEditing
    ? TextField(
        controller: _editController..text = widget.task.title,
        autofocus: true,
        onSubmitted: (value) {
          ref.read(taskDetailMutationsProvider(widget.task.id).notifier)
              .updateTitle(value);
          setState(() => _isEditing = false);
        },
        onTapOutside: (_) => setState(() => _isEditing = false),
      )
    : Text(widget.task.title, /* existing style */),
)
```

**No new package needed.** Flutter's `TextField` with `autofocus: true` + `onSubmitted` + `onTapOutside` handles the full inline editing lifecycle.

---

## Comprehensive Settings Page

The existing `SettingsPage` already has Appearance, Weekly Review, and Notifications sections. v1.2 extends this:

### New Sections to Add

| Section | Controls | Implementation |
|---------|----------|----------------|
| **Sync** | Enable/disable toggle, directory picker, transport selector | Read/write `SettingsKeys.syncEnabled/syncDirectory/syncTransport` |
| **Task Display** | Show energy badges toggle, show time badges toggle | Read/write new SettingsKeys |
| **Focus Mode** | Default duration selector (25/50/90 min), completion sound toggle | Read/write new SettingsKeys |
| **Habits** | Widget position (sidebar/dashboard) | Read/write new SettingsKeys |
| **Data** | Export, import, reset (future) | Direct repository calls |

### Directory Picker for Sync Path

Flutter desktop doesn't have a built-in directory picker, but the project already uses `path_provider` ^2.1.5. For a sync directory picker:

**Option A (Recommended):** Text field where user pastes/types the path + validation. Simplest, no new dependency, works on both Linux and macOS.

**Option B:** `file_picker` package (5.9k likes, ^9.2.0) for native directory picker dialog. Adds one dependency but provides native OS dialog.

**Recommendation:** Start with Option A (text field). The sync directory is set once and rarely changed. A native picker is a nice-to-have UX improvement but not essential for v1.2.

---

## Optional New Dependency: audioplayers

### Case For

Focus mode timer completion benefits from an audible signal. A gentle bell/chime when the timer ends is a standard Pomodoro feature. `audioplayers` ^5.3.1 is the canonical Flutter audio package:

| Attribute | Value |
|-----------|-------|
| Package | `audioplayers` |
| Version | ^5.3.1 |
| Likes | 3.2k |
| Publisher | bluefireteam |
| Platforms | Android, iOS, Linux, macOS, Windows, Web |
| Desktop support | Linux (via GStreamer), macOS (native AVFoundation) |
| Size impact | ~30KB Dart + platform plugin |

**Usage in project:**

```dart
// In FocusTimer provider — on completion:
final player = AudioPlayer();
await player.play(AssetSource('sounds/timer-bell.wav'), mode: PlayerMode.lowLatency);
ref.onDispose(() => player.dispose());
```

### Case Against

- `flutter_local_notifications` (already in project) can trigger a system notification with sound
- One more native plugin to maintain across Linux and macOS
- Linux requires GStreamer libs installed (usually present on GNOME/KDE desktops)

### Recommendation

**Defer audioplayers to a UX polish pass.** Use `flutter_local_notifications` for the timer completion signal initially — it's already a dependency and triggers a native notification bell. Add `audioplayers` only if users want an in-app sound without a notification banner.

**Confidence:** MEDIUM — audioplayers Linux desktop support is documented but not as battle-tested as mobile.

---

## What NOT to Add

| Package | Why Not | Use Instead |
|---------|---------|-------------|
| `circular_countdown_timer` ^0.2.4 | Brings its own state management (CountDownController), conflicts with Riverpod-managed timer state. 607 likes but designed for standalone widget, not integration with existing state. | Custom `CustomPainter` (50 lines) reading Riverpod state |
| `shared_preferences` ^2.5.0 | Redundant. The project already has a Drift `Settings` key-value table that serves the same purpose. Adding shared_preferences creates two sources of truth for settings. | Existing `SettingsDao` + `SettingsRepository` |
| `hive` / `isar` | Sometimes suggested for habit data. Redundant — Drift SQLite handles all persistence needs. Adding a second database engine would be architectural confusion. | Drift tables for habits + completions |
| `habit_tracker` (any pub package) | All pub habit-tracker packages are opinionated full-app solutions, not composable libraries. They dictate UI, state management, and data models. | Custom domain models + Drift tables + Riverpod providers |
| `flutter_heatmap_calendar` | Full-year GitHub-style heatmap is wrong UX for a GTD task manager sidebar. Visually heavy, mobile-oriented scroll. | Simple 7-dot row or mini-grid with Container + BoxDecoration |
| `pomodoro_timer` (any) | Same issue as countdown timer packages — couples timer logic to UI widget. | `dart:async` Timer.periodic + Riverpod Notifier |
| `file_picker` ^9.2.0 | Nice-to-have for sync directory selection but adds a native plugin dependency for a one-time-use feature. | Text field with path validation for v1.2 |
| `percent_indicator` ^4.2.5 | Already in v1.0 research but not needed for v1.2 specifically. Habit progress can use Flutter's built-in `LinearProgressIndicator` or a simple Container with fractional width. | Flutter SDK `LinearProgressIndicator` or custom Container |
| `fl_chart` ^1.1.1 | Already in project from v1.0. No new chart types needed for v1.2 — habit visualization uses simple dots/numbers, not charts. | Existing fl_chart if dashboard graphs needed |

---

## Integration Points with Existing Code

### Energy & Time in TaskRow

The existing `TaskRow` trailing section (line 410-467) already shows Eisenhower icon, recurrence, subtask count, and due date. Energy and time estimate badges slot in naturally:

```dart
// After Eisenhower icon, before recurrence indicator:

// Energy level badge
if (widget.task.energyLevel != null)
  Tooltip(
    message: energy.label,
    child: Icon(energy.icon, size: 14, color: energy.color),
  ),

// Time estimate badge
if (widget.task.estimatedMinutes != null)
  Text(
    _formatMinutes(widget.task.estimatedMinutes!),
    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
  ),
```

### Focus Mode Task Filtering

Focus mode needs to query tasks by energy + time estimate + context:

```dart
// In TaskDao — new query method:
Future<List<Task>> getTasksForFocus({
  required int maxMinutes,
  String? energyLevel,
  String? contextId,
}) {
  final query = select(tasks)
    ..where((t) => t.status.equals('next_action'))
    ..where((t) => t.isCompleted.equals(false))
    ..where((t) => t.estimatedMinutes.isSmallerOrEqualValue(maxMinutes));
  
  if (energyLevel != null) {
    query.where((t) => t.energyLevel.equals(energyLevel));
  }
  if (contextId != null) {
    query.where((t) => t.contextId.equals(contextId));
  }
  
  return query.get();
}
```

### Habit ↔ Recurring Task Link

The `linkedTaskId` FK on `Habits` connects to existing recurring tasks. When a linked recurring task is completed, the habit completion is automatically recorded:

```dart
// In task completion logic — after marking task complete:
if (task.recurrenceRule != null) {
  final linkedHabit = await habitDao.getByLinkedTaskId(task.id);
  if (linkedHabit != null) {
    await habitCompletionDao.recordCompletion(linkedHabit.id, DateTime.now());
  }
}
```

### Settings Page Sections

The existing `SettingsPage` uses a `ListView` with section headers + dividers. New sections follow the same pattern — add below existing Notifications section:

```
Appearance (existing)
  ├── Theme mode
  └── List density
Weekly Review (existing)
  └── Review day
Notifications (existing)
  └── Reminder timing
─────────────────────── (new sections below)
Task Display (new)
  ├── Show energy badges
  └── Show time estimate badges  
Focus Mode (new)
  ├── Default duration
  └── Completion sound
Sync (new — deferred from v1.0 Phase 4)
  ├── Enable/disable toggle
  ├── Sync directory path
  └── Transport selector
Data (new)
  └── Export / Import
```

---

## Drift Migration Strategy

Current schema version: **6** (ReviewSessions table added last)

Recommended migration plan:

| Version | Changes | Migration Code |
|---------|---------|----------------|
| 7 | Add `energyLevel` TEXT NULL + `estimatedMinutes` INT NULL to `tasks` | `m.addColumn(tasks, tasks.energyLevel)` + `m.addColumn(tasks, tasks.estimatedMinutes)` |
| 8 | Create `habits` + `habit_completions` tables | `m.createTable(habits)` + `m.createTable(habitCompletions)` |

**Why two versions:** Decouples energy/time (which touch the existing tasks table) from habits (entirely new tables). If either migration fails, the other is independent. Matches existing pattern where each migration adds one logical feature.

**Alternative:** Combine into a single version 7 if you prefer fewer migration steps. Both approaches are valid — the codebase's existing pattern does both (v2 was a big multi-table migration, v4-6 were single-column/table each).

**Confidence:** HIGH — Drift migration patterns confirmed via Context7 docs.

---

## Build & Code Generation

No changes to build process. The existing `build_runner` + `freezed` + `riverpod_generator` + `drift_dev` pipeline handles all new models:

```bash
# Same command as always:
dart run build_runner build --delete-conflicting-outputs
```

New files that need code generation:
- `habit_model.dart` → `habit_model.freezed.dart`
- `habit_completion_model.dart` → `habit_completion_model.freezed.dart`
- `focus_timer_provider.dart` → `focus_timer_provider.g.dart`
- `batch_selection_provider.dart` → `batch_selection_provider.g.dart`
- `habit_providers.dart` → `habit_providers.g.dart`
- `database.dart` → `database.g.dart` (regenerated for new tables)

**No new dev dependencies needed.**

---

## Feature-by-Feature Stack Summary

### 1. Energy Levels
- **Data:** Drift nullable TEXT column, Dart enum
- **Model:** Freezed field on TaskModel
- **UI:** Icon + color badge in TaskRow trailing, dropdown in TaskDetailPanel
- **Filtering:** Drift WHERE clause, Riverpod filter provider
- **New deps:** None

### 2. Time Estimates
- **Data:** Drift nullable INTEGER column (minutes)
- **Model:** Freezed field on TaskModel
- **UI:** Text badge in TaskRow trailing, preset selector (5/15/30/60/120 min) in TaskDetailPanel
- **Filtering:** Drift WHERE `<=` clause, used by Focus Mode
- **New deps:** None

### 3. Habit Tracking with Streaks
- **Data:** Two new Drift tables (habits, habit_completions) with CrdtColumns
- **Model:** Two new Freezed models
- **Logic:** Pure Dart `StreakCalculator` class (current streak, longest streak, completion rate)
- **UI:** Habit list in sidebar or dashboard, 7-dot streak row, streak counter badge
- **State:** Riverpod providers for habit list, completion recording, streak computation
- **New deps:** None

### 4. Time-Boxed Focus Mode
- **Timer:** `dart:async` Timer.periodic inside Riverpod Notifier
- **UI:** Custom `CircularTimerPainter` (CustomPainter, ~50 lines), duration selector, task suggestions
- **Task Matching:** Drift query filtering by time estimate ≤ remaining time + energy + context
- **Completion:** `flutter_local_notifications` for sound/alert (already in project)
- **New deps:** None (audioplayers optional later)

### 5. Comprehensive Settings Page
- **Data:** Existing `Settings` key-value table + new SettingsKeys constants
- **UI:** Extend existing `SettingsPage` with new sections
- **Sync UI:** Toggle + text field for path + transport selector (deferred from v1.0)
- **New deps:** None

### 6. UX Polish (Right-Click, Batch, Inline Edit)
- **Right-click:** Extract and enhance existing `_showContextMenu` from TaskRow
- **Batch:** New `BatchSelection` Riverpod Notifier with Set<String> state
- **Inline edit:** TextField swap on double-click in TaskRow
- **New deps:** None

---

## Version Verification

| Package | In pubspec.yaml | Current Latest | Status |
|---------|----------------|----------------|--------|
| drift | ^2.32.0 | 2.32.x | ✅ Current |
| drift_flutter | ^0.3.0 | 0.3.x | ✅ Current |
| flutter_riverpod | ^3.2.1 | 3.2.x | ✅ Current |
| freezed_annotation | ^3.1.0 | 3.1.x | ✅ Current |
| freezed | ^3.2.5 | 3.2.x | ✅ Current |
| riverpod_annotation | ^4.0.2 | 4.0.x | ✅ Current |
| riverpod_generator | ^4.0.0 | 4.0.x | ✅ Current |
| flutter_animate | ^4.5.2 | 4.5.x | ✅ Current |
| fl_chart | Not in pubspec yet | 1.1.1 | Listed in v1.0 research, add if dashboard charts needed |
| flutter_local_notifications | ^19.0.0 | 19.0.x | ✅ Current — use for timer alert |
| go_router | ^17.1.0 | 17.1.x | ✅ Current |

**Confidence:** HIGH — versions verified against pub.dev via Context7 and web search.

---

## Sources

- Drift migrations: Context7 /simolus3/drift — `addColumn`, `createTable`, `alterTable` patterns (HIGH confidence)
- Riverpod Timer pattern: Context7 /rrousselgit/riverpod — `Tick` class with `Timer.periodic` + `ref.onDispose` (HIGH confidence)
- flutter_animate effects: Context7 /gskinner/flutter_animate — shimmer, shake, stagger (HIGH confidence)
- audioplayers desktop: Context7 /bluefireteam/audioplayers — `AssetSource`, `PlayerMode.lowLatency` (MEDIUM confidence)
- Flutter context menus: docs.flutter.dev/release/breaking-changes/context-menus (HIGH confidence)
- Habit streak calculation: Community patterns from c-sharpcorner.com, GitHub repos (MEDIUM confidence — standard algorithm)
- Flutter CustomPainter for circular progress: Flutter SDK documentation (HIGH confidence)
- Existing codebase: Direct code analysis of TaskModel, TaskRow, SettingsPage, database.dart (HIGH confidence)
