# Phase 14: Settings Consolidation - Research

**Researched:** 2026-03-08
**Domain:** Flutter desktop settings UI, tabbed layout, SettingsDao KV store, sync toggle UX, file_picker
**Confidence:** HIGH

## Summary

Phase 14 replaces the existing flat-list SettingsPage with a full-screen categorized settings page using horizontal tabs (Workflow, Appearance, Sync, About). The current settings infrastructure — `SettingsDao` (KV store), `SettingsRepository` (typed accessors), `SettingsKeys` (string constants), and Riverpod stream providers — is mature and well-established across 9 existing keys. This phase adds 8–12 new `SettingsKeys` for v1.2 feature defaults, builds four tab content areas, integrates sync enable/disable with directory picker, and consolidates all existing scattered settings into the new layout.

The codebase already has all the Flutter widget patterns needed: `SegmentedButton` (theme/density), `Slider` with snap presets (focus wizard, engage filter bar), `DropdownButtonFormField` (review day, reminder offset), and toggle `Switch` (engage filter bar). The main new capabilities needed are the `file_picker` package for directory selection and `package_info_plus` for the About tab version display. TabBar/TabController is a standard Flutter pattern — this project doesn't currently use it but the implementation is straightforward.

**Primary recommendation:** Extend the existing `SettingsKeys` + `SettingsRepository` + Riverpod provider pattern for all new settings. Replace the current `SettingsPage` with a `DefaultTabController` + `TabBar` + `TabBarView` layout. Add `file_picker` and `package_info_plus` as new dependencies. Wire sync toggle to `SyncDirectory`/`SyncLifecycle` for enable/disable flow.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Full-screen settings page (not dialog/overlay), accessed via gear icon in header/toolbar
- Back arrow in header navigates to previous view (standard navigation stack)
- Horizontal tab bar at top with text-only labels (no icons): Workflow, Appearance, Sync, About — in that order
- Tab bar is fixed/sticky — only the content area scrolls
- Page title updates to reflect active category: "Settings — Workflow", "Settings — Appearance", etc.
- Remembers last visited tab — opens to whichever category the user was last viewing
- Subtle fade/slide animation when switching between tabs
- Content area has a max-width constraint (e.g., 600-800px) and centers on wide screens
- Sub-sections within categories with header labels and spacing (no divider lines)
- Changes apply immediately — no save button
- Brief highlight/flash on the changed setting row as visual confirmation
- Reset to defaults button at the bottom of each category — resets immediately with undo snackbar (no confirmation dialog)
- Agent handles categorization of remaining existing settings (theme → Appearance, density → Appearance, review day → Workflow)
- No search — 4 categories with ~15 settings is navigable via tabs
- About tab includes: app version, build number, changelog link, open-source licenses, support/feedback link
- Toggle to enable/disable sync
- When enabling: brief explanation of what sync does → then directory picker
- Immediate first sync after directory selection
- Allow toggle off during active sync → show "Finishing sync…" with spinner, user can navigate away freely
- Reassurance message when disabling: "Your data is safe locally. Sync can be re-enabled anytime."
- Sync status display when enabled: directory path (abbreviated with ~), last synced time, file/item count
- "Sync now" manual trigger button — shows snackbar notification for progress/completion
- Brief recent sync history: last 3–5 events with time, outcome, and item count
- Sync errors: badge on Sync tab label + inline error message with suggested fix inside the tab
- All defaults under Workflow tab, organized in sub-sections: "Task Defaults", "Habits", "Focus Mode"
- Each sub-section has a brief one-liner description
- Default energy level: dropdown/segmented picker with a "None" option
- Default time estimate: slider with snap presets (15–120 min), "None" option, tooltip shows value on drag only
- Habit grace days: segmented control showing "0", "1", "2"
- Focus mode default duration: slider with snap presets (15min–2hr), tooltip on drag only
- Energy-aware filtering: toggle with explanatory subtitle
- Card-style rows for each setting with subtle background and padding
- Spacious feel — generous padding between settings
- Toggle controls on the right side of the row — row itself is not tappable
- Scrollable content area within each tab

