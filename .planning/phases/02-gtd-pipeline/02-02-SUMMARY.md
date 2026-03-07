---
phase: 02-gtd-pipeline
plan: 02
subsystem: ui, data
tags: [riverpod, freezed, repository, sidebar, contexts, tags, projects, areas, crud]

requires:
  - phase: 02-gtd-pipeline/01
    provides: ProjectDao, AreaDao, ContextDao, TagDao with full CRUD and join queries

provides:
  - ProjectRepository, AreaRepository, ContextRepository, TagRepository with UUIDv7 and CRDT
  - ProjectModel, AreaModel, ContextModel, TagModel Freezed domain classes
  - Riverpod stream providers (projectList, areaList, contextList, tagList) for reactive UI
  - Mutations notifier classes (ProjectMutations, AreaMutations, ContextMutations, TagMutations)
  - Dynamic sidebar with project/area tree and progress bars
  - Context management page with @-prefix display and CRUD
  - Tag management page with 10-color preset palette and CRUD
  - New project creation dialog from sidebar

affects: [02-03, 02-04, 02-05, 02-06, 02-07]

tech-stack:
  added: []
  patterns: [feature-first repository pattern (DAO→Repository→Provider→Widget), Mutations notifier for CRUD, ConsumerWidget sidebar with dynamic data]

key-files:
  created:
    - lib/features/projects/domain/project_model.dart
    - lib/features/projects/data/project_repository.dart
    - lib/features/projects/presentation/providers/project_providers.dart
    - lib/features/areas/domain/area_model.dart
    - lib/features/areas/data/area_repository.dart
    - lib/features/areas/presentation/providers/area_providers.dart
    - lib/features/contexts/domain/context_model.dart
    - lib/features/contexts/data/context_repository.dart
    - lib/features/contexts/presentation/providers/context_providers.dart
    - lib/features/contexts/presentation/pages/context_management_page.dart
    - lib/features/tags/domain/tag_model.dart
    - lib/features/tags/data/tag_repository.dart
    - lib/features/tags/presentation/providers/tag_providers.dart
    - lib/features/tags/presentation/pages/tag_management_page.dart
  modified:
    - lib/features/shell/presentation/widgets/sidebar.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/core/routing/app_router.dart
    - lib/features/tasks/presentation/pages/task_list_page.dart

key-decisions:
  - "Sidebar changed from StatelessWidget to ConsumerWidget to watch project/area providers"
  - "Branch index mapping: 0-8 static items (Inbox through Tags), 9+ dynamic projects"
  - "Tag color palette uses 10 preset warm tones (no full color wheel) per CONTEXT.md agent discretion"
  - "Project creation via AlertDialog from sidebar '+' button (lightweight UX)"
  - "Areas rendered as collapsible groups with expand/collapse toggle in sidebar"

patterns-established:
  - "Feature-first module: domain model (Freezed) → repository (@riverpod provider) → mutations notifier → stream provider"
  - "Management page pattern: list + inline add + swipe-to-dismiss + inline edit"
  - "Dynamic sidebar items: ConsumerWidget watches providers, builds items with computed indices"

requirements-completed: [ORG-01, ORG-05, ORG-06, ORG-10]

duration: 9min
completed: 2026-03-07
---

# Phase 2 Plan 02: Entity Repositories, Providers & Sidebar Summary

**4 feature modules (Projects, Areas, Contexts, Tags) with Freezed domain models, repository layer, and Riverpod providers; dynamic sidebar with project/area tree and progress bars; context and tag management pages with full CRUD**

## Performance

- **Duration:** 9 min
- **Started:** 2026-03-07T13:48:22Z
- **Completed:** 2026-03-07T13:57:58Z
- **Tasks:** 2
- **Files modified:** 31

