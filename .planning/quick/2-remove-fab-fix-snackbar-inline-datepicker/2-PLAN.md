---
phase: quick-fix-02
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - lib/features/shell/presentation/pages/shell_page.dart
  - lib/core/providers/undo_providers.dart
  - lib/core/theme/app_theme.dart
  - lib/features/tasks/presentation/widgets/task_detail_panel.dart
autonomous: true
requirements: []

must_haves:
  truths:
    - "Quick capture FAB removed — keyboard shortcuts (Ctrl+N / Ctrl+Shift+N) remain"
    - "Undo snackbar auto-dismisses in 3 seconds, is compact, and sits above the input bar"
    - "Due date and defer date use inline slide-in panel instead of modal dialog"
    - "Inline date picker has quick-pick chips (Today, Tomorrow, Next Week, In 3 days)"
    - "Inline date picker has compact calendar month grid with month navigation"
  artifacts:
    - path: "lib/features/shell/presentation/pages/shell_page.dart"
      provides: "No FAB — comment-only placeholder"
    - path: "lib/core/providers/undo_providers.dart"
      provides: "Compact snackbar with 3s duration, 64px bottom margin, rounded shape"
    - path: "lib/core/theme/app_theme.dart"
      provides: "SnackBarThemeData for both light and dark themes"
    - path: "lib/features/tasks/presentation/widgets/task_detail_panel.dart"
      provides: "_DateSection with AnimatedSize slide-in, _InlineDatePicker with calendar"
---

<objective>
Three UX improvements: remove visual noise (FAB), fix intrusive notification, and replace modal date picker with elegant inline panel.

Purpose: Polish the UI to match the warm Wunderlist aesthetic and keep interactions in-context.
Output: Cleaner shell, subtle undo toast, inline date picking in the detail panel.
</objective>

<tasks>
1. Remove quick capture FAB, keep Ctrl+N / Ctrl+Shift+N keyboard shortcuts
2. Redesign undo snackbar — compact, 3s auto-dismiss, margin above input bar, theme-level styling
3. Replace showDatePicker modal with _DateSection inline slide-in (AnimatedSize pattern) for both due date and defer date
</tasks>