### Agent's Discretion
- Exact max-width value for settings content area
- Sync directory change flow (Change button vs disable/re-enable)
- Exact animation duration/easing for tab transitions
- Specific card styling (shadow depth, border radius, background color)
- Typography sizing for labels, subtitles, section headers
- Categorization of any remaining settings not explicitly discussed

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| SET-01 | Settings page uses a categorized sidebar layout (Appearance, Workflow, Sync, About) with content area per category | TabBar+TabBarView with DefaultTabController; 4 tab content widgets; last-visited tab stored via SettingsKeys |
| SET-02 | User can enable/disable file sync and select the sync directory from within the Settings UI | file_picker package for getDirectoryPath(); SyncDirectory.resetCache() + setForTesting(); SyncLifecycle.initialize()/dispose() for enable/disable flow |
| SET-03 | User can configure default energy level and default time estimate for new tasks | New SettingsKeys (defaultEnergyLevel, defaultTimeEstimate); SegmentedButton for energy, Slider for time; consumers read during task creation |
| SET-04 | User can configure habit grace days (0, 1, or 2 missed days before streak resets) | New SettingsKey (defaultHabitGraceDays); SegmentedButton<int> for 0/1/2; consumed by HabitCreationDialog as initial value |
| SET-05 | User can configure focus mode defaults (default duration, energy-aware filtering toggle) | New SettingsKeys (defaultFocusDuration, focusEnergyAwareFiltering); Slider for duration, Switch for toggle; consumed by FocusWizard |
| SET-06 | All existing settings (theme, density, review day) are organized into appropriate categories in the new layout | Theme + density → Appearance tab; review day + reminder offset → Workflow tab; existing providers unchanged |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| flutter (TabBar/TabBarView) | SDK | Tab-based navigation within settings | Built-in Flutter Material — DefaultTabController handles coordination |
| file_picker | ^9.0.0 | Directory selection for sync folder | De facto standard for file/directory picking on Flutter desktop; pure Dart on desktop since v4.0 |
| package_info_plus | ^8.0.0 | App version, build number for About tab | Cross-platform package info; maintained by flutter_community |
| SettingsDao (existing) | — | KV store for all settings | Already in codebase, proven pattern, drift-backed |
| SettingsRepository (existing) | — | Typed accessors over SettingsDao | Already in codebase, provides stream watchers |
| Riverpod providers (existing) | ^3.2.1 | State management for settings | Consistent with all other features |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| flutter_animate | ^4.5.2 | Setting change highlight/flash animation | Already in project deps; use for row flash on value change |
| SettingsKeys (existing) | — | String constants for KV keys | Extend with ~8-12 new keys for v1.2 defaults |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| file_picker | dart:io Directory picker | No native dialog — would need to build a custom picker UI |
| DefaultTabController | Manual TabController | More control but unnecessary complexity for 4 static tabs |
| package_info_plus | Hardcoded version string | Would need manual updates — package reads pubspec automatically |

**Installation:**
```bash
flutter pub add file_picker package_info_plus
```

## Architecture Patterns

### Recommended Project Structure
```
lib/features/settings/
├── data/
│   └── settings_repository.dart     # EXTEND — add typed accessors for new keys
├── domain/
│   └── settings_model.dart          # EXTEND — add new SettingsKeys constants
└── presentation/
    ├── pages/
    │   └── settings_page.dart       # REPLACE — new tabbed layout
    ├── providers/
    │   └── settings_providers.dart   # EXTEND — add providers for new keys
    └── widgets/
        ├── workflow_tab.dart         # NEW — Workflow category content
        ├── appearance_tab.dart       # NEW — Appearance category content
        ├── sync_tab.dart             # NEW — Sync category content
        ├── about_tab.dart            # NEW — About category content
        ├── settings_card.dart        # NEW — Reusable card-style setting row
        └── settings_slider.dart      # NEW — Reusable slider with snap presets
```

