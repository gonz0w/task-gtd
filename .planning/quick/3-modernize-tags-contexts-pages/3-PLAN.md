---
phase: quick-fix-03
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - lib/features/tags/presentation/pages/tag_management_page.dart
  - lib/features/contexts/presentation/pages/context_management_page.dart
autonomous: true
requirements: []

must_haves:
  truths:
    - "Both pages are fully dark-mode-aware — no hardcoded light-mode colors"
    - "Add input uses modern rounded container style (matching InlineAddTask pattern)"
    - "Tag color palette has subtle background, proper spacing, and dark mode support"
    - "List tiles use custom styled rows instead of plain ListTile — consistent with app aesthetic"
    - "Typography and spacing match established patterns (headlineSmall w600, 24px horizontal padding)"
  artifacts:
    - path: "lib/features/tags/presentation/pages/tag_management_page.dart"
      provides: "Modern tag management page with dark mode, refined color palette, styled tiles"
    - path: "lib/features/contexts/presentation/pages/context_management_page.dart"
      provides: "Modern context management page with dark mode, styled tiles"
---

<objective>
Modernize Tags and Contexts management pages to match the warm Wunderlist aesthetic used throughout the rest of the app.

Purpose: Fix dark-mode readability issues and align visual language with established patterns (InlineAddTask, task_detail_panel, settings).
Output: Both pages visually consistent with the rest of the app in both light and dark modes.
</objective>

<tasks>
1. Redesign TagManagementPage — dark-mode-aware colors, modern rounded input container, refined color palette UX, custom styled tag tiles
2. Redesign ContextManagementPage — dark-mode-aware colors, modern rounded input container, custom styled context tiles
</tasks>
