---
phase: 01-foundation-data-model
plan: 04
subsystem: tasks, ui, database
tags: [flutter_quill, markdown_quill, drift, dao, riverpod, freezed, subtasks, detail-panel, notes-editor]

requires:
  - phase: 01-foundation-data-model/01
    provides: Drift database with Tasks/Subtasks tables, theme
  - phase: 01-foundation-data-model/02
    provides: Navigation shell with sidebar, ShellPage layout, go_router
  - phase: 01-foundation-data-model/03
    provides: Task CRUD pipeline (DAO, repository, providers, TaskRow)

provides:
  - SubtaskDao with CRDT-safe CRUD, soft-delete, and batch reorder
  - Freezed SubtaskModel domain class
  - SubtaskRepository with UUIDv7 generation and reactive watch
  - TaskDetailMutations notifier for single-task field mutations
  - SubtaskMutations notifier for subtask add, complete, delete, reorder
  - TaskDetailPanel right-side sliding panel with all editable fields
  - NotesEditor using flutter_quill with markdown_quill for WYSIWYG markdown
  - SubtaskList with always-ready input, drag reorder, swipe-to-dismiss
  - TaskRow inline subtask expand with disclosure arrow
  - ShellPage 2-column/3-column layout with SelectedTaskId provider

affects: [01-05]

tech-stack:
  added: [markdown (direct dependency for flutter_quill conversion)]
  patterns: [TaskDetailMutations notifier for per-task mutations, SelectedTaskId @riverpod notifier for panel state, markdown_quill bidirectional Delta-to-markdown conversion, AnimatedSize for panel slide-in]

key-files:
  created:
    - lib/core/database/daos/subtask_dao.dart
    - lib/features/tasks/domain/subtask_model.dart
    - lib/features/tasks/data/subtask_repository.dart
    - lib/features/tasks/presentation/providers/task_detail_provider.dart
    - lib/features/tasks/presentation/providers/subtask_provider.dart
    - lib/features/tasks/presentation/widgets/task_detail_panel.dart
    - lib/features/tasks/presentation/widgets/notes_editor.dart
    - lib/features/tasks/presentation/widgets/subtask_list.dart
  modified:
    - lib/core/database/database.dart
    - lib/features/tasks/presentation/widgets/task_row.dart
    - lib/features/shell/presentation/pages/shell_page.dart
    - lib/features/tasks/presentation/pages/task_list_page.dart
    - pubspec.yaml

key-decisions:
  - "Renamed TaskDetailNotifier to TaskDetailMutations to avoid Riverpod codegen name collision with taskDetailProvider"
  - "Renamed SubtaskNotifier to SubtaskMutations for consistent naming pattern with TaskMutations"
  - "Used @riverpod SelectedTaskId notifier instead of StateProvider (removed in Riverpod 3.x)"
  - "AnimatedSize for panel slide-in rather than SlideTransition — simpler and handles resize cleanly"
  - "Clipboard toolbar buttons omitted to avoid experimental API warnings"

patterns-established:
  - "Mutations naming: All mutation notifiers use *Mutations suffix to avoid codegen collision with stream providers"
  - "Detail panel pattern: SelectedTaskId provider drives panel visibility, AnimatedSize handles transition"
  - "Notes editor pattern: flutter_quill + markdown_quill with debounced auto-save, edit/read mode toggle"
  - "Subtask list pattern: ReorderableListView with always-ready input, swipe-to-dismiss delete"

requirements-completed: [TSK-05, TSK-06]

duration: 13min
completed: 2026-03-07
---

# Phase 1 Plan 04: Task Detail Panel, Subtask System, and Markdown Notes Editor Summary

**Right-side sliding task detail panel with flutter_quill WYSIWYG notes editor (markdown storage), rich subtask system with drag reorder and always-ready input, and inline subtask expand in task rows**

## Performance

- **Duration:** 13 min
- **Started:** 2026-03-07T03:49:27Z
- **Completed:** 2026-03-07T04:02:31Z
- **Tasks:** 2
- **Files modified:** 25 (8 created, 5 modified, 12 generated)

## Accomplishments
- Full subtask data layer: SubtaskDao with CRDT-safe CRUD, Freezed SubtaskModel, SubtaskRepository with UUIDv7
- Task detail panel slides in from right (400px) with all editable fields: title, due date, defer date, notes, subtasks, delete
- Notes editor uses flutter_quill with markdown_quill for bidirectional Delta-to-markdown conversion and debounced auto-save
- Subtask list with always-ready input (Google Keep style), drag reorder via ReorderableListView, swipe-to-dismiss delete
- Task rows show subtask count badge and disclosure arrow for inline subtask expand
- Shell layout smoothly transitions between 2-column (list) and 3-column (list + detail panel) modes

## Task Commits

Each task was committed atomically:

1. **Task 1: Create subtask data layer (DAO, model, repository) and detail panel providers** - `fc4c7eb` (feat)
2. **Task 2: Build task detail panel, notes editor, subtask list, and inline expand in task rows** - `a790086` (feat)