### Pattern 1: Extend SettingsKeys + Repository + Providers
**What:** Add new keys to `SettingsKeys`, typed getters/setters to `SettingsRepository`, and stream/mutation providers to `settings_providers.dart`. This is the exact same pattern used for the 9 existing keys.
**When to use:** Every new setting.
**Example:**
```dart
// 1. SettingsKeys (domain/settings_model.dart)
abstract final class SettingsKeys {
  // ... existing keys ...
  
  // ── v1.2 Feature Defaults ───────────────────────────
  static const String defaultEnergyLevel = 'default_energy_level';
  static const String defaultTimeEstimate = 'default_time_estimate';
  static const String defaultHabitGraceDays = 'default_habit_grace_days';
  static const String defaultFocusDuration = 'default_focus_duration';
  static const String focusEnergyAwareFiltering = 'focus_energy_aware_filtering';
  
  // ── Sync ────────────────────────────────────────────
  static const String syncEnabled = 'sync_enabled';
  static const String syncDirectoryPath = 'sync_directory_path';
  
  // ── UI State ────────────────────────────────────────
  static const String lastSettingsTab = 'last_settings_tab';
}

// 2. SettingsRepository (data/settings_repository.dart)
// Add typed accessor for each new key:
Stream<String?> watchDefaultEnergyLevel() {
  return _dao.watchValue(SettingsKeys.defaultEnergyLevel);
}

Future<void> setDefaultEnergyLevel(String? level) {
  return _dao.setValue(
    SettingsKeys.defaultEnergyLevel,
    level ?? '',
  );
}

// 3. Provider (presentation/providers/settings_providers.dart)
@riverpod
Stream<String?> defaultEnergyLevel(Ref ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchDefaultEnergyLevel();
}
```

### Pattern 2: Tab Layout with DefaultTabController
**What:** Use `DefaultTabController` + `TabBar` + `TabBarView` for the four settings categories. Store last-visited tab index in SettingsKeys. The tab bar sits in the AppBar bottom area; the TabBarView forms the scrollable content.
**When to use:** Settings page root widget.
**Example:**
```dart
class SettingsPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Restore last tab
    _loadLastTab();
    // Save tab changes
    _tabController.addListener(_saveTab);
  }

  Future<void> _loadLastTab() async {
    final repo = ref.read(settingsRepositoryProvider);
    final lastTab = await repo.getLastSettingsTab();
    if (lastTab != null && lastTab < 4) {
      _tabController.index = lastTab;
    }
  }

  void _saveTab() {
    if (!_tabController.indexIsChanging) {
      ref.read(settingsRepositoryProvider)
        .setLastSettingsTab(_tabController.index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.pop()),
        title: AnimatedBuilder(
          animation: _tabController,
          builder: (_, __) => Text(
            'Settings — ${_tabLabels[_tabController.index]}',
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Workflow'),
            Tab(text: 'Appearance'),
            Tab(text: 'Sync'),
            Tab(text: 'About'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: TabBarView(
            controller: _tabController,
            children: const [
              WorkflowTab(),
              AppearanceTab(),
              SyncTab(),
              AboutTab(),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Pattern 3: Reusable Setting Card Row
**What:** A consistent card-style row widget for each individual setting, with label, optional subtitle, and control widget (toggle, dropdown, segmented button, slider) on the right.
**When to use:** Every setting within each tab.
**Example:**
```dart
class SettingCard extends StatelessWidget {
  const SettingCard({
    required this.label,
    required this.control,
    this.subtitle,
    super.key,
  });

