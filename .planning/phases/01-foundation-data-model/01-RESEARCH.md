# Phase 1: Foundation + Data Model - Research

**Researched:** 2026-03-06
**Domain:** Flutter desktop app scaffolding, CRDT-ready SQLite schema with Drift, task CRUD, list-based navigation shell, markdown notes
**Confidence:** HIGH (core stack well-documented), MEDIUM (CRDT column strategy, rich text editor selection)

## Summary

Phase 1 builds the foundation: a Flutter desktop app running on Linux and macOS with a CRDT-ready SQLite database, basic task CRUD, markdown notes, subtasks, and a list-based sidebar navigation shell. The core stack (Flutter, Drift, Riverpod, go_router) is mature, well-documented, and has clear patterns. The two areas requiring most care are: (1) baking CRDT metadata columns into the schema from day one using the Jei-sKappa/drift_crdt mixin approach, and (2) choosing the right markdown editing strategy — flutter_quill with markdown_quill conversion is the strongest option for WYSIWYG editing that stores markdown under the hood.

**Primary recommendation:** Use Drift 2.x with `NativeDatabase.createInBackground` + WAL mode for all database access. Apply the `CrdtColumns` mixin from Jei-sKappa/drift_crdt to every synced table from the first migration. Use go_router `StatefulShellRoute.indexedStack` for the sidebar navigation shell. Use flutter_quill + markdown_quill for rich-text notes editing that stores markdown.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **Full GTD skeleton from day one.** Sidebar shows all GTD sections even though most aren't functional yet: Inbox, Today, Upcoming, Someday/Maybe, Logbook, plus Projects and Areas sections. Non-functional sections appear but are disabled/empty until later phases activate them.
- **Grouped under headers.** Sections are grouped like Things 3: a top group (Inbox, Today, Upcoming, Anytime, Someday, Logbook), then a "Projects" group, then "Areas" group. Not a flat list.
- **Collapsible to icons.** Sidebar can collapse to a narrow icon-only rail to maximize the task list area.
- **Subtle item counts.** Each sidebar item shows a task count badge styled to be clean and understated.
- **Medium density rows.** Each row shows: checkbox, title, right-aligned due date badge, and a single-line truncated notes preview beneath the title.
- **Subtle overdue styling.** Only the due date text turns a warm red/coral color when overdue. The row itself stays visually unchanged.
- **Subtasks: count badge + inline expand.** Task rows show a subtask progress count (e.g., "2/5") as a badge. Clicking a disclosure arrow expands the subtask list inline.
- **Completion animation then slide-away.** Checking a task: checkbox fills, satisfying completion animation, then the row slides out after a short delay.
- **Dual creation paths.** Inline "add task" row at the bottom for quick entry. Plus a more detailed creation form with all fields.
- **Side panel editing.** Clicking a task opens a detail panel sliding in from the right. The task list remains visible and interactive on the left.
- **Rich-text toolbar for notes.** Notes editing uses a toolbar with formatting buttons (bold, italic, bullets, headers, links) that produces markdown under the hood. Rendered output is what they see when not editing.
- **Rich subtask model.** Subtasks support their own due dates and assignable properties. Always-ready empty input at the bottom. Reorderable via drag-and-drop. One level only.

### Agent's Discretion
- Exact sidebar icon choices for collapsed state
- Specific animation timing and easing curves for task completion
- Detail panel width and responsive breakpoint behavior
- Exact color values for overdue styling and Wunderlist-warm palette
- Which subtask properties beyond due date to include (keep minimal for Phase 1 — title, done, due date, sort order)
- Rich-text toolbar library selection (agent evaluates Flutter options)
- Whether the detailed creation form is a modal dialog or expands inline