## Files Created/Modified
- `lib/core/database/daos/subtask_dao.dart` — Drift DAO with CRUD, soft-delete, batch reorder for subtasks
- `lib/core/database/daos/subtask_dao.g.dart` — Generated DAO mixin
- `lib/features/tasks/domain/subtask_model.dart` — Freezed domain model for subtasks
- `lib/features/tasks/domain/subtask_model.freezed.dart` — Generated Freezed code
- `lib/features/tasks/data/subtask_repository.dart` — Repository bridging domain and Drift with UUIDv7
- `lib/features/tasks/data/subtask_repository.g.dart` — Generated Riverpod provider
- `lib/features/tasks/presentation/providers/task_detail_provider.dart` — Stream provider + TaskDetailMutations notifier
- `lib/features/tasks/presentation/providers/task_detail_provider.g.dart` — Generated providers
- `lib/features/tasks/presentation/providers/subtask_provider.dart` — Stream provider + SubtaskMutations notifier
- `lib/features/tasks/presentation/providers/subtask_provider.g.dart` — Generated providers
- `lib/features/tasks/presentation/widgets/task_detail_panel.dart` — Right-side sliding panel with all editable fields
- `lib/features/tasks/presentation/widgets/notes_editor.dart` — flutter_quill WYSIWYG editor with markdown conversion
- `lib/features/tasks/presentation/widgets/subtask_list.dart` — Subtask list with always-ready input and drag reorder
- `lib/features/tasks/presentation/widgets/task_row.dart` — Updated with disclosure arrow for inline subtask expand
- `lib/features/shell/presentation/pages/shell_page.dart` — SelectedTaskId provider, 2/3-column layout with AnimatedSize
- `lib/features/shell/presentation/pages/shell_page.g.dart` — Generated provider code
- `lib/features/tasks/presentation/pages/task_list_page.dart` — Wired onTap to open detail panel
- `lib/core/database/database.dart` — Registered SubtaskDao in @DriftDatabase annotation
- `pubspec.yaml` — Added markdown as direct dependency

## Decisions Made
- **TaskDetailMutations naming:** Renamed from TaskDetailNotifier to avoid Riverpod codegen collision where both the stream provider and notifier would generate `taskDetailProvider`. TaskDetailMutations generates `taskDetailMutationsProvider` cleanly.
- **SubtaskMutations naming:** Applied the same pattern — SubtaskNotifier → SubtaskMutations for consistency and to generate `subtaskMutationsProvider`.
- **@riverpod SelectedTaskId:** Used `@riverpod` class-based notifier instead of `StateProvider` which was removed in Riverpod 3.x/flutter_riverpod 3.2.1.
- **AnimatedSize over SlideTransition:** AnimatedSize handles the panel appearing/disappearing with less complexity and better handles the width transition.
- **Clipboard toolbar buttons omitted:** The `showClipboardCut/Copy/Paste` properties are marked `@experimental` in flutter_quill 11.5.0, so they were omitted (they default to false).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Riverpod codegen name collision between taskDetail and TaskDetailNotifier**
- **Found during:** Task 1 (provider creation)
- **Issue:** Both `taskDetail` function and `TaskDetailNotifier` class generated `taskDetailProvider`, causing duplicate symbol
- **Fix:** Renamed notifier to `TaskDetailMutations` which generates `taskDetailMutationsProvider`
- **Files modified:** lib/features/tasks/presentation/providers/task_detail_provider.dart
- **Verification:** `flutter analyze` passes, codegen produces distinct providers
- **Committed in:** a790086 (Task 2 commit)

**2. [Rule 3 - Blocking] Riverpod codegen name collision between subtaskList and SubtaskNotifier**
- **Found during:** Task 2 (wiring UI to providers)
- **Issue:** `SubtaskNotifier` generated `subtaskProvider` which was confusing and inconsistent
- **Fix:** Renamed to `SubtaskMutations` which generates `subtaskMutationsProvider`
- **Files modified:** lib/features/tasks/presentation/providers/subtask_provider.dart
- **Verification:** `flutter analyze` passes, all widgets reference correct provider
- **Committed in:** a790086 (Task 2 commit)

**3. [Rule 3 - Blocking] StateProvider removed in flutter_riverpod 3.2.1**
- **Found during:** Task 2 (shell page integration)
- **Issue:** `StateProvider` used for selected task ID doesn't exist in Riverpod 3.x
- **Fix:** Used `@riverpod` class-based notifier `SelectedTaskId` with `select()` and `deselect()` methods
- **Files modified:** lib/features/shell/presentation/pages/shell_page.dart
- **Verification:** `flutter analyze` passes, detail panel opens/closes correctly
- **Committed in:** a790086 (Task 2 commit)

**4. [Rule 3 - Blocking] markdown package not a direct dependency**
- **Found during:** Task 2 (notes editor)
- **Issue:** `import 'package:markdown/markdown.dart'` failed — markdown was a transitive dependency only
- **Fix:** Added `markdown` as a direct dependency via `flutter pub add markdown`
- **Files modified:** pubspec.yaml, pubspec.lock
- **Verification:** Import resolves correctly, `flutter analyze` passes
- **Committed in:** a790086 (Task 2 commit)

**5. [Rule 1 - Bug] DefaultTextBlockStyle constructor requires non-null lineSpacing**
- **Found during:** Task 2 (notes editor)
- **Issue:** Passed `null` for `lineSpacing` parameter which requires `VerticalSpacing` type
- **Fix:** Changed to `VerticalSpacing(0, 0)` for zero line spacing
- **Files modified:** lib/features/tasks/presentation/widgets/notes_editor.dart
- **Verification:** `flutter analyze` passes
- **Committed in:** a790086 (Task 2 commit)

---

**Total deviations:** 5 auto-fixed (4 blocking, 1 bug)
**Impact on plan:** All fixes necessary for compilation with current Riverpod/flutter_quill versions. No scope creep.

## Review Findings

Review skipped — autonomous plan, no review infrastructure changes.

## Issues Encountered
None beyond the auto-fixed deviations above.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness
- Task detail panel fully operational — all fields editable with auto-save
- Notes editor stores markdown via flutter_quill + markdown_quill
- Subtask system complete with CRUD, drag reorder, and inline expand
- Shell layout handles smooth 2-column/3-column transitions
- Ready for Plan 01-05 (detailed creation form, completion animation, database tests, platform verification)

---
*Phase: 01-foundation-data-model*
*Completed: 2026-03-07*