  final String label;
  final String? subtitle;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = AppColors.isDark(context);
    return Container(
      margin: const EdgeInsets.only(bottom: Spacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.md,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                )),
                if (subtitle != null) ...[
                  const SizedBox(height: Spacing.xs),
                  Text(subtitle!, style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  )),
                ],
              ],
            ),
          ),
          control,
        ],
      ),
    );
  }
}
```

### Pattern 4: Sync Enable/Disable with SyncDirectory Integration
**What:** The sync toggle interacts with the existing sync infrastructure. Enabling sync opens a directory picker via `file_picker`, stores the path, resets `SyncDirectory` cache, and triggers initial sync. Disabling stores the flag, shows "Finishing sync…" if mid-operation, then cleans up.
**When to use:** Sync tab toggle.
**Key insight:** Current `SyncDirectory` auto-detects platform paths and has no user-configurable directory. Phase 14 must add `syncDirectoryPath` and `syncEnabled` settings keys so the user controls where sync happens. The `SyncDirectory` class already has `resetCache()` and `setForTesting()` methods that can be adapted for dynamic path changes.

### Anti-Patterns to Avoid
- **Bypassing SettingsDao:** ALL settings must go through `SettingsKeys` → `SettingsDao` → `SettingsRepository` → Riverpod provider. Never use SharedPreferences, env vars, or in-memory state for settings.
- **Building custom tab navigation:** Don't implement custom tab switching with IndexedStack/AnimatedSwitcher — use Flutter's built-in `TabBar`/`TabBarView` which handles animation, keyboard nav, and accessibility for free.
- **Synchronous directory operations:** File picker and sync directory checks must be async. Never block the UI thread with `Directory.existsSync()` in build methods.
- **Two sources of truth for sync state:** The `syncEnabled` boolean in SettingsKeys must be the single gate. Don't check directory existence independently — check the setting first, then verify directory if enabled.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Directory picker dialog | Custom file browser widget | `file_picker` package `getDirectoryPath()` | Native OS dialog, handles permissions, cross-platform |
| App version/build info | Hardcoded strings or `dart:io` process calls | `package_info_plus` `PackageInfo.fromPlatform()` | Reads pubspec.yaml metadata at runtime, maintained |
| Tab layout coordination | Manual AnimatedSwitcher + state tracking | `TabController` + `TabBar` + `TabBarView` | Built-in animation, accessibility, keyboard nav |
| Setting value change flash | Manual AnimationController per row | `flutter_animate` `.flash()` or `.shimmer()` | Already in dependencies, declarative, one-liner |
| Open-source licenses page | Manual text rendering | `showLicensePage()` from Flutter SDK | Built-in, collects all package licenses automatically |

**Key insight:** This phase is primarily a UI consolidation — the data layer (SettingsDao/Repository) is mature and only needs extension, not rearchitecture.

## Common Pitfalls

### Pitfall 1: Sync Toggle Race Condition
**What goes wrong:** User toggles sync off while import loop is mid-operation. Without guarding, data can be half-imported.
**Why it happens:** `SyncOrchestrator.importChanges()` iterates remote nodes. Toggling off doesn't interrupt the loop.
**How to avoid:** Check `syncEnabled` flag between files during import loop (per phase notes). Show "Finishing sync…" spinner while the current operation completes. Don't kill the import mid-file — let it finish the current changeset, then stop.
**Warning signs:** Partial data after disabling sync, missing changesets.

### Pitfall 2: Forgetting to Update Consumers of New Settings
**What goes wrong:** Adding `defaultEnergyLevel` to SettingsKeys but not wiring it into the task creation flow. Setting exists but does nothing.
**Why it happens:** The setting is displayed in Settings page but consumers (quick capture, clarify, task creation form) don't read it.
**How to avoid:** For every new default setting, identify ALL consumers: task creation providers, habit creation dialog, focus wizard. Wire each consumer to read the default from the settings provider.
**Warning signs:** Settings change in UI but behavior doesn't change.

### Pitfall 3: Tab State Lost on Navigation
**What goes wrong:** User switches to Sync tab, navigates away, returns — lands on Workflow tab (default).
**Why it happens:** `TabController.index` defaults to 0 on widget rebuild if not persisted.
**How to avoid:** Store `lastSettingsTab` in SettingsKeys. Load on `initState`, save on tab change via listener.
**Warning signs:** Always landing on first tab when returning to settings.

### Pitfall 4: SyncDirectory Cache Staleness
**What goes wrong:** User changes sync directory in settings, but `SyncDirectory._cachedSyncDir` still points to old path.
**Why it happens:** `SyncDirectory` caches the first resolved path. `resetCache()` exists but isn't called.
**How to avoid:** After storing new sync path, call `syncDirectory.resetCache()` so next access resolves the new path. Also invalidate `syncEnabledProvider` so listeners re-evaluate.
**Warning signs:** Sync still writes to old directory after user changes path.

### Pitfall 5: Reset-to-Defaults Not Covering All Keys
**What goes wrong:** "Reset to defaults" button on a tab only resets some keys, leaving others with stale values.
**Why it happens:** New settings added to a tab but not added to the reset handler.
**How to avoid:** Each tab's reset handler should have an explicit list of its keys. Use a constant list per tab so additions are obvious. After reset, show undo snackbar using existing `showUndoSnackBar()` pattern.
**Warning signs:** Some settings don't reset; undo doesn't restore all values.

### Pitfall 6: Slider "None" Option
**What goes wrong:** Slider for time estimate/focus duration doesn't have a clean way to represent "None" (no default).
**Why it happens:** Flutter `Slider` requires min/max numeric range — there's no built-in null/none state.
**How to avoid:** Use a companion toggle or "None" chip that, when selected, disables the slider and stores empty string. When "None" is off, slider activates. This is the pattern CONTEXT.md describes ("None option available").
**Warning signs:** User can't clear a default once set; slider stuck at minimum instead of "no default."

## Code Examples

### New SettingsKeys Constants
```dart
// Source: Extending existing lib/features/settings/domain/settings_model.dart
abstract final class SettingsKeys {
  // ... existing 9 keys unchanged ...

