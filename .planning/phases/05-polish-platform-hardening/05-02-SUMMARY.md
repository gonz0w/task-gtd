---
phase: 05-polish-platform-hardening
plan: 02
subsystem: ui
tags: [flex_color_scheme, theming, dark-mode, settings, drift, riverpod]

# Dependency graph
requires:
  - phase: 01-foundation-data-model
    provides: "Drift database, AppTheme, AppColors, sidebar, routing"
provides:
  - "FlexColorScheme-based light and dark themes"
  - "Settings page with theme toggle (Light/Dark/System)"
  - "Persisted theme preference via settings table"
  - "Settings infrastructure (table, DAO, repository, providers)"
affects: [05-polish-platform-hardening]

# Tech tracking
tech-stack:
  added: [flex_color_scheme ^8.2.0, flex_seed_scheme ^4.0.1]
  patterns: [settings-key-value-store, theme-mode-provider-pattern]

key-files:
  created:
    - lib/core/database/tables/settings_table.dart
    - lib/core/database/daos/settings_dao.dart
    - lib/features/settings/domain/settings_model.dart
    - lib/features/settings/data/settings_repository.dart
    - lib/features/settings/presentation/providers/settings_providers.dart
    - lib/features/settings/presentation/pages/settings_page.dart
  modified:
    - pubspec.yaml
    - lib/core/theme/app_theme.dart
    - lib/core/theme/colors.dart
    - lib/core/database/database.dart
    - lib/core/routing/app_router.dart
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/app.dart

key-decisions:
  - "Used main tasks.db for settings table instead of separate settings.db — avoids multi-DB complexity for simple key-value store"
  - "SegmentedButton for theme toggle (Light/Dark/System) — clean Material 3 pattern"
  - "Settings at sidebar branch index 12 below Areas with divider separator — always visible at bottom"
  - "Used asData?.value for Riverpod 3.x AsyncValue compatibility (not valueOrNull)"

patterns-established:
  - "Settings key-value pattern: settings table + SettingsDao + SettingsRepository + typed providers"
  - "Theme mode provider: Stream-based reactive theme switching via Riverpod"

requirements-completed: [DES-01, DES-02, DES-04]

# Metrics
duration: 10min
completed: 2026-03-07
---

# Phase 5 Plan 02: Theming & Settings Summary

**FlexColorScheme-based warm light and dark themes with Settings page for theme switching, persisted to SQLite**

## Performance

- **Duration:** 10 min
- **Started:** 2026-03-07T17:28:57Z
- **Completed:** 2026-03-07T17:39:48Z
- **Tasks:** 2
- **Files modified:** 13

## Accomplishments
- Integrated flex_color_scheme for robust theming with custom warm FlexSchemeColor (blue primary + coral secondary)
- Light theme preserves existing warm Wunderlist aesthetic (visually identical refactor to flex_color_scheme infrastructure)
- Dark theme uses warm dark grays/browns (0xFF1A1816 scaffold, 0xFF252220 surface) with warm off-white text (0xFFF0EBE5)
- Settings page with SegmentedButton theme toggle (Light / Dark / System) — immediate and persisted
- Settings infrastructure: settings table in tasks.db, SettingsDao, SettingsRepository, Riverpod providers
- App.dart wired to reactive themeModeProvider for live theme switching

## Task Commits

Each task was committed atomically:

1. **Task 1: flex_color_scheme integration with custom warm light and dark themes** - `66eeb3d` (feat)
2. **Task 2: Settings page with theme toggle and persisted preference** - `9a2c5c9` (feat)

## Files Created/Modified
- `pubspec.yaml` - Added flex_color_scheme ^8.2.0 dependency
- `lib/core/theme/app_theme.dart` - Rewritten with FlexThemeData.light/dark, custom FlexSchemeColor, all component overrides preserved
- `lib/core/theme/colors.dart` - Added dark mode color variants (darkBackground, darkSurface, darkText*), isDark() helper
- `lib/core/database/tables/settings_table.dart` - Simple key-value table (key TEXT PK, value TEXT)
- `lib/core/database/daos/settings_dao.dart` - Get/set/watch with upsert on conflict
- `lib/core/database/database.dart` - Registered Settings table + SettingsDao, schema v4→v5 migration
- `lib/features/settings/domain/settings_model.dart` - SettingsKeys constants
- `lib/features/settings/data/settings_repository.dart` - Typed ThemeMode accessors wrapping SettingsDao
- `lib/features/settings/presentation/providers/settings_providers.dart` - themeModeProvider + ThemeModeMutations
- `lib/features/settings/presentation/pages/settings_page.dart` - SegmentedButton theme toggle with Appearance section
- `lib/core/routing/app_router.dart` - Added /settings route at branch index 12
- `lib/features/shell/presentation/widgets/sidebar.dart` - Added Settings gear icon at bottom with divider
- `lib/app.dart` - Wired theme/darkTheme/themeMode to reactive provider

## Decisions Made
- Used main tasks.db for settings table instead of separate settings.db — avoids multi-DB complexity for a simple key-value store
- SegmentedButton for theme toggle (Light/Dark/System) — clean Material 3 pattern, matches modern Flutter conventions
- Settings at sidebar branch index 12 below Areas with divider separator — always visible at bottom of sidebar
- Used asData?.value for Riverpod 3.x AsyncValue compatibility (not deprecated valueOrNull)
- Replaced deprecated useTextTheme with default (no longer has function in flex_color_scheme v8)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed Riverpod 3.x AsyncValue API**
- **Found during:** Task 2 (Settings page + App.dart wiring)
- **Issue:** Plan used `.valueOrNull` which doesn't exist in Riverpod 3.x
- **Fix:** Changed to `.asData?.value` per project convention (02-04 decision)
- **Files modified:** lib/app.dart, lib/features/settings/presentation/pages/settings_page.dart
- **Verification:** dart analyze passes with no errors
- **Committed in:** 9a2c5c9 (Task 2 commit)

**2. [Rule 1 - Bug] Fixed deprecated useTextTheme in FlexSubThemesData**
- **Found during:** Task 1 (FlexColorScheme integration)
- **Issue:** `useTextTheme` is deprecated in flex_color_scheme v8, replaced by useMaterial3Typography
- **Fix:** Removed deprecated parameter (default behavior is correct)
- **Files modified:** lib/core/theme/app_theme.dart
- **Verification:** dart analyze shows no warnings on theme files
- **Committed in:** 66eeb3d (Task 1 commit)

---

**Total deviations:** 2 auto-fixed (2 bugs)
**Impact on plan:** Both fixes necessary for API compatibility. No scope creep.

## Issues Encountered
- Parallel execution with 05-01 (search data layer) caused build_runner to pick up settings table/DAO files for the 05-01 commit's database.g.dart regeneration. No conflict — both plans' changes coexist correctly in database.dart.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Settings infrastructure ready for notification configuration (Plan 05-04)
- Theme system ready for any future theme additions or customization options
- Dark mode available for user preference

---
*Phase: 05-polish-platform-hardening*
*Completed: 2026-03-07*
