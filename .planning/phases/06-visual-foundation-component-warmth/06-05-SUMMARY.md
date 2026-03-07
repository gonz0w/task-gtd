---
phase: 06-visual-foundation-component-warmth
plan: 05
subsystem: presentation
tags: [warmth, spacing, color-tokens, migration, ui]
dependency_graph:
  requires: [06-01, 06-02, 06-03]
  provides: [complete-warm-migration]
  affects: [all-presentation-files]
tech_stack:
  added: []
  patterns: [spacing-constants, warm-color-tokens, isDark-ternaries]
key_files:
  created: []
  modified:
    - lib/features/clarify/presentation/widgets/triage_card.dart
    - lib/features/clarify/presentation/widgets/routing_bar.dart
    - lib/features/clarify/presentation/widgets/inbox_zero_celebration.dart
    - lib/features/clarify/presentation/pages/clarify_page.dart
    - lib/features/engage/presentation/pages/context_view_page.dart
    - lib/features/engage/presentation/pages/next_actions_page.dart
    - lib/features/engage/presentation/widgets/context_filter_popover.dart
    - lib/features/engage/presentation/widgets/newly_available_section.dart
    - lib/features/engage/domain/eisenhower.dart
    - lib/features/search/presentation/widgets/search_bar_widget.dart
    - lib/features/search/presentation/widgets/search_results_popover.dart
    - lib/features/capture/presentation/widgets/quick_capture_dialog.dart
    - lib/features/capture/presentation/widgets/inline_token_detector.dart
    - lib/features/projects/presentation/pages/project_detail_page.dart
    - lib/features/areas/presentation/pages/area_dashboard_page.dart
    - lib/features/tags/presentation/pages/tag_management_page.dart
    - lib/features/contexts/presentation/pages/context_management_page.dart
    - lib/features/tasks/presentation/pages/someday_page.dart
    - lib/features/tasks/presentation/pages/waiting_for_page.dart
    - lib/features/tasks/presentation/pages/logbook_page.dart
    - lib/features/tasks/presentation/widgets/recurrence_picker.dart
    - lib/features/tasks/presentation/widgets/notes_editor.dart
    - lib/features/shell/presentation/widgets/shortcut_cheat_sheet.dart
    - lib/features/shell/presentation/widgets/sync_status_indicator.dart
    - lib/features/settings/presentation/pages/settings_page.dart
decisions:
  - Tag color presets kept as Color(0x...) literals — they are data values (user-facing palette), not theme colors
  - Colors.transparent retained where used structurally (Material color, day chip background) — not a warm/cold visual
  - floating_capture_window.dart skipped — no UI elements (window management utility only)
  - Eisenhower domain model migrated to AppColors.eisenhowerQ* references
metrics:
  duration: 11 min
  completed: 2026-03-07
---

# Phase 6 Plan 5: Complete View-Level Warm Migration Summary

Warm color tokens (AppColors.*) and 4px-grid spacing constants (Spacing.*) applied to all 25 remaining presentation files across clarify, engage, capture, search, projects, areas, tags, contexts, logbook, someday, waiting-for, recurrence picker, notes editor, settings, shortcut cheat sheet, and sync status indicator.

## What Was Done

### Task 1: Migrate clarify, engage, capture, and search widgets (commit a821ac3)

Migrated 13 files across 4 feature areas:

- **triage_card.dart** — Container with warm shadow replacing Card elevation, Spacing constants for all padding
- **routing_bar.dart** — Spacing constants for Wrap spacing, SizedBox, EdgeInsets throughout 609-line file
- **inbox_zero_celebration.dart** — Spacing constants
- **clarify_page.dart** — Spacing constants throughout
- **context_view_page.dart** — Spacing constants for layout gaps
- **next_actions_page.dart** — Spacing constants, AppColors.warmCoral for NEW badge
- **context_filter_popover.dart** — Spacing constants for dialog layout
- **newly_available_section.dart** — AppColors.warmCoral replacing Color(0xFFD4816B), Spacing constants
- **search_bar_widget.dart** — Spacing constants for search input layout
- **search_results_popover.dart** — Warm dialog shadow, 12px radius, Spacing constants, WarmthTheme import
- **quick_capture_dialog.dart** — 18px dialog radius, zero elevation, AppColors.surface replacing Colors.white, Spacing constants
- **inline_token_detector.dart** — AppColors.shadowTint replacing Colors.black26, Spacing constants
- **eisenhower.dart** — AppColors.eisenhowerQ1-Q4 replacing Color(0x...) literals in domain model
- **floating_capture_window.dart** — Skipped (no UI elements, window management utility only)

### Task 2: Migrate remaining pages and widgets (commit bd390d8)

Migrated 12 files across projects, areas, tags, contexts, tasks, shell, and settings:

- **project_detail_page.dart** — Spacing constants for all SizedBox/EdgeInsets (header, next action card, task list, empty state)
- **area_dashboard_page.dart** — Spacing import added, all padding/margins to Spacing constants
- **tag_management_page.dart** — Spacing constants, Colors.white → AppColors.surface for palette check icon and selected color indicator
- **context_management_page.dart** — Spacing constants throughout, consistent with tags page pattern
- **someday_page.dart** — Spacing import, all 14 spacing patterns migrated across page, task rows, inline add, empty state
- **waiting_for_page.dart** — Spacing import, table header/row padding, constraint boxes, empty state
- **logbook_page.dart** — Spacing import, date group headers, task rows, project chip padding, empty state
- **recurrence_picker.dart** — Spacing import, all 26 spacing patterns migrated (natural language input, frequency selector, interval inputs, day chips, type toggle, preview, summary row), Colors.white → AppColors.surface
- **notes_editor.dart** — Spacing import, editor padding constants
- **shortcut_cheat_sheet.dart** — AppColors/Spacing imports, Colors.white/grey → AppColors.darkTextPrimary/sidebarBackground/border for key badges
- **sync_status_indicator.dart** — Spacing import, horizontal/vertical padding constants
- **settings_page.dart** — Spacing import, all section spacing (appearance, density, notifications, dividers)

### Task 3: Human verification checkpoint

**Status: Pending human verification.** This is a `checkpoint:human-verify` task that requires visual inspection of the full app in both light and dark mode to confirm the warm visual language is consistent across all views.

## Verification Results

- `dart analyze lib/features/` — **0 errors** (69 info-level hints only, all pre-existing)
- `Color(0x` grep across features — **Only tag_management_page.dart** has Color(0x...) literals, and these are the tag color preset palette (data values, not theme colors) — acceptable
- `Colors.white` / `Colors.black` grep — **Zero results** across all features
- `Colors.transparent` retained in structural contexts only (Material widget color, day chip unselected background)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing] Eisenhower domain model needed color migration**
- **Found during:** Task 1
- **Issue:** `lib/features/engage/domain/eisenhower.dart` had `Color(0x...)` literals for quadrant colors that weren't in the plan's file list
- **Fix:** Replaced with `AppColors.eisenhowerQ1-Q4` references
- **Files modified:** lib/features/engage/domain/eisenhower.dart
- **Commit:** a821ac3

**2. [Rule 3 - Blocking] Tag color presets kept as Color(0x...) literals**
- **Found during:** Task 2 verification
- **Issue:** `_tagColorPresets` map in tag_management_page.dart uses Color(0x...) for preset colors
- **Resolution:** Intentionally kept — these are data values (user-facing color palette choices), not theme colors. They don't represent surfaces, text, or borders.

## Self-Check: PASSED