  // ── v1.2 Feature Defaults (Phase 14) ────────────────
  /// Default energy level for new tasks: 'high', 'medium', 'low', or '' (none).
  static const String defaultEnergyLevel = 'default_energy_level';
  
  /// Default time estimate for new tasks in minutes, or '' (none).
  static const String defaultTimeEstimate = 'default_time_estimate';
  
  /// Default habit grace days: '0', '1', or '2'. Default '1'.
  static const String defaultHabitGraceDays = 'default_habit_grace_days';
  
  /// Default focus mode duration in minutes: '15'–'120'. Default '25'.
  static const String defaultFocusDuration = 'default_focus_duration';
  
  /// Whether focus mode uses energy-aware task filtering: 'true'/'false'.
  static const String focusEnergyAwareFiltering = 'focus_energy_aware_filtering';
  
  // ── Sync Control (Phase 14) ─────────────────────────
  /// Whether sync is explicitly enabled by user: 'true'/'false'.
  static const String syncEnabled = 'sync_enabled';
  
  /// User-selected sync directory path, or '' (auto-detect).
  static const String syncDirectoryPath = 'sync_directory_path';
  
  // ── UI State (Phase 14) ─────────────────────────────
  /// Last viewed settings tab index: '0'–'3'.
  static const String lastSettingsTab = 'last_settings_tab';
}
```

### file_picker Directory Selection
```dart
// Source: https://github.com/miguelpruivo/flutter_file_picker (Context7 verified)
import 'package:file_picker/file_picker.dart';

Future<String?> pickSyncDirectory() async {
  final result = await FilePicker.platform.getDirectoryPath(
    dialogTitle: 'Select Sync Directory',
    // initialDirectory works on Linux and macOS (not Windows)
    initialDirectory: Platform.environment['HOME'],
  );
  return result; // null if user cancelled
}
```

### package_info_plus for About Tab
```dart
// Source: package_info_plus official usage
import 'package:package_info_plus/package_info_plus.dart';

// In About tab:
final packageInfo = await PackageInfo.fromPlatform();
// packageInfo.appName → 'TaskGTD'
// packageInfo.version → '0.1.0'
// packageInfo.buildNumber → '1'
```

### Sync Enable Flow
```dart
// Pseudo-code for sync enable toggle handler
Future<void> enableSync() async {
  // 1. Show explanation dialog
  // 2. Pick directory
  final dir = await pickSyncDirectory();
  if (dir == null) return; // User cancelled
  
  // 3. Store settings
  await repo.setSyncEnabled(true);
  await repo.setSyncDirectoryPath(dir);
  
  // 4. Reset SyncDirectory cache to pick up new path
  final syncDir = ref.read(syncDirectoryProvider);
  syncDir.resetCache();
  
  // 5. Invalidate sync-related providers
  ref.invalidate(syncEnabledProvider);
  
  // 6. Initialize sync lifecycle (triggers first sync)
  final lifecycle = ref.read(syncLifecycleProvider);
  await lifecycle.initialize();
}
```

### Sync Disable Flow
```dart
Future<void> disableSync() async {
  final orchestrator = ref.read(syncOrchestratorProvider);
  
  // Check if sync is currently in progress
  if (orchestrator.status.value == SyncStatus.syncing) {
    // Show "Finishing sync…" — let current operation complete
    // The orchestrator's current import/export will finish naturally
    // Just prevent new sync cycles from starting
  }
  
  // Stop periodic sync and file watcher
  orchestrator.stopPeriodicSync();
  
  // Store disabled state
  await repo.setSyncEnabled(false);
  
  // Show reassurance message
  // "Your data is safe locally. Sync can be re-enabled anytime."
}
```

### Setting Change Flash Animation
```dart
// Using flutter_animate for brief highlight on value change
import 'package:flutter_animate/flutter_animate.dart';

// Wrap setting card in:
settingCard
  .animate(key: ValueKey(currentValue)) // Re-triggers on value change
  .shimmer(duration: 400.ms, color: AppColors.warmAmberLight.withValues(alpha: 0.3))