### Deferred Ideas (OUT OF SCOPE)
None raised during discussion.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| TSK-01 | User can create, read, update, and delete tasks | Riverpod AsyncNotifier pattern for CRUD; Drift DAOs for data access; dual creation paths (inline + form) |
| TSK-02 | Tasks support due dates with overdue highlighting | DateTimeColumn in Drift table; conditional styling with warm coral color on due date text only |
| TSK-03 | Tasks support defer/start dates — hidden from views until defer date arrives | DateTimeColumn `deferDate` in schema; query filtering `WHERE deferDate IS NULL OR deferDate <= now` |
| TSK-05 | Tasks support one level of subtasks (checklists within tasks) | Separate `subtasks` table with FK to parent task; sort_order column for drag-and-drop; own due date column |
| TSK-06 | Tasks support markdown notes/descriptions | flutter_quill for WYSIWYG editing + markdown_quill for Delta-to-markdown conversion; flutter_markdown_plus for read-only rendering |
| DES-03 | UI is list-based only — no kanban, boards, or card views | Navigation shell enforces list-based views exclusively; sidebar + task list + detail panel layout |
| PLT-01 | App runs natively on macOS via Flutter desktop | Flutter 3.38+ stable; NativeDatabase for macOS; test on Apple Silicon |
| PLT-02 | App runs natively on Linux via Flutter desktop | Flutter 3.38+ stable; smoke-test on Ubuntu, Fedora, Arch with X11 and Wayland |
</phase_requirements>

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| **Flutter** | 3.38+ (stable) | Desktop UI framework | Only serious cross-platform desktop framework; native rendering; stable desktop since 3.0; used by Ubuntu installer, RustDesk |
| **Dart** | 3.10+ | Language | Comes with Flutter; strong typing, null safety, FFI for native libs |
| **Drift** | 2.x | SQLite ORM | Best SQLite toolkit for Dart; type-safe queries, reactive `watch()` streams, code generation, migrations; 989 code snippets in Context7 |
| **sqlite3_flutter_libs** | 0.5.x | SQLite native binaries | Bundles SQLite for all platforms |
| **Riverpod** | 3.x | State management | Industry consensus 2025-2026; compile-time safety, `@riverpod` code generation, built-in caching; 375+ code snippets in Context7 |
| **go_router** | 14.x | Navigation/routing | Official Flutter team package; `StatefulShellRoute.indexedStack` for sidebar navigation with state preservation; 3972 code snippets in Context7 |
| **Jei-sKappa/drift_crdt** | latest (git) | CRDT column mixin | Lightweight `CrdtColumns` mixin adds `isDeleted`, `hlc`, `nodeId`, `modified` columns to Drift tables; MIT licensed; explicit HLC-based conflict resolution; no pubspec override issues (unlike cachapa/drift_crdt 2.2.x) |
| **flutter_quill** | 11.x | Rich text editing | 2K+ pub likes; WYSIWYG toolbar; Delta format; desktop support (Linux, macOS, Windows); actively maintained |
| **markdown_quill** | 4.3.x | Delta-to-markdown conversion | Bidirectional conversion between Quill Delta and markdown; 40 pub likes; supports GFM extensions |
| **flutter_markdown_plus** | latest | Markdown rendering | Read-only markdown display; customizable styles; GitHub Flavored Markdown; continuation of official flutter_markdown |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| **riverpod_annotation** | 3.x | Riverpod code generation | Always — use `@riverpod` annotations |
| **riverpod_generator** | 3.x | Riverpod codegen (dev) | Dev dependency — generates provider code |
| **build_runner** | 2.x | Code generation runner | Dev dependency — required for Riverpod and Drift codegen |
| **drift_dev** | 2.x | Drift code generation (dev) | Dev dependency — generates database code from table definitions |
| **freezed** | 2.x | Immutable data classes | Domain models (Task, Subtask); generates copyWith, equality, sealed unions |
| **freezed_annotation** | 2.x | Freezed annotations | Always with freezed |
| **json_annotation** | 4.x | JSON serialization | Data serialization for changeset export |
| **json_serializable** | 6.x | JSON codegen (dev) | Dev dependency |
| **uuid** | 4.x | UUID generation | Task/subtask IDs — CRDTs need globally unique IDs, not auto-increment |
| **path_provider** | 2.x | App directory paths | Resolves platform-specific directories for database files |
| **path** | 1.8.x | Path manipulation | File path construction |
| **window_manager** | 0.5.x | Window management | Title bar, window sizing, close behavior; 1.1K likes |
| **very_good_analysis** | 7.x | Strict lint rules (dev) | Code quality enforcement |
| **mocktail** | 1.x | Mocking (dev) | Null-safe mocking for unit tests |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| **Jei-sKappa/drift_crdt** | cachapa/drift_crdt 2.2.x | cachapa version requires pubspec overrides for upstream packages and has migration limitations. Jei-sKappa is simpler mixin approach, MIT, no override issues. Risk: Jei-sKappa is newer (0 stars), but code is straightforward enough to maintain/fork |
| **Jei-sKappa/drift_crdt** | Manual HLC columns | More work but zero dependency risk. Add `hlc TEXT`, `node_id TEXT`, `modified TEXT`, `is_deleted INTEGER` columns manually to each table. Viable fallback if drift_crdt proves problematic |
| **flutter_quill** | appflowy_editor 6.x | AppFlowy Editor is newer, block-based (Notion-like). 499 pub likes. Better for block-level editing but more complex. flutter_quill is simpler, has markdown_quill for bidirectional markdown conversion, and matches the toolbar-driven UX better |
| **flutter_quill** | super_editor | From the Flutter Bounty Hunters. More flexible but lower-level — requires more manual setup. Better for custom editor experiences, overkill for task notes |
| **go_router** | Manual Navigator 2.0 | go_router provides `StatefulShellRoute` out of the box. Manual approach requires implementing state preservation, deep linking, and shell patterns from scratch |

