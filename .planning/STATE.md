# Project State

## Project Reference

See: .planning/PROJECT.md (updated 2026-03-07)

**Core value:** Every task flows through a real GTD pipeline — Capture, Clarify, Organize, Engage — so nothing falls through the cracks and you always know what to do next in your current context.
**Current focus:** Milestone v1.1 — Weekly Review + Visual Polish

## Current Position

Phase: 9 of 9 (Review Dashboard + Enhancements) — COMPLETE ✅
Plan: 2 of 2 complete
Status: 09-02 complete — dashboard page, routing, sidebar, completion view
Last activity: 2026-03-08 — Completed quick task 4: Fix scheduled tasks view showing empty list

Progress: [████████████████████████████████████████████████████████████████████████████████████████████████████] 100%

## Performance Metrics

**Velocity:**
- Total plans completed: 35
- Average duration: 9 min
- Total execution time: 5.1 hours

**By Phase:**

| Phase | Plans | Total | Avg/Plan |
|-------|-------|-------|----------|
| 01-foundation-data-model | 5/5 | 60 min | 12 min |
| 02-gtd-pipeline | 7/7 | 76 min | 11 min |
| 03-context-eisenhower-engage | 3/3 | 24 min | 8 min |
| 04-sync-infrastructure | 3/3 | 35 min | 12 min |
| 05-polish-platform-hardening | 3/4 | 28 min | 9 min |
| 06-visual-foundation-component-warmth | 5/5 | 31 min | 6 min |
| 07-transitions-motion | 4/4 | 26 min | 7 min |
| 08-weekly-review-core | 4/4 ✅ | 25 min | 6 min |
| 09-review-dashboard-enhancements | 2/2 ✅ | 8 min | 4 min |

**Recent Trend:**
- Last 5 plans: 09-02 (5 min), 09-01 (3 min), 08-04 (7 min), 08-03 (7 min), 08-02 (5 min)
- Trend: steady at ~5 min/plan

*Updated after each plan completion*

## Accumulated Context

### Decisions

Decisions are logged in PROJECT.md Key Decisions table.
Recent decisions affecting current work:

- [Roadmap]: CRDT metadata columns baked into schema from Phase 1 (no retrofit)
- [Roadmap]: Separate SQLite DB files from day one (tasks.db, settings.db)
- [Roadmap]: AI features (AI-01–AI-05, SEM-01–SEM-03, AGT-01–AGT-02) deferred to v2
- [Roadmap]: Graph DB skipped — SQLite recursive CTEs handle all relationships
- [01-01]: dependency_overrides for analyzer ^10.0.0 to resolve riverpod_generator/drift_dev conflict
- [01-01]: Upgraded freezed to ^3.2.5 for build compatibility with riverpod_generator 4.x
- [01-01]: Rounded checkboxes (borderRadius 10) for Wunderlist-style circular appearance
- [01-02]: Custom sidebar widget over NavigationRail — NavigationRail doesn't support grouped headers
- [01-02]: Riverpod @riverpod function provider for GoRouter (Ref, not legacy AppRouterRef)
- [01-03]: Renamed TaskListNotifier to TaskMutations to avoid Riverpod codegen name collision
- [01-03]: Freezed 3.x requires abstract class keyword for mixin-based codegen
- [01-03]: CRDT HLC metadata filled with ISO8601 + 'local' nodeId until Phase 4 sync
- [01-03]: Subtask counts computed via left-join in DAO, not denormalized columns
- [01-04]: Renamed TaskDetailNotifier to TaskDetailMutations to avoid Riverpod codegen name collision
- [01-04]: Renamed SubtaskNotifier to SubtaskMutations for consistent naming pattern
- [01-04]: Used @riverpod SelectedTaskId notifier instead of StateProvider (removed in Riverpod 3.x)
- [01-04]: AnimatedSize for panel slide-in rather than SlideTransition
- [01-04]: Clipboard toolbar buttons omitted to avoid experimental API warnings
- [01-05]: AnimatedBuilder + AnimationController for multi-stage completion animation (scale, flash, slide)
- [01-05]: TaskCreationForm as dialog rather than bottom sheet for desktop
- [01-05]: Hide Drift isNull/isNotNull in tests to resolve matcher conflict
- [01-05]: Removed GROUP BY from watchAllTasks — was incorrectly collapsing subtask join rows
- [02-01]: Stub DAOs needed in Task 1 for codegen — database.dart references all DAOs
- [02-01]: ProjectDao uses caseMatch+sum for completed count aggregation
- [02-01]: AreaDao uses asyncExpand for nested stream composition
- [02-01]: TagDao takes explicit CRDT fields in addTagToTask — caller controls HLC
- [02-01]: Fixed intl ^0.19.0 → ^0.20.2 for flutter_localizations compatibility
- [02-03]: chrono_dart ParsedResult.index returns num — cast to int for type safety
- [02-03]: Floating capture v1 uses window_manager bring-to-front (true floating window deferred to v2)
- [02-03]: Graceful hotkey fallback — system hotkey fails silently, in-app shortcuts remain functional
- [02-06]: Waiting For at sidebar index 5 between Someday (4) and Logbook (6)
- [02-06]: Custom Row-based sortable table for Waiting For over DataTable widget
- [02-06]: Follow Up action creates inbox task for re-processing through clarify
- [02-06]: Column layout with dividers for Logbook date grouping over SliverStickyHeader
- [02-02]: Sidebar changed from StatelessWidget to ConsumerWidget for dynamic project/area data
- [02-02]: Branch index mapping: 0-8 static items (Inbox through Tags), 9+ dynamic projects
- [02-02]: Tag color palette: 10 preset warm tones (no full color wheel)
- [02-02]: Collapsible area groups in sidebar with expand/collapse toggle
- [02-05]: rrule package Frequency is a class, not enum — if/else instead of switch expressions
- [02-05]: NL parser is regex-based for common patterns, not full NLP
- [02-05]: After-completion mode uses interval addition from now(), not RRULE instance generation
- [02-05]: RecurrencePicker uses AnimatedSize expand/collapse in detail panel
- [02-07]: ReorderableListView with explicit drag handle (buildDefaultDragHandles:false) + LongPressDraggable for cross-list DnD
- [02-07]: pinnedNextActionId column on Projects for Next Action pin override (schema v2→v3)
- [02-07]: ProjectDao.watchNextAction uses asyncExpand for pin resolution with auto-detect fallback
- [02-07]: DragTarget on Someday/Waiting For sidebar items for quick status routing via drop
- [02-04]: All power user bypass methods (right-click, keyboard 'm', drag) route through shared ClarifyMutations
- [02-04]: Clarify sidebar item at branch index 9, updated topGroupCount to 10
- [02-04]: ProjectDropTarget as ConsumerStatefulWidget with context picker dialog on drop
- [02-04]: AsyncValue.asData?.value for Riverpod 3.x (not .valueOrNull)
- [03-01]: Eisenhower icon colors: coral (q1), blue (q2), amber/gold (q3), muted gray (q4) — warm Wunderlist aesthetic
- [03-01]: watchTasksByContext sorts by eisenhowerQuadrant ASC then sortOrder ASC (progressive disclosure via sort order)
- [03-01]: watchNextActionTasks sorts by eisenhowerQuadrant ASC then dueDate ASC (nulls last)
- [03-01]: Inline Eisenhower icon placed before recurrence indicator in task row trailing section
- [03-02]: Project badge as "in ProjectName" text (subtle, muted) rather than chip/tag — clean Wunderlist aesthetic
- [03-02]: Context sub-items use SidebarItem widget for visual consistency with count badges
- [03-02]: Collapsible "CONTEXTS" header in sidebar (10px, hidden in collapsed mode)
- [03-02]: Route detection for context selected state uses exact path matching
- [03-03]: Sidebar icon for Next Actions: playlist_play_rounded (conveys action list intent)
- [03-03]: "NEW" badge uses warm coral (0xFFD4816B) at 9px font, 15% opacity background
- [03-03]: Context filter dialog uses AlertDialog with CheckboxListTile (consistent with codebase patterns)
- [03-03]: Project metadata as muted pill badge; context as "@name" text at 10px below task row
- [03-03]: Re-added engage providers after 03-02 parallel overwrite — both plan's providers coexist
- [04-01]: NodeIdentity resolved at bootstrap for synchronous HlcService provider — avoids async cascade
- [04-01]: HLC hand-rolled (~120 lines) instead of pub package for critical-path simplicity
- [04-01]: ChangesetEngine uses raw SQL for table-agnostic export/merge
- [04-01]: Merge processes tables in FK dependency order (areas→tasks→task_tags)
- [04-02]: Atomic file writes (temp+rename) prevent partial reads by remote devices
- [04-02]: 6-digit zero-padded sequence numbers for changeset file naming
- [04-02]: SyncState stored in app support dir (not sync dir) — device-specific progress
- [04-02]: 30s periodic polling as fallback where file watching is unreliable (iCloud Drive)
- [04-02]: Completer-based concurrency lock serializes sync cycles
- [04-03]: Sync providers need keepAlive: true — auto-dispose kills Ref during async init
- [04-03]: SyncDirectory.getSyncDir() detects-only, never auto-creates sync folder
- [04-03]: ref.mounted guards after async gaps prevent use-after-dispose in lifecycle
- [04-03]: Settings/sync-enable UI deferred to Phase 5 — Phase 4 is infrastructure only
- [05-02]: Settings stored in main tasks.db (not separate settings.db) — key-value table avoids multi-DB complexity
- [05-02]: SegmentedButton for theme toggle (Light/Dark/System) — clean Material 3 pattern
- [05-02]: Settings at sidebar branch index 12 below Areas with divider separator
- [05-01]: SearchFocusTrigger counter-increment provider for cross-widget Ctrl+K focus coordination
- [05-01]: CompositedTransformFollower + OverlayEntry for popover positioning anchored to search bar
- [05-01]: UNION ALL single SQL query for all 5 entity types — single DB round-trip
- [05-02]: flex_color_scheme v8 — deprecated useTextTheme removed, useMaterial3 is default
- [05-03]: rootScaffoldMessengerKey on MaterialApp for global snackbar access from Riverpod providers
- [05-03]: Shared undo stack between snackbar Undo button and Ctrl+Z keyboard shortcut
- [05-03]: Queue-based undo stack (LIFO) with max depth of 30 actions
- [quick-01]: dropdownMenuTheme + popupMenuTheme in dark theme for global dark mode dropdown coverage
- [quick-01]: Removed KeyboardListener from InlineAddTask — onSubmitted handles Enter, wrapper caused key interception
- [quick-01]: _isEditingText() guard on destructive shortcuts (backspace/delete/m) checks EditableText ancestry
- [quick-01]: Separate watchInboxCount() DAO method with status='inbox' filter for accurate sidebar badge
- [quick-02]: FAB removed — keyboard shortcuts (Ctrl+N / Ctrl+Shift+N) are the only quick capture affordance
- [quick-02]: Snackbar: 3s duration, 64px bottom margin, left: 280px, rounded shape, SnackBarThemeData in both themes
- [quick-02]: Inline _DateSection with AnimatedSize expand/collapse replaces showDatePicker modal for due/defer dates
- [quick-02]: _InlineDatePicker: quick-pick chips (Today, Tomorrow, Next Week, In 3 days) + compact calendar grid
- [quick-03]: isDark ternary for all text/divider colors on Tags and Contexts pages
- [quick-03]: surfaceContainerLow rounded container for add inputs (matching InlineAddTask)
- [quick-03]: AnimatedContainer color palette with glow shadow for selected swatch
- [quick-03]: Material+InkWell tiles replacing ListTile for consistent warm aesthetic
- [06-01]: Warm amber (0xFFD4916B) as new primary accent; blue preserved as `primary` alias + `accentBlue` for 490+ references
- [06-01]: Checkbox fill changed from blue to warm amber for consistent warm identity
- [06-01]: Shadow tints use warm brown at ~3-5% opacity for natural light feel
- [06-01]: Typography titleMedium upgraded w500→w600 for consistent visual hierarchy
- [06-01]: Eisenhower quadrant colors with dark mode variants for proper contrast
- [06-02]: NoSplash.splashFactory globally disables all Material ripple — individual components define hover behavior
- [06-02]: ElevatedButton hover darkens/lightens instead of ripple — 150ms animation
- [06-02]: Inputs use sidebarBackground fill with no border unfocused, warm focus glow ring
- [06-02]: Card/dialog elevation 0 — warm shadows applied at view level via WarmthTheme.cardShadow
- [06-03]: String values ('comfortable'/'compact') for density — matches themeMode pattern and SettingsDao string storage
- [06-03]: Density toggle placed below theme mode in Appearance section — logical visual preference grouping
- [06-03]: Label "List Density" with help text — communicates density effect without jargon
- [06-04]: SidebarItem converted from StatelessWidget to StatefulWidget for MouseRegion hover state
- [06-04]: Hard divider between sidebar and content removed — background color creates visual zone per CONTEXT.md
- [06-04]: Sidebar item vertical padding Spacing.md (12px) for generous density per 10-12px guideline
- [06-04]: Detail panel uses tighter Spacing.sm/md gaps (8/12px) per CONTEXT.md detail density
- [06-04]: TaskCreationForm dialog radius 18px matching CONTEXT.md dialog specification
- [06-04]: Colors.white spinner replaced with AppColors.surface — no pure white per CONTEXT.md
- [06-05]: Tag color presets kept as Color(0x...) — data values (user-facing palette), not theme colors
- [06-05]: Colors.transparent retained structurally — not a warm/cold visual surface
- [06-05]: floating_capture_window.dart skipped — no UI elements (window management utility only)
- [06-05]: Eisenhower domain model migrated to AppColors.eisenhowerQ* refs for consistency
- [07-01]: FadeThroughPage wraps CustomTransitionPage with 250ms FadeThroughTransition for lateral sidebar nav
- [07-01]: SharedAxisPage wraps CustomTransitionPage with 300ms SharedAxisTransition.vertical for drill-down
- [07-01]: dialogScaleTransitionBuilder as standalone function for dialog transition reuse (95%→100% scale+fade)
- [07-01]: NoTransitionPage with Duration.zero for instant-switch cases
- [07-01]: state.pageKey on all CustomTransitionPage instances enables rapid-nav interrupt
- [07-02]: Per-item .animate() with calculated delay instead of list extension (avoids key conflicts with ReorderableListView)
- [07-02]: _hasAnimated flag pattern in ConsumerStatefulWidget for one-time stagger on navigation entry
- [07-02]: Insert animation via previous task ID set tracking (diff detects new IDs)
- [07-02]: Non-completion removal relies on existing Dismissible swipe (acceptable for v1.1)
- [07-02]: AnimatedSwitcher on Next Actions and Context View for filter crossfade
- [07-03]: Warm amber icon at 60% (light) / 70% (dark) opacity for empty states — not textHint-based
- [07-03]: Section-aware _emptyStateForSection helper for task_list_page inbox vs generic copy
- [07-03]: CelebrationOverlay uses TweenSequence glow pulse (40% fade-in, 60% fade-out)
- [07-03]: _hasReceivedInitialProgress flag prevents project celebration on page load when already 100%
- [07-03]: Confetti warm palette: amber, coral, success green, amber-light, warning
- [07-04]: AppScrollBehavior on MaterialApp.router (global) over ScrollConfiguration widget wrapper
- [07-04]: ThemeData.focusColor for ListTile focus — no focusColor param on ListTileThemeData
- [07-04]: Hide go_router NoTransitionPage via import hide to resolve name conflict with custom version
- [07-04]: SidebarItem Focus widget with onFocusChange + onKeyEvent for Enter/Space activation
- [07-04]: shouldReduceMotion helper in separate motion.dart (shared utility for all animation code)
- [08-01]: ReviewStep uses built-in Enum.index instead of custom index field — Dart prohibits concrete members named 'index' on Enum
- [08-01]: ReviewSessionModel uses const factory + private constructor pattern for Freezed computed getters
- [08-01]: isReviewDue compares last completed session date against most recent preferred weekday occurrence
- [08-02]: ProjectHealth computed from existing providers only — no new DB queries needed
- [08-02]: Healthy status hidden on project detail page for clean look (only stalled/needs_action shown)
- [08-02]: ReviewAggregateData in separate domain file for clean Freezed model separation
- [08-02]: ReviewAggregates uses keepAlive Notifier pattern for persistent review data
- [08-03]: AnimatedSwitcher+FadeThroughTransition over PageView for step transitions — simpler widget tree
- [08-03]: Focus+onKeyEvent over KeyboardListener for keyboard handling with Riverpod ref
- [08-03]: somedayTasksProvider (section_providers) for someday step — matches WaitingForPage pattern
- [08-03]: Go to Clarify button navigates to /clarify route rather than embedding ClarifyPage inline
- [08-04]: Review at sidebar branch index 10 — shifts Projects→11, Areas→12, Settings→13
- [08-04]: Warm amber 8px dot badge (not count) for review due indicator
- [08-04]: settingsReviewDay provider separate from reviewDay in review_providers — avoids cross-feature coupling
- [08-04]: DropdownButtonFormField with initialValue (not deprecated value) per Flutter 3.41
- [09-01]: Streak uses running counter with separate current/best tracking — current breaks on first gap, best tracks max across all runs
- [09-01]: Both new providers (reviewStreak, lastCompletedReview) watch activeReviewProvider for automatic invalidation on review completion
- [09-02]: Dashboard at sidebar branch index 10 — shifts Review→11, Projects→12, Areas→13, Settings→14
- [09-02]: Health metric cards use severity-coded left border accent (4px green/amber/coral) — not background tint
- [09-02]: Each dashboard section loads independently with its own AsyncValue.when — no single loading spinner
- [09-02]: _ReviewCompletionView converted from StatelessWidget to ConsumerWidget for streak provider access
- [quick-04]: Today/Upcoming views use date-based DAO queries, not status-based filtering — sections are virtual date ranges, not task statuses