## Accomplishments
- Complete DAO → Repository → Provider → Widget pipeline for all 4 GTD organizational entities
- Dynamic sidebar replacing disabled placeholders with real project/area tree, progress bars, and collapsible area groups
- Context management page with @-prefix display, inline add/edit, swipe-to-dismiss delete
- Tag management page with 10-color preset palette, inline add/edit, swipe-to-dismiss delete
- New project creation dialog accessible from sidebar "+" button
- Router updated with /contexts, /tags, /projects/:projectId, /areas/:areaId routes

## Task Commits

Each task was committed atomically:

1. **Task 1: Create repositories, domain models, and providers for Projects, Areas, Contexts, Tags** - `2a412c9` (feat)
2. **Task 2: Update sidebar with dynamic project/area tree, add context and tag management pages** - `79a54d1` (feat)

## Files Created/Modified
- `lib/features/projects/domain/project_model.dart` — Freezed model with taskCount/completedCount computed fields
- `lib/features/projects/data/project_repository.dart` — CRUD + watchProgress + watchNextAction
- `lib/features/projects/presentation/providers/project_providers.dart` — projectList stream + ProjectMutations notifier
- `lib/features/areas/domain/area_model.dart` — Freezed model for Areas of Responsibility
- `lib/features/areas/data/area_repository.dart` — CRUD + watchWithProjects for dashboard
- `lib/features/areas/presentation/providers/area_providers.dart` — areaList stream + AreaMutations notifier
- `lib/features/contexts/domain/context_model.dart` — Freezed model with optional icon field
- `lib/features/contexts/data/context_repository.dart` — CRUD operations
- `lib/features/contexts/presentation/providers/context_providers.dart` — contextList stream + ContextMutations notifier
- `lib/features/contexts/presentation/pages/context_management_page.dart` — Full CRUD management UI with @-prefix
- `lib/features/tags/domain/tag_model.dart` — Freezed model with optional color field
- `lib/features/tags/data/tag_repository.dart` — CRUD + addToTask/removeFromTask for task-tag association
- `lib/features/tags/presentation/providers/tag_providers.dart` — tagList stream + TagMutations notifier
- `lib/features/tags/presentation/pages/tag_management_page.dart` — Full CRUD management UI with color picker
- `lib/features/shell/presentation/widgets/sidebar.dart` — ConsumerWidget with dynamic project/area tree
- `lib/features/shell/presentation/pages/shell_page.dart` — Added project creation dialog, onAddProject callback
- `lib/core/routing/app_router.dart` — Added /contexts, /tags branches + dynamic project/area routes
- `lib/features/tasks/presentation/pages/task_list_page.dart` — Added optional projectId/areaId params

## Decisions Made
- **Sidebar as ConsumerWidget:** Changed from StatelessWidget to ConsumerWidget to watch project/area providers for dynamic content.
- **Static + dynamic index mapping:** Top 9 items (Inbox through Tags) use fixed branch indices 0-8; dynamic projects use indices 9+ computed at render time. Branch out-of-range clamped in shell_page.
- **Tag color presets:** 10 warm-tone preset colors (coral, amber, warm yellow, sage, teal, sky blue, indigo, lavender, rose, warm brown) rather than a full color wheel — per CONTEXT.md agent discretion.
- **Project creation via dialog:** Simple AlertDialog with name field, triggered from sidebar "+" hint. Lightweight UX for quick project creation.
- **Collapsible area groups:** Areas rendered with expand/collapse toggle, projects indented underneath matching CONTEXT.md "nested tree sidebar" decision.

## Deviations from Plan

None — plan executed exactly as written.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- All GTD entity CRUD is wired end-to-end (DAO → Repository → Provider → UI)
- Context and tag management pages ready for use in clarify workflow (Plan 02-04)
- Dynamic sidebar ready for project navigation and organizing (Plan 02-05)
- Project creation available for clarify "route to project" flow
- Tag association (addToTask/removeFromTask) ready for task detail integration

## Self-Check: PASSED

All 14 created files verified. Both task commits (2a412c9, 79a54d1) verified.

---
*Phase: 02-gtd-pipeline*
*Completed: 2026-03-07*