**Installation (Phase 1 only):**
```bash
# Core dependencies
flutter pub add flutter_riverpod riverpod_annotation \
  drift drift_flutter sqlite3_flutter_libs path_provider path \
  window_manager \
  freezed_annotation json_annotation uuid \
  go_router \
  flutter_quill markdown_quill flutter_markdown_plus

# Dev dependencies
flutter pub add -d riverpod_generator build_runner \
  drift_dev freezed json_serializable \
  very_good_analysis mocktail

# CRDT mixin (from git until published to pub.dev)
# Add to pubspec.yaml:
# drift_crdt:
#   git:
#     url: https://github.com/Jei-sKappa/drift_crdt.git
#     ref: main

# Generate code after defining models
dart run build_runner build --delete-conflicting-outputs
```

## Architecture Patterns

### Recommended Project Structure (Phase 1)

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # MaterialApp.router, theme
├── bootstrap.dart                     # Database init, provider scope
│
├── core/
│   ├── database/
│   │   ├── database.dart              # @DriftDatabase definition
│   │   ├── database.g.dart            # Generated
│   │   ├── tables/
│   │   │   ├── tasks_table.dart       # Tasks table with CrdtColumns mixin
│   │   │   └── subtasks_table.dart    # Subtasks table with CrdtColumns mixin
│   │   └── daos/
│   │       ├── task_dao.dart          # Task CRUD operations
│   │       └── subtask_dao.dart       # Subtask CRUD operations
│   ├── theme/
│   │   ├── app_theme.dart             # Wunderlist-warm theme definition
│   │   └── colors.dart                # Warm color palette constants
│   ├── routing/
│   │   └── app_router.dart            # go_router with StatefulShellRoute
│   └── providers/
│       └── database_provider.dart     # Riverpod provider for database instance
│
├── features/
│   ├── tasks/
│   │   ├── domain/
│   │   │   ├── task_model.dart        # Freezed Task domain model
│   │   │   └── subtask_model.dart     # Freezed Subtask domain model
│   │   ├── data/
│   │   │   └── task_repository.dart   # Task data access via DAOs
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── task_list_provider.dart   # @riverpod for task list
│   │       │   └── task_detail_provider.dart # @riverpod for task editing
│   │       ├── pages/
│   │       │   └── task_list_page.dart       # Task list view
│   │       └── widgets/
│   │           ├── task_row.dart             # Single task row
│   │           ├── task_detail_panel.dart    # Right-side detail panel
│   │           ├── inline_add_task.dart      # Quick add row
│   │           ├── subtask_list.dart         # Inline subtask list
│   │           └── notes_editor.dart         # flutter_quill editor wrapper
│   │
│   └── shell/
│       └── presentation/
│           ├── pages/
│           │   └── shell_page.dart          # Sidebar + content layout
│           └── widgets/
│               ├── sidebar.dart             # GTD section sidebar
│               ├── sidebar_item.dart        # Individual nav item with count badge
│               └── sidebar_group.dart       # Header-grouped section
│
test/
├── core/
│   └── database/
│       ├── tasks_table_test.dart      # Schema validation
│       └── task_dao_test.dart         # DAO CRUD tests
├── features/
│   └── tasks/
│       ├── data/
│       │   └── task_repository_test.dart
│       └── presentation/
│           └── providers/
│               └── task_list_provider_test.dart
└── integration/
    └── task_crud_test.dart            # End-to-end CRUD
```

### Pattern 1: CRDT-Ready Table Definition with Drift

**What:** Every synced table uses the `CrdtColumns` mixin from Jei-sKappa/drift_crdt, which adds `isDeleted`, `hlc`, `nodeId`, `modified` columns automatically. UUIDs for primary keys (not auto-increment).

**When to use:** Every table that will eventually be synced between devices.

**Example:**
```dart
// Source: https://github.com/Jei-sKappa/drift_crdt (verified)
import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';