### Pending Todos

None yet.

### Blockers/Concerns

- drift_crdt migration limitations — evaluate custom HLC columns on plain Drift as alternative (Phase 1)
- Flutter Linux launch reliability — smoke-test on 3+ distros before heavy feature work (Phase 1)
- iCloud sync fundamentally unreliable for structured data — CRDT file-per-device pattern required (Phase 4)

### Quick Tasks Completed

| # | Description | Date | Commit | Directory |
|---|-------------|------|--------|-----------|
| 1 | Fix dark mode dropdown readability, input field backspace and styling, sidebar counts accuracy | 2026-03-07 | adf29bf | .planning/quick/1-fix-dark-mode-dropdown-readability-input |
| 2 | Remove FAB, fix snackbar (compact/3s/positioned), inline date picker panels | 2026-03-07 | 0d50460 | .planning/quick/2-remove-fab-fix-snackbar-inline-datepicker |
| 3 | Modernize Tags & Contexts pages — dark mode, modern inputs, palette toggle, refined tiles | 2026-03-07 | aac63bc | .planning/quick/3-modernize-tags-contexts-pages |
| 4 | Fix Today/Upcoming views showing empty — date-based DAO queries + provider routing | 2026-03-08 | 0f872bf | .planning/quick/4-fix-scheduled-tasks-view-showing-empty-l |

## Session Continuity

Last session: 2026-03-08
Stopped at: Completed quick task 4 — fix Today/Upcoming scheduled views
Resume file: N/A — all phases complete
