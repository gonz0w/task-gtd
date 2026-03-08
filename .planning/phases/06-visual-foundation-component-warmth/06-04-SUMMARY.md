---
phase: "06-visual-foundation-component-warmth"
plan: "04"
subsystem: "shell, tasks"
tags: [warmth, spacing, tokens, sidebar, task-row, detail-panel, migration]
dependency_graph:
  requires:
    - phase: "06-01"
      provides: "Spacing constants, warm color palette, WarmthTheme extension"
    - phase: "06-02"
      provides: "Global no-ripple, warm component themes"
    - phase: "06-03"
      provides: "Density mode provider"
  provides: [warm-sidebar, warm-task-row, warm-detail-panel, warm-task-list, warm-inline-add, warm-creation-form, warm-subtask-list]
  affects: [all-task-views, shell-layout, sidebar-navigation]
tech_stack:
  added: []
  patterns: [Spacing-constants, WarmthTheme-cardShadow, MouseRegion-hover, isDark-aware-colors]
key_files:
  created: []
  modified:
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/shell/presentation/widgets/sidebar_item.dart
    - lib/features/shell/presentation/widgets/sidebar_group.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/tasks/presentation/widgets/task_row.dart
    - lib/features/tasks/presentation/widgets/task_detail_panel.dart
    - lib/features/tasks/presentation/pages/task_list_page.dart
    - lib/features/tasks/presentation/widgets/inline_add_task.dart
    - lib/features/tasks/presentation/widgets/task_creation_form.dart
    - lib/features/tasks/presentation/widgets/subtask_list.dart
decisions:
  - SidebarItem converted from StatelessWidget to StatefulWidget for MouseRegion hover state tracking
  - Hard divider between sidebar and content area removed — sidebar background color creates visual zone per CONTEXT.md
  - Sidebar item vertical padding set to Spacing.md (12px) for generous density matching 10-12px guideline
  - Detail panel sections use Spacing.sm (8) and Spacing.md (12) for tighter content-dense spacing per CONTEXT.md
  - Dialog radius in TaskCreationForm set to 18px matching CONTEXT.md dialog radius
  - CircularProgressIndicator color changed from Colors.white to AppColors.surface (no pure white)
metrics:
  duration: "10 min"
  completed: "2026-03-07T22:38:49Z"
---

# Phase 6 Plan 04: Core Shell & Task Widget Warmth Migration Summary

**Migrated 10 core shell and task files to Spacing constants and warm AppColors tokens — sidebar with hover animation, task row with 30 Spacing refs, detail panel with warm shadows and tighter gaps, all forms and lists with consistent spacing grid.**

## What Was Done

### Task 1: Migrate sidebar + shell to warm tokens and spacing (30e7e01)

- **sidebar.dart**: Replaced 25+ hardcoded SizedBox/EdgeInsets values with Spacing constants. Removed the hard `Divider(height: 1)` between settings and nav — replaced with `SizedBox(height: Spacing.xs)` gap. All dialog SizedBox widths use `Spacing.sm`. Border radius values use `Spacing.sm` (8px). Project progress bar padding uses `Spacing.lg`.
- **sidebar_item.dart**: Converted from `StatelessWidget` to `StatefulWidget` with `_isHovered` state. Added `MouseRegion` with `onEnter`/`onExit` for hover detection. `AnimatedContainer` (150ms) shows `AppColors.sidebarHov(context)` on hover, `AppColors.sidebarSel(context)` when selected. Replaced `Material`+`InkWell` with `MouseRegion`+`GestureDetector` (no ripple). Padding uses `Spacing.md` (12px) for generous sidebar item density.
- **sidebar_group.dart**: Replaced hardcoded padding with `Spacing.md`/`Spacing.xs`/`Spacing.lg`/`Spacing.sm`. Made divider color isDark-aware with `AppColors.darkDivider`/`AppColors.divider`. Header text color isDark-aware.
- **shell_page.dart**: Removed explicit `Container(width: 1)` vertical divider between sidebar and content — sidebar background color alone creates the visual zone per CONTEXT.md "no hard divider line". Added Spacing import and replaced dialog `SizedBox(width: 8)` with `Spacing.sm`.

### Task 2: Migrate task widgets to warm tokens and spacing (6d6fd54)