class Tasks extends Table with CrdtColumns {
  TextColumn get id => text()();               // UUIDv7
  TextColumn get title => text().withLength(min: 1, max: 500)();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get notesFormat => text().withDefault(const Constant('markdown'))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get deferDate => dateTime().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Subtasks extends Table with CrdtColumns {
  TextColumn get id => text()();               // UUIDv7
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get title => text().withLength(min: 1, max: 500)();
  DateTimeColumn get dueDate => dateTime().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
```

**CRDT columns added by the mixin automatically:**
- `isDeleted` (bool) — tombstone flag for logical deletes
- `hlc` (text) — write Hybrid Logical Clock timestamp
- `nodeId` (text) — device/node ID extracted from HLC
- `modified` (text) — last write HLC timestamp

**Confidence:** HIGH for schema pattern, MEDIUM for Jei-sKappa/drift_crdt stability (0 stars, MIT, but simple code)

### Pattern 2: Database Initialization with Background Isolate + WAL

**What:** Initialize Drift with `NativeDatabase.createInBackground` to run all SQLite operations on a background isolate, preventing UI jank. Enable WAL mode for concurrent reads/writes. Separate database files.

**Example:**
```dart
// Source: Drift docs (verified via Context7 /simolus3/drift)
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

LazyDatabase _openTasksDb() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final dbDir = Directory(p.join(dir.path, 'databases'));
    await dbDir.create(recursive: true);
    final file = File(p.join(dbDir.path, 'tasks.db'));

    return NativeDatabase.createInBackground(
      file,
      logStatements: false,  // true for debug
      // Use 4 read isolates for parallel reads (WAL must be enabled)
      readPool: 4,
    );
  });
}

// Separate settings database
LazyDatabase _openSettingsDb() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, 'databases', 'settings.db'));
    return NativeDatabase.createInBackground(file);
  });
}
```

**Confidence:** HIGH — Drift docs explicitly recommend this pattern; `createInBackground` and `readPool` verified in Context7.

### Pattern 3: Riverpod AsyncNotifier for Task CRUD

**What:** Use `@riverpod` code generation with `AsyncNotifier` for managing task state. Drift's `watch()` streams integrate naturally.

**Example:**
```dart
// Source: Riverpod docs (verified via Context7 /rrousselgit/riverpod)
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'task_list_provider.g.dart';

@riverpod
class TaskList extends _$TaskList {
  @override
  Future<List<TaskModel>> build() async {
    final repo = ref.watch(taskRepositoryProvider);
    // Drift watch() returns a Stream; Riverpod handles it
    return repo.watchAllTasks().first;
  }

  Future<void> addTask(String title) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.createTask(title: title);
    if (!ref.mounted) return;
    ref.invalidateSelf();  // Re-fetch list
  }

  Future<void> updateTask(TaskModel task) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.updateTask(task);
    if (!ref.mounted) return;
    ref.invalidateSelf();
  }

  Future<void> deleteTask(String taskId) async {
    final repo = ref.read(taskRepositoryProvider);
    await repo.deleteTask(taskId);  // Soft-delete via CRDT
    if (!ref.mounted) return;
    ref.invalidateSelf();
  }
}