```

### Tab Category Organization
```
Workflow tab:
  ├── Weekly Review
  │   └── Review day (dropdown — existing)
  ├── Notifications  
  │   └── Reminder offset (dropdown — existing)
  ├── Task Defaults (NEW sub-section)
  │   ├── Default energy level (segmented: None / High / Med / Low)
  │   └── Default time estimate (slider: None / 15–120 min)
  ├── Habits (NEW sub-section)
  │   └── Default grace days (segmented: 0 / 1 / 2)
  └── Focus Mode (NEW sub-section)
      ├── Default duration (slider: 15–120 min)
      └── Energy-aware filtering (toggle)

Appearance tab:
  ├── Theme (segmented: Light / Dark / System — existing)
  └── List Density (segmented: Comfortable / Compact — existing)

Sync tab:
  ├── Enable/Disable toggle
  ├── Sync explanation (when enabling)
  ├── Directory display + picker
  ├── Sync status (path, last synced, file count)
  ├── "Sync now" button
  ├── Recent sync history (3–5 events)
  └── Error display (when applicable)

About tab:
  ├── App version + build number
  ├── Changelog link
  ├── Open-source licenses (showLicensePage)
  └── Support/feedback link
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Flat ListView settings page | Tabbed/categorized settings (standard in desktop apps) | Current best practice | Better discoverability as settings grow |
| Platform auto-detect sync dir only | User-selectable sync directory | Phase 14 requirement | Users on non-standard setups can pick custom dirs |
| Hardcoded defaults in feature code | Configurable defaults via settings | Phase 14 requirement | Users can personalize task creation, habits, focus |

**Deprecated/outdated:**
- `withOpacity()` — Use `withValues(alpha:)` instead (codebase already migrated in 10-03)
- `activeColor` on Switch — Use `activeThumbColor` (codebase uses this since 11-02)

## Open Questions

1. **SyncDirectory customization depth**
   - What we know: `SyncDirectory` currently auto-detects (iCloud on macOS, XDG on Linux). Has `resetCache()` and `setForTesting()`.
   - What's unclear: Should `SyncDirectory.getSyncDir()` check `syncDirectoryPath` from SettingsDao, or should we create a wrapper that reads the setting and overrides?
   - Recommendation: Modify `SyncDirectory` to accept an optional override path. When `syncDirectoryPath` is set in SettingsKeys, use it instead of platform detection. This keeps the existing auto-detect as fallback for users who never configure sync through settings.

2. **Sync history storage**
   - What we know: CONTEXT.md asks for "last 3–5 events with time, outcome, and item count."
   - What's unclear: Where to store sync history — it's not in SettingsDao (that's KV, not lists). Not in CRDT tables (device-local).
   - Recommendation: Store as a JSON string in a single SettingsKey (e.g., `sync_history`). Parse/update on each sync event. Cap at 5 entries. Simple, device-local, no schema change.

3. **"Change directory" flow**
   - What we know: CONTEXT.md marks this as Agent's Discretion.
   - What's unclear: Should users need to disable sync to change directory, or should there be a "Change" button?
   - Recommendation: "Change" button next to the displayed path. Picks new directory, finishes current sync, resets cache, stores new path. Simpler UX than disable/re-enable. Show confirmation: "Change sync directory? Current sync will finish first."

## Sources

### Primary (HIGH confidence)
- Codebase analysis: `lib/features/settings/` (all files), `lib/core/sync/` (all files), `lib/core/routing/app_router.dart`, `lib/features/shell/`
- Context7 `/miguelpruivo/flutter_file_picker` — `getDirectoryPath()` API, desktop support, `initialDirectory` parameter
- Context7 `/websites/flutter_dev` — `DefaultTabController`, `TabBar`, `TabBarView` patterns

### Secondary (MEDIUM confidence)
- `package_info_plus` — standard Flutter community package for app version info (well-established, not verified via Context7)
- `showLicensePage()` — built-in Flutter SDK function for open-source license display

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all core patterns exist in codebase; file_picker is well-established
- Architecture: HIGH — extending existing SettingsDao/Repository/Provider pattern, verified TabBar patterns
- Pitfalls: HIGH — identified from direct codebase analysis of sync lifecycle, SyncDirectory cache behavior, and provider patterns
- Sync integration: MEDIUM — custom directory override requires modifying SyncDirectory; need to verify file_picker works smoothly on both Linux and macOS desktop

**Research date:** 2026-03-08
**Valid until:** 2026-04-08 (stable domain — Flutter desktop + file_picker + settings patterns are mature)