- **task_row.dart** (907 lines → 30 Spacing refs): All SizedBox/EdgeInsets replaced with Spacing constants. Drag feedback uses `Spacing.sm` border radius. Dismiss background uses `Spacing.lg + Spacing.xs`. Disclosure arrow, checkbox gap, recurrence/subtask badge spacing all use grid constants. Context menu SizedBox widths all `Spacing.sm`. **Completion animation completely untouched** — `_completionController`, `_checkScaleAnimation`, `_flashAnimation`, `AnimatedBuilder`, `SlideTransition` all preserved exactly.
- **task_detail_panel.dart** (986 lines → 30 Spacing refs): Added `WarmthTheme.cardShadow` to panel container decoration for warm shadow float. Header padding `Spacing.lg/md/sm`. Scrollable content `Spacing.lg`. Section dividers spaced with `Spacing.md` (12px) and `Spacing.lg + Spacing.xs` (20px) for tighter detail panel density per CONTEXT.md. Quick-pick chip padding and calendar spacing use grid constants.
- **task_list_page.dart**: Section header uses `Spacing.xl` (24px). Error state padding `Spacing.xl`. List bottom padding `Spacing.xxxl + Spacing.xl` (72px). Empty state text colors made isDark-aware. Proxy decorator border radius `Spacing.sm`.
- **inline_add_task.dart**: Container margin `Spacing.lg`/`Spacing.sm`, padding `Spacing.md`/`Spacing.xs`. Icon padding and content padding use grid constants. Border radius `Spacing.md` (12px).
- **task_creation_form.dart**: Dialog border radius changed from 12 to 18px per CONTEXT.md. All SizedBox/EdgeInsets replaced. `Colors.white` spinner changed to `AppColors.surface`. Header/close button/date field colors made isDark-aware. Date picker field border radius `Spacing.sm`.
- **subtask_list.dart**: Section header bottom padding `Spacing.sm`. Proxy decorator radius `Spacing.xs`. Add input spacing constants. Drag handle color made isDark-aware. All SizedBox widths use `Spacing.sm`/`Spacing.xs`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Fixed isDark-awareness in task_list_page empty state**
- **Found during:** Task 2
- **Issue:** Empty state `_EmptyState` used hardcoded `AppColors.textSecondary` and `AppColors.textHint` without isDark check — would show wrong colors in dark mode
- **Fix:** Added isDark ternary for both text colors
- **Files modified:** lib/features/tasks/presentation/pages/task_list_page.dart
- **Commit:** 6d6fd54

**2. [Rule 1 - Bug] Fixed isDark-awareness in task_creation_form**
- **Found during:** Task 2
- **Issue:** Title text color, close button hint color, and date picker field text used hardcoded light-mode AppColors without isDark check
- **Fix:** Added isDark ternary for all three locations
- **Files modified:** lib/features/tasks/presentation/widgets/task_creation_form.dart
- **Commit:** 6d6fd54

**3. [Rule 2 - Missing] Changed Colors.white to AppColors.surface in spinner**
- **Found during:** Task 2
- **Issue:** `CircularProgressIndicator` used `Colors.white` which violates "no pure white" rule from CONTEXT.md
- **Fix:** Changed to `AppColors.surface` (warm off-white)
- **Files modified:** lib/features/tasks/presentation/widgets/task_creation_form.dart
- **Commit:** 6d6fd54

**4. [Rule 1 - Bug] Fixed isDark-awareness in subtask_list drag handle**
- **Found during:** Task 2
- **Issue:** Drag handle icon used hardcoded `AppColors.textHint` without isDark check
- **Fix:** Added isDark ternary
- **Files modified:** lib/features/tasks/presentation/widgets/subtask_list.dart
- **Commit:** 6d6fd54

## Verification

- `dart analyze lib/features/shell/` — **No errors** (19 infos, all pre-existing)
- `dart analyze lib/features/tasks/` — **No errors** (38 infos/1 pre-existing warning, all pre-existing)
- Zero `Color(0x...)` literals in sidebar.dart, sidebar_item.dart, task_row.dart, task_detail_panel.dart
- `Spacing\.` references: sidebar.dart (25), task_row.dart (30), task_detail_panel.dart (30)
- `_completionController` present in task_row.dart (11 references — animation preserved)
- Sidebar hover state via MouseRegion + AnimatedContainer (150ms)
- No hard divider between sidebar and content in shell_page.dart

## Commits

| Task | Commit | Message |
|------|--------|---------|
| 1 | 30e7e01 | feat(06-04): migrate sidebar + shell to warm tokens and spacing |
| 2 | 6d6fd54 | feat(06-04): migrate task widgets to warm tokens and spacing constants |

## Duration

10 minutes (2 tasks, 10 files modified)