// Stream-based alternative for reactive updates
@riverpod
Stream<List<TaskModel>> taskStream(Ref ref) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchAllTasks();
}
```

**Confidence:** HIGH — `AsyncNotifier` and `@riverpod` patterns verified in Context7 with extensive examples.

### Pattern 4: Navigation Shell with go_router StatefulShellRoute

**What:** Use `StatefulShellRoute.indexedStack` for the sidebar navigation shell. Each GTD section (Inbox, Today, Upcoming, etc.) is a `StatefulShellBranch` with independent navigation state.

**Example:**
```dart
// Source: go_router docs (verified via Context7 /websites/pub_dev_packages_go_router)
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/inbox',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ShellPage(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/inbox', builder: (_, __) => const TaskListPage(filter: 'inbox')),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/today', builder: (_, __) => const TaskListPage(filter: 'today')),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/upcoming', builder: (_, __) => const TaskListPage(filter: 'upcoming')),
        ]),
        // Additional branches for Anytime, Someday, Logbook...
      ],
    ),
  ],
);
```

**Shell layout (sidebar + content):**
```dart
// Source: Flutter official docs (verified via Context7 /websites/flutter_dev)
class ShellPage extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ShellPage({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sidebar (collapsible)
        SizedBox(
          width: _isCollapsed ? 64 : 260,
          child: Sidebar(
            selectedIndex: navigationShell.currentIndex,
            onItemSelected: (index) => navigationShell.goBranch(index),
          ),
        ),
        // Divider
        Container(width: 1, color: Theme.of(context).dividerColor),
        // Content area
        Expanded(child: navigationShell),
      ],
    );
  }
}
```

**Confidence:** HIGH — `StatefulShellRoute.indexedStack` and sidebar patterns verified in Context7 and multiple community sources.

### Pattern 5: Markdown Notes with flutter_quill + markdown_quill

**What:** Use flutter_quill for WYSIWYG rich-text editing with a formatting toolbar. Store the content as markdown using markdown_quill for bidirectional conversion. Display read-only notes with flutter_markdown_plus.

**Example:**
```dart
// Source: flutter_quill docs (verified via Context7 /singerdmx/flutter-quill)
//         markdown_quill docs (verified via pub.dev)
import 'package:flutter_quill/flutter_quill.dart';
import 'package:markdown_quill/markdown_quill.dart';
import 'package:markdown/markdown.dart' as md;

// Load markdown from database into Quill editor
final mdDocument = md.Document(encodeHtml: false);
final mdToDelta = MarkdownToDelta(markdownDocument: mdDocument);
final delta = mdToDelta.convert(task.notes);
final controller = QuillController(
  document: Document.fromDelta(delta),
  selection: const TextSelection.collapsed(offset: 0),
);

// Save: convert Quill Delta back to markdown
final deltaToMd = DeltaToMarkdown();
final markdownString = deltaToMd.convert(controller.document.toDelta());
// Store markdownString in database

// Editor widget with toolbar
Column(
  children: [
    QuillSimpleToolbar(
      controller: controller,
      config: QuillSimpleToolbarConfig(
        multiRowsDisplay: false,
        showAlignmentButtons: false,
        showFontFamily: false,
        showFontSize: false,
        // Keep minimal: bold, italic, underline, bullet list, numbered list, link, header
      ),
    ),
    Expanded(
      child: QuillEditor(
        controller: controller,
        focusNode: FocusNode(),
        scrollController: ScrollController(),
        config: QuillEditorConfig(
          placeholder: 'Add notes...',
          padding: const EdgeInsets.all(16),
        ),
      ),
    ),
  ],
);
```

**Confidence:** HIGH for flutter_quill (2K+ likes, desktop support verified), MEDIUM for markdown_quill conversion fidelity (40 likes, some edge cases with complex markdown).

### Anti-Patterns to Avoid

- **Auto-increment integer IDs:** CRDTs require globally unique IDs. Use UUIDv7 (time-ordered) for all entity primary keys. Auto-increment will create ID collisions between devices.
- **Hard-deleting rows:** CRDT requires soft-delete (tombstone). Use `isDeleted` flag. The `CrdtColumns` mixin handles this. Never use `DELETE FROM` — always `UPDATE SET isDeleted = true`.
- **Single SQLite file for everything:** Separate `tasks.db` (core data, frequently synced) and `settings.db` (preferences, rarely changes) from day one. Vectors.db and ai_memory.db come in later phases.
- **Database access on main isolate:** Always use `NativeDatabase.createInBackground`. Direct `NativeDatabase(file)` will block the UI thread during I/O.
- **Business logic in widgets:** GTD stage transitions, task validation, overdue calculation — all belong in the domain/repository layer, not in `onPressed` callbacks.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| CRDT columns/metadata | Manual HLC column management | Jei-sKappa/drift_crdt `CrdtColumns` mixin | HLC generation, conflict resolution, tombstoning, changeset export/import are all handled. Manual implementation misses edge cases |
| Rich text editing | Custom TextField with formatting | flutter_quill | Selection handling, toolbar state, undo/redo, cursor management across formatted text is extremely complex |
| Markdown-to-Delta conversion | Custom parser | markdown_quill | Bidirectional conversion with edge case handling for nested lists, code blocks, links |
| Navigation state preservation | Manual IndexedStack management | go_router `StatefulShellRoute.indexedStack` | State preservation across tabs, deep linking, URL sync are all built-in |
| SQLite background isolation | Manual Dart isolate + SendPort | `NativeDatabase.createInBackground` | Drift handles isolate lifecycle, message passing, and serialization automatically |
| Immutable data classes | Manual `==`, `hashCode`, `copyWith` | Freezed | Generates all boilerplate; sealed unions for pattern matching; JSON serialization |
| UUID generation | `DateTime.now().toString()` or `Random` | `uuid` package (v4 or v7) | UUIDv7 is time-ordered (good for database indexing) and globally unique |

**Key insight:** The Dart/Flutter ecosystem has mature solutions for every foundational problem in this phase. Hand-rolling any of these creates subtle bugs that surface during sync (Phase 4) and are extremely expensive to fix retroactively.

## Common Pitfalls

### Pitfall 1: Forgetting CRDT Columns on a Table
**What goes wrong:** A table is created without `CrdtColumns` mixin. Later in Phase 4, sync requires HLC metadata on every row. Retrofitting requires a migration that adds columns AND backfills HLC values for existing rows — effectively a schema rewrite.
**Why it happens:** Premature optimization ("we'll add CRDT later") or forgetting to apply the mixin to a new table.
**How to avoid:** Every table that stores user data MUST use the `CrdtColumns` mixin from day one. Create a code review checklist item. Only truly local tables (e.g., UI state cache) can skip it.
**Warning signs:** A `Table` class without `with CrdtColumns` in any file under `tables/`.

### Pitfall 2: Using Auto-Increment IDs Instead of UUIDs
**What goes wrong:** Two devices both create task ID=42. When syncing, one task silently overwrites the other.
**Why it happens:** Auto-increment is the default in most ORM tutorials and examples.
**How to avoid:** Use `TextColumn get id => text()()` with UUIDv7 values generated by the `uuid` package. Never use `IntColumn get id => integer().autoIncrement()()` for synced entities.
**Warning signs:** `autoIncrement()` in any table definition.

### Pitfall 3: SQLite on Main Isolate Causes UI Jank
**What goes wrong:** Database queries block the UI thread. Frame drops during list scrolling, delayed button responses. Especially noticeable with WAL checkpoints or larger datasets.
**Why it happens:** Using `NativeDatabase(file)` directly instead of `NativeDatabase.createInBackground(file)`.
**How to avoid:** Always use `createInBackground`. Add `readPool: 4` for parallel read isolates when WAL is enabled.
**Warning signs:** Dropped frames visible in Flutter DevTools performance tab during database operations.

### Pitfall 4: Flutter Linux Desktop Instability
**What goes wrong:** App crashes on startup, blank windows, segfaults in libflutter_linux_gtk.so, especially on non-Ubuntu distros or Wayland.
**Why it happens:** Flutter Linux desktop is the least mature platform. Impeller is NOT default on Linux (Skia is still used). GPU driver and display server fragmentation.
**How to avoid:** Smoke-test on at least 3 Linux distros (Ubuntu LTS, Fedora, Arch) with both X11 and Wayland from the first build. Pin Flutter SDK version; don't chase latest.
**Warning signs:** Crash reports from Linux users, "blank screen on launch" reports, segfaults in crash logs.

### Pitfall 5: Markdown Round-Trip Fidelity Loss
**What goes wrong:** User formats notes in the WYSIWYG editor. The markdown_quill conversion loses formatting (e.g., nested lists, code blocks with language hints, complex link structures). User sees different output than what they typed.
**Why it happens:** Quill Delta and Markdown are not isomorphic formats. Some Delta features don't map cleanly to markdown and vice versa.
**How to avoid:** Limit the toolbar to formatting that converts cleanly: bold, italic, headers (H1-H3), bullet lists, numbered lists, links, inline code, code blocks. Avoid: images, videos, tables, colored text. Test the round-trip for every formatting option you expose. Consider storing BOTH the Delta JSON and the markdown, using Delta as source of truth and markdown as the indexed/searchable/exportable form.
**Warning signs:** User's notes look different after saving and reloading. Formatting appears to "disappear."

### Pitfall 6: Tight Coupling Between Navigation and Data
**What goes wrong:** Sidebar selection directly triggers database queries. Changing the navigation structure requires rewriting data access code.
**Why it happens:** Mixing navigation state with data state — the sidebar `onTap` callback directly calls a DAO.
**How to avoid:** Sidebar only changes the route (via `navigationShell.goBranch`). Route changes cause different pages to mount. Pages use Riverpod providers that are specific to their filter. Clean separation: navigation → routing → page → provider → repository → DAO.
**Warning signs:** Database imports in widget files. `ref.read(daoProvider)` in `onPressed` callbacks.

## Code Examples

### Database Class Definition
```dart
// Source: Drift docs (verified via Context7)
import 'package:drift/drift.dart';
import 'tables/tasks_table.dart';
import 'tables/subtasks_table.dart';
import 'daos/task_dao.dart';
import 'daos/subtask_dao.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Tasks, Subtasks],
  daos: [TaskDao, SubtaskDao],
)
class TasksDatabase extends _$TasksDatabase {
  TasksDatabase(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        // Future migrations go here
      },
    );
  }
}
```

### DAO with CRDT-Aware Reads
```dart
// Source: Jei-sKappa/drift_crdt README (verified)
import 'package:drift/drift.dart';
import 'package:drift_crdt/drift_crdt.dart';

// Using DriftCrdt wrapper for CRDT-aware operations
class TaskRepository {
  final DriftCrdt<TasksDatabase> crdt;

  TaskRepository(this.crdt);

  // Watch all non-deleted tasks (tombstones filtered automatically)
  Stream<List<Task>> watchAllTasks() {
    return crdt.watch(crdt.db.tasks);
  }

  // Watch tasks with custom filter
  Stream<List<Task>> watchInboxTasks() {
    return crdt.watch(
      crdt.db.tasks,
      where: (t) => [
        t.isCompleted.equals(false),
        // Defer date filtering: show only if null or past
      ],
    );
  }

  // Create task with CRDT metadata auto-filled
  Future<void> createTask({required String title, String? notes}) async {
    final id = Uuid().v7();
    await crdt.write((w) async {
      await w.insert(
        crdt.db.tasks,
        TasksCompanion(
          id: Value(id),
          title: Value(title),
          notes: Value(notes ?? ''),
        ),
      );
    });
  }

  // Soft-delete (CRDT tombstone)
  Future<void> deleteTask(String taskId) async {
    await crdt.write((w) async {
      await w.delete(
        crdt.db.tasks,
        where: (t) => [t.id.equals(taskId)],
      );
    });
  }
}
```

### Task Row Widget with Overdue Styling
```dart
// Pattern from CONTEXT.md decisions
class TaskRow extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final ValueChanged<bool?> onCompleted;

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now()) &&
        !task.isCompleted;

    return ListTile(
      leading: Checkbox(
        value: task.isCompleted,
        onChanged: onCompleted,
      ),
      title: Text(task.title),
      subtitle: task.notes.isNotEmpty
          ? Text(task.notes, maxLines: 1, overflow: TextOverflow.ellipsis)
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (task.subtaskCount > 0)
            Text(
              '${task.subtaskCompleted}/${task.subtaskCount}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (task.dueDate != null) ...[
            const SizedBox(width: 8),
            Text(
              _formatDueDate(task.dueDate!),
              style: TextStyle(
                color: isOverdue
                    ? const Color(0xFFE57373) // Warm coral for overdue
                    : Theme.of(context).textTheme.bodySmall?.color,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
    );
  }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `StateNotifierProvider` | `AsyncNotifierProvider` with `@riverpod` codegen | Riverpod 3.0 (2025) | Cleaner async state handling, less boilerplate, automatic code generation |
| Manual Navigator 2.0 | `go_router` with `StatefulShellRoute` | go_router 7.0+ (2023) → 14.x (2025) | Built-in state preservation for sidebar/tab navigation |
| `NativeDatabase(file)` | `NativeDatabase.createInBackground(file, readPool: 4)` | Drift 2.x (2024) | Eliminates UI jank from SQLite I/O; parallel read isolates |
| `flutter_markdown` (official) | `flutter_markdown_plus` (fork) | 2025 | Continued maintenance after original package archived; emoji support, bug fixes |
| Direct SQLite via `sqflite` | `Drift` ORM with type-safe queries | Drift became dominant 2023-2024 | Reactive streams, migrations, code generation, isolate support |

**Deprecated/outdated:**
- `StateNotifier`: Replaced by `Notifier`/`AsyncNotifier` in Riverpod 3.x. Migration path documented.
- `sqflite`: Older SQLite package. Drift wraps SQLite with much better DX. No reason to use directly.
- `Provider` (original): Predecessor to Riverpod. Official migration path exists.
- `flutter_markdown` (official): Unmaintained since 2024. Use `flutter_markdown_plus` (active fork).

## Open Questions

1. **Jei-sKappa/drift_crdt stability**
   - What we know: 0 stars, 1 contributor, MIT license, clean code, good test coverage, published Aug 2025
   - What's unclear: Long-term maintenance, edge cases in merge logic with complex schemas, performance with thousands of rows
   - Recommendation: Use it for Phase 1 (column mixin is simple and inspectable). If issues arise, fallback to manual HLC columns — the mixin's code is straightforward enough to inline. Evaluate again before Phase 4 (sync).

2. **flutter_quill + markdown_quill round-trip fidelity**
   - What we know: markdown_quill handles basic formatting (bold, italic, lists, headers, links, code). 40 pub likes, 9.6K monthly downloads.
   - What's unclear: Edge cases with complex nested lists, code blocks with language specifiers, task list checkboxes in markdown
   - Recommendation: Limit toolbar to well-tested formatting options. Store Delta JSON as the authoritative format, generate markdown as a secondary representation for search/export. Test every formatting option during Phase 1 development.

3. **Dual storage for notes (Delta + Markdown)**
   - What we know: Delta JSON is richer than markdown. Markdown is human-readable and searchable. Converting on every save could lose information.
   - What's unclear: Performance overhead of storing both. Whether Delta-only is sufficient for Phase 1 and markdown can be generated on-demand later.
   - Recommendation: Store notes as markdown (the `notes` column). Store the Delta JSON separately in a `notesDelta` column only if round-trip tests show unacceptable loss. Start with markdown-only and add Delta if needed.

4. **Collapsible sidebar implementation**
   - What we know: Must collapse to icon-only rail. NavigationRail is built for this but doesn't support grouped headers.
   - What's unclear: Whether to use NavigationRail (handles collapse natively but limited customization) or custom sidebar widget (full control but more work).
   - Recommendation: Build custom sidebar widget. NavigationRail doesn't support grouped headers (top group, Projects, Areas) which is a locked decision. A custom `AnimatedContainer`-based sidebar with icon-only mode is straightforward.

## Sources

### Primary (HIGH confidence)
- `/simolus3/drift` via Context7 — Table definitions, migrations, NativeDatabase.createInBackground, DAOs, WAL mode, read pools (989 snippets)
- `/rrousselgit/riverpod` via Context7 — AsyncNotifier, @riverpod codegen, Mutation pattern, provider patterns (375 snippets)
- `/websites/flutter_dev` via Context7 — Desktop layout patterns, LayoutBuilder, sidebar, adaptive layout (7505 snippets)
- `/websites/pub_dev_packages_go_router` via Context7 — StatefulShellRoute, ShellRoute, nested navigation (3972 snippets)
- `/singerdmx/flutter-quill` via Context7 — QuillEditor setup, toolbar config, Delta format, document loading (314 snippets)
- `/foresightmobile/flutter_markdown_plus` via Context7 — Markdown rendering, styling, custom builders (93 snippets)
- https://github.com/Jei-sKappa/drift_crdt — CrdtColumns mixin, DriftCrdt wrapper, read/write helpers, changeset sync (verified via WebFetch)

### Secondary (MEDIUM confidence)
- https://pub.dev/packages/markdown_quill — Bidirectional Delta-to-markdown conversion (40 likes, 9.6K downloads/month)
- https://pub.dev/packages/drift_crdt — cachapa version 2.2.x, pubspec override warning (15 likes)
- https://geekyants.com/en-us/blog/advanced-navigation-in-flutter-web-a-deep-dive-with-go-router — StatefulShellRoute patterns
- https://github.com/lollipopkit/flutter_server_box/issues/1002 — Desktop shell navigation pattern reference

### Tertiary (LOW confidence)
- https://pub.dev/packages/appflowy_editor — Alternative editor (499 likes, block-based, more complex)
- https://teachmeidea.com/flutter-desktop-apps-building-and-distributing-windows-macos-linux/ — Desktop scaffolding guide (Dec 2025)

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — All core libraries are well-established, documented in Context7, and have clear patterns
- Architecture: HIGH — Feature-first structure, Clean Architecture with Riverpod, go_router shell routing are all consensus patterns
- CRDT schema: MEDIUM — Jei-sKappa/drift_crdt is the right approach but the package is very new. Fallback path (manual columns) is well-understood
- Markdown editing: MEDIUM — flutter_quill is mature but markdown_quill conversion fidelity needs validation during development
- Pitfalls: HIGH — Linux instability, CRDT retrofit cost, main-isolate SQLite are all well-documented

**Research date:** 2026-03-06
**Valid until:** 2026-04-06 (30 days — stable domain, unlikely to change)
