# Architecture Research

**Domain:** GTD Desktop Task Manager with AI Integration
**Researched:** 2026-03-06
**Confidence:** HIGH (core Flutter patterns), MEDIUM (AI/vector/sync integration)

<architecture_compact>
Feature-first Clean Architecture with Riverpod state management on SQLite+Drift persistence. GTD pipeline modeled as a finite state machine with typed states/transitions. AI integration via MCP Dart SDK (mcp_dart) as both client (calling external LLM tools) and server (exposing task data to AI agents). Vector search via sqlite-vector extension loaded into the same SQLite database. Sync via CRDT-aware file-per-device pattern over iCloud/Syncthing using sqlite-sync extension OR custom operation log. LangChain.dart for LLM abstraction across providers. No graph DB needed — Drift's relational model handles task relationships via junction tables.
</architecture_compact>

## Standard Architecture

### System Overview

```
+------------------------------------------------------------------+
|                        FLUTTER DESKTOP APP                        |
|                                                                   |
|  +---------------------------+  +------------------------------+  |
|  |    PRESENTATION LAYER     |  |       AI SERVICE LAYER       |  |
|  |                           |  |                              |  |
|  |  Views (Widgets)          |  |  MCP Client -----> LLM APIs  |  |
|  |    |                      |  |    (OpenAI/Anthropic/Ollama)  |  |
|  |  ViewModels/Notifiers     |  |                              |  |
|  |    (Riverpod providers)   |  |  LangChain.dart              |  |
|  |                           |  |    (embedding, RAG, chains)  |  |
|  +-------------|-------------+  |                              |  |
|                |                |  MCP Server                   |  |
|                v                |    (expose task tools to AI)  |  |
|  +---------------------------+  +-------------|----------------+  |
|  |      DOMAIN LAYER         |                |                   |
|  |                           |                |                   |
|  |  Entities (Task, Project, |                |                   |
|  |    Context, GTDItem)      |<---------------+                   |
|  |                           |                                    |
|  |  Use Cases                |                                    |
|  |    CaptureTask            |                                    |
|  |    ClarifyTask            |                                    |
|  |    OrganizeTask           |                                    |
|  |    GetNextActions         |                                    |
|  |    BreakdownProject       |                                    |
|  |                           |                                    |
|  |  Repository Interfaces    |                                    |
|  +-------------|-------------+                                    |
|                |                                                  |
|                v                                                  |
|  +------------------------------------------------------------+  |
|  |              DATA LAYER                                     |  |
|  |                                                             |  |
|  |  +------------------+  +------------------+  +-----------+  |  |
|  |  | TaskRepository   |  | VectorRepository |  | SyncEngine|  |  |
|  |  | (Drift/SQLite)   |  | (sqlite-vector)  |  | (CRDT)    |  |  |
|  |  +--------|--------+  +--------|--------+  +----|------+  |  |
|  |           |                     |               |          |  |
|  |           v                     v               v          |  |
|  |  +--------------------------------------------------+     |  |
|  |  |           SQLite DATABASE (single file)           |     |  |
|  |  |                                                    |     |  |
|  |  |  tasks | projects | contexts | tags | ops_log     |     |  |
|  |  |  embeddings (vector BLOB columns)                 |     |  |
|  |  |  sync_metadata | conflict_log                     |     |  |
|  |  +--------------------------------------------------+     |  |
|  +------------------------------------------------------------+  |
|                          |                                        |
+--------------------------|----------------------------------------+
                           |
              +------------|-------------+
              |     FILE SYSTEM SYNC     |
              |                          |
              |  iCloud Drive (macOS)    |
              |  Syncthing (Linux)       |
              |  Self-hosted storage     |
              +--------------------------+
```

### Component Responsibilities

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| **Views (Widgets)** | Render UI, handle user gestures, display task lists | ViewModels only |
| **ViewModels (Riverpod Notifiers)** | Hold UI state, transform domain data for display, coordinate use cases | Use Cases, Views |
| **Use Cases** | Single business operations (CaptureTask, ClarifyTask, etc.) | Repository interfaces |
| **Entities** | Pure domain objects: Task, Project, Context, GTDStage | Nothing (innermost layer) |
| **Repository Implementations** | Data access via Drift, vector queries, sync ops | SQLite DB, file system |
| **MCP Client** | Connect to LLM providers, call AI tools | External LLM APIs |
| **MCP Server** | Expose task/project data as tools for AI agents | Domain layer |
| **Sync Engine** | Track changes, merge CRDT ops, handle conflict resolution | SQLite DB, file system |
| **Vector Service** | Generate embeddings, similarity search, dedup detection | sqlite-vector, LLM embeddings API |

## Recommended Project Structure

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # MaterialApp, routing, theme
├── bootstrap.dart                     # Dependency initialization
│
├── core/                              # Shared infrastructure
│   ├── database/
│   │   ├── app_database.dart          # Drift database definition
│   │   ├── app_database.g.dart        # Generated
│   │   ├── tables/                    # Drift table definitions
│   │   │   ├── tasks_table.dart
│   │   │   ├── projects_table.dart
│   │   │   ├── contexts_table.dart
│   │   │   ├── tags_table.dart
│   │   │   └── embeddings_table.dart
│   │   └── daos/                      # Data access objects
│   │       ├── task_dao.dart
│   │       └── project_dao.dart
│   ├── sync/
│   │   ├── sync_engine.dart           # CRDT sync coordinator
│   │   ├── change_tracker.dart        # Operation log writer
│   │   ├── merge_strategy.dart        # Conflict resolution
│   │   └── file_sync_adapter.dart     # iCloud/Syncthing interface
│   ├── ai/
│   │   ├── mcp_client_service.dart    # MCP client for LLM calls
│   │   ├── mcp_server_service.dart    # MCP server exposing task tools
│   │   ├── llm_provider.dart          # Abstract LLM interface
│   │   ├── providers/
│   │   │   ├── openai_provider.dart
│   │   │   ├── anthropic_provider.dart
│   │   │   └── ollama_provider.dart
│   │   └── embedding_service.dart     # Generate embeddings
│   ├── vector/
│   │   ├── vector_service.dart        # sqlite-vector queries
│   │   └── similarity_search.dart     # Semantic search abstraction
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── colors.dart
│   │   └── typography.dart
│   ├── routing/
│   │   └── app_router.dart            # go_router configuration
│   ├── constants/
│   │   └── gtd_constants.dart
│   └── utils/
│       ├── uuid_generator.dart
│       └── date_utils.dart
│
├── features/                          # Feature-first organization
│   ├── inbox/                         # GTD Capture stage
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── inbox_item.dart
│   │   │   ├── repositories/
│   │   │   │   └── inbox_repository.dart    # Interface
│   │   │   └── use_cases/
│   │   │       ├── capture_item.dart
│   │   │       └── smart_capture.dart       # AI-powered capture
│   │   ├── data/
│   │   │   └── inbox_repository_impl.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── inbox_providers.dart     # Riverpod providers
│   │       ├── pages/
│   │       │   └── inbox_page.dart
│   │       └── widgets/
│   │           ├── quick_capture_bar.dart
│   │           └── inbox_item_tile.dart
│   │
│   ├── clarify/                       # GTD Clarify stage
│   │   ├── domain/
│   │   │   └── use_cases/
│   │   │       ├── clarify_item.dart        # Is it actionable?
│   │   │       ├── create_project.dart      # Multi-step → project
│   │   │       └── ai_clarify.dart          # AI suggests clarification
│   │   ├── data/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── pages/
│   │       │   └── clarify_page.dart        # Guided clarification flow
│   │       └── widgets/
│   │           └── clarify_wizard.dart
│   │
│   ├── organize/                      # GTD Organize stage
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── task.dart
│   │   │   │   ├── project.dart
│   │   │   │   ├── gtd_context.dart
│   │   │   │   └── eisenhower_priority.dart
│   │   │   ├── repositories/
│   │   │   └── use_cases/
│   │   │       ├── assign_context.dart
│   │   │       ├── set_priority.dart
│   │   │       └── organize_task.dart
│   │   ├── data/
│   │   └── presentation/
│   │
│   ├── engage/                        # GTD Engage stage
│   │   ├── domain/
│   │   │   └── use_cases/
│   │   │       ├── get_next_actions.dart    # Context+Eisenhower filter
│   │   │       └── complete_task.dart
│   │   ├── data/
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── today_page.dart
│   │       │   └── context_view_page.dart
│   │       └── widgets/
│   │           ├── task_list.dart
│   │           └── eisenhower_matrix_view.dart
│   │
│   ├── projects/                      # Project management
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   └── use_cases/
│   │   │       ├── ai_breakdown_project.dart
│   │   │       └── manage_dependencies.dart
│   │   ├── data/
│   │   └── presentation/
│   │
│   ├── search/                        # Semantic + keyword search
│   │   ├── domain/
│   │   │   └── use_cases/
│   │   │       ├── semantic_search.dart
│   │   │       └── detect_duplicates.dart
│   │   ├── data/
│   │   └── presentation/
│   │
│   └── settings/                      # App configuration
│       ├── domain/
│       ├── data/
│       └── presentation/
│           └── pages/
│               ├── settings_page.dart
│               ├── ai_settings_page.dart    # API keys, model selection
│               └── sync_settings_page.dart
│
test/
├── features/
│   ├── inbox/
│   │   ├── domain/
│   │   │   └── use_cases/
│   │   │       └── capture_item_test.dart
│   │   └── presentation/
│   │       └── providers/
│   │           └── inbox_providers_test.dart
│   └── ...
├── core/
│   ├── database/
│   ├── sync/
│   └── ai/
└── integration/
    └── gtd_pipeline_test.dart
```

**Rationale:** Feature-first (inbox, clarify, organize, engage) because each GTD stage has distinct UI, business logic, and user flows. Core infrastructure (database, sync, AI) is shared across features. This aligns with both Flutter's official MVVM guidance and Clean Architecture principles.

**Confidence:** HIGH — Feature-first is the consensus recommendation for medium-to-large Flutter apps per Flutter official docs, Andrea Bizzotto (codewithandrea.com), and community consensus on r/FlutterDev.

## Architectural Patterns

### Pattern 1: GTD Pipeline as Finite State Machine

**What:** Model each task's lifecycle as explicit state transitions through GTD stages. Each stage has distinct valid transitions and behaviors.

**Why:** GTD's pipeline (Capture → Clarify → Organize → Engage) maps directly to a state machine. This prevents invalid states (e.g., an unclassified task appearing in "next actions") and makes the pipeline logic testable independently of UI.

**Confidence:** HIGH — FSM pattern is a well-established approach for workflow modeling.

```dart
/// GTD stages as typed states
enum GTDStage {
  inbox,        // Captured but not processed
  clarified,    // Processed: actionable or not
  organized,    // Has context, project assignment, priority
  active,       // Available for engagement
  waitingFor,   // Delegated, awaiting response
  someday,      // Not actionable now
  reference,    // Not actionable, reference material
  completed,
  deleted,
}

/// Valid transitions enforced at domain level
class GTDStateMachine {
  static const Map<GTDStage, Set<GTDStage>> _validTransitions = {
    GTDStage.inbox: {GTDStage.clarified, GTDStage.deleted},
    GTDStage.clarified: {
      GTDStage.organized,   // Actionable → assign context/project
      GTDStage.someday,     // Not now
      GTDStage.reference,   // Not actionable, keep for reference
      GTDStage.deleted,     // Trash
    },
    GTDStage.organized: {GTDStage.active, GTDStage.waitingFor},
    GTDStage.active: {
      GTDStage.completed,
      GTDStage.waitingFor,
      GTDStage.someday,
      GTDStage.inbox,       // Re-capture for re-processing
    },
    GTDStage.waitingFor: {GTDStage.active, GTDStage.completed},
    GTDStage.someday: {GTDStage.inbox, GTDStage.deleted},
    GTDStage.reference: {GTDStage.deleted},
  };

  static bool canTransition(GTDStage from, GTDStage to) {
    return _validTransitions[from]?.contains(to) ?? false;
  }

  static void transition(Task task, GTDStage newStage) {
    if (!canTransition(task.stage, newStage)) {
      throw InvalidTransitionException(task.stage, newStage);
    }
    task.stage = newStage;
    task.stageChangedAt = DateTime.now();
  }
}
```

### Pattern 2: Riverpod for State Management (over BLoC)

**What:** Use Riverpod 3.x with `AsyncNotifierProvider` for all app state management, combined with Drift's reactive streams for database-backed state.

**Why Riverpod over BLoC:**
- **Less boilerplate:** BLoC requires event classes, state classes, and bloc classes for every feature. Riverpod's `Notifier` pattern is more concise.
- **Better dependency injection:** Riverpod's `ref.watch` / `ref.read` provides compile-time safe DI without service locators. BLoC requires `BlocProvider` in the widget tree.
- **Widget-tree independent:** Riverpod providers live outside the widget tree, better for desktop apps where widget trees restructure frequently.
- **Modern consensus:** Community sentiment in 2025-2026 trends toward Riverpod for new projects; BLoC remains strong for enterprise teams preferring strict structure.
- **Flutter official docs now recommend MVVM with ChangeNotifier/ViewModels** — Riverpod's Notifier pattern aligns more naturally with this than BLoC's event-driven pattern.

**Confidence:** MEDIUM-HIGH — Both are viable; Riverpod chosen for better DX in a smaller team building a new app. BLoC would be acceptable if the team prefers its structure.

```dart
// Riverpod provider for next actions (GTD Engage stage)
@riverpod
class NextActions extends _$NextActions {
  @override
  Future<List<Task>> build({required String contextId}) async {
    final taskRepo = ref.watch(taskRepositoryProvider);
    // Watch reactive stream from Drift
    return taskRepo.watchTasksByContextAndPriority(
      contextId: contextId,
      stage: GTDStage.active,
    );
  }

  Future<void> completeTask(String taskId) async {
    final taskRepo = ref.read(taskRepositoryProvider);
    await taskRepo.transitionStage(taskId, GTDStage.completed);
    // Riverpod auto-invalidates — UI rebuilds
  }
}

// Drift DAO providing reactive streams
@DriftAccessor(tables: [Tasks, Contexts])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(AppDatabase db) : super(db);

  Stream<List<Task>> watchTasksByContextAndPriority({
    required String contextId,
    required GTDStage stage,
  }) {
    final query = select(tasks)
      ..where((t) => t.contextId.equals(contextId))
      ..where((t) => t.stage.equals(stage.name))
      ..orderBy([
        // Eisenhower: urgent+important first
        (t) => OrderingTerm.asc(t.eisenhowerQuadrant),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch();
  }
}
```

### Pattern 3: Clean Architecture Dependency Rule

**What:** Three layers with strict dependency direction: Presentation → Domain → Data. Domain layer has zero dependencies on Flutter, Drift, or any framework.

**Why:** Keeps business logic (GTD rules, Eisenhower ranking) testable without Flutter test framework. Repository interfaces in domain, implementations in data.

**Confidence:** HIGH — Flutter official documentation explicitly recommends this separation (Views → ViewModels → Repositories → Services).

```dart
// Domain layer — pure Dart, no imports from Flutter/Drift
abstract class TaskRepository {
  Future<Task> captureToInbox(String rawText);
  Future<void> transitionStage(String taskId, GTDStage newStage);
  Stream<List<Task>> watchByContext(String contextId, GTDStage stage);
  Future<List<Task>> searchSemantic(String query, {int limit = 10});
}

// Data layer — implements with Drift
class DriftTaskRepository implements TaskRepository {
  final AppDatabase _db;
  final VectorService _vectorService;

  DriftTaskRepository(this._db, this._vectorService);

  @override
  Future<Task> captureToInbox(String rawText) async {
    final id = UuidGenerator.v7();
    final embedding = await _vectorService.generateEmbedding(rawText);
    // Insert task + embedding in transaction
    return _db.transaction(() async {
      await _db.taskDao.insertTask(/* ... */);
      await _vectorService.storeEmbedding(id, embedding);
      return /* constructed Task entity */;
    });
  }
}
```

### Pattern 4: MCP Dual-Role Architecture

**What:** The app acts as both an MCP Client (calling LLM tools) and an MCP Server (exposing task/project data as tools that AI agents can use).

**Why:** MCP Client lets the app call any LLM provider through a standardized protocol. MCP Server enables external AI tools (Claude Desktop, Cursor, etc.) to interact with the user's task data — enabling agent-driven workflows.

**Confidence:** HIGH — The `mcp_dart` package (v1.0+, 595 code snippets in Context7, high reputation) provides both client and server APIs for Dart/Flutter. Official Flutter docs reference MCP server integration.

```dart
// MCP Client: calling LLM for task breakdown
class AiTaskService {
  final McpClient _client;

  AiTaskService(this._client);

  Future<List<SubTask>> breakdownProject(String projectDescription) async {
    final result = await _client.callTool(
      CallToolRequest(
        name: 'task_breakdown',
        arguments: {
          'description': projectDescription,
          'methodology': 'gtd',
          'include_estimates': true,
        },
      ),
    );
    return _parseSubTasks(result);
  }
}

// MCP Server: exposing task tools to external AI agents
void setupMcpServer(McpServer server, TaskRepository taskRepo) {
  server.registerTool(
    'get_next_actions',
    description: 'Get next actions for a given GTD context',
    inputSchema: ToolInputSchema(
      properties: {
        'context': JsonSchema.string(),
        'limit': JsonSchema.number(),
      },
      required: ['context'],
    ),
    callback: (args, extra) async {
      final tasks = await taskRepo.getNextActions(
        context: args['context'] as String,
        limit: (args['limit'] as num?)?.toInt() ?? 5,
      );
      return CallToolResult.fromContent(
        content: [TextContent(text: jsonEncode(tasks))],
      );
    },
  );
}
```

### Pattern 5: SQLite as Unified Storage (Relational + Vector + Sync)

**What:** Single SQLite database file with three extensions loaded: Drift (ORM), sqlite-vector (vector search), and optionally sqlite-sync (CRDT sync). No separate graph DB.

**Why:**
- **Single file = simple sync.** One database file to sync via iCloud/Syncthing.
- **sqlite-vector** (by SQLite.ai, v0.9.92, 743 stars) provides vector search directly in SQLite with a Flutter package (`sqlite_vector` on pub.dev). Stores embeddings as BLOB columns in ordinary tables. No virtual tables needed. 30MB memory default.
- **Graph DB not needed.** Task relationships (dependencies, parent-child, project membership) are well-served by junction tables in relational SQLite. Graph DBs add complexity without proportional benefit for this domain.
- **Drift** provides reactive streams (`.watch()`) that integrate naturally with Riverpod.

**Confidence:** HIGH for SQLite+Drift, MEDIUM for sqlite-vector (newer but actively maintained, has Flutter package).

```dart
// Drift table with vector embedding column
class Tasks extends Table {
  TextColumn get id => text()();  // UUIDv7
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get stage => text()();  // GTDStage enum
  TextColumn get contextId => text().nullable()();
  IntColumn get eisenhowerQuadrant => integer().withDefault(const Constant(4))();
  TextColumn get projectId => text().nullable()();
  BlobColumn get embedding => blob().nullable()();  // Float32 vector
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get stageChangedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// Task relationships via junction tables (no graph DB needed)
class TaskDependencies extends Table {
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get dependsOnId => text().references(Tasks, #id)();

  @override
  Set<Column> get primaryKey => {taskId, dependsOnId};
}

// Vector search using sqlite-vector extension
class VectorService {
  final Database _db;  // Raw sqlite3 database

  Future<List<SimilarTask>> findSimilar(
    Float32List queryVector, {
    int limit = 10,
  }) async {
    // Initialize vector search if not done
    _db.execute(
      "SELECT vector_init('tasks', 'embedding', "
      "'type=FLOAT32,dimension=384')"
    );

    final results = _db.select(
      '''SELECT t.id, t.title, v.distance
         FROM tasks AS t
         JOIN vector_quantize_scan('tasks', 'embedding', ?, ?) AS v
         ON t.id = v.rowid
         WHERE t.stage != 'deleted' ''',
      [queryVector.buffer.asUint8List(), limit],
    );
    return results.map((r) => SimilarTask.fromRow(r)).toList();
  }
}
```

## Data Flow

### GTD Pipeline Flow

```
User Input
    │
    ▼
┌─────────────────────────────────────────────────┐
│  CAPTURE (Inbox)                                 │
│  - Quick text capture                            │
│  - AI Smart Capture (paste messy text → tasks)   │
│  - Generate embedding for semantic search        │
│  - Check for duplicates via vector similarity    │
│  - Stage: inbox                                  │
└──────────────────────┬──────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────┐
│  CLARIFY                                         │
│  - Is it actionable? → Yes/No                    │
│  - Single step or multi-step?                    │
│    - Single → Task                               │
│    - Multi → Project (AI can suggest breakdown)  │
│  - Not actionable → Reference / Someday / Trash  │
│  - AI can suggest: "This looks like a project"   │
│  - Stage: clarified                              │
└──────────────────────┬──────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────┐
│  ORGANIZE                                        │
│  - Assign GTD Context (@home, @computer, etc.)   │
│  - Set Eisenhower priority (quadrant 1-4)        │
│  - Assign to Project if applicable               │
│  - Set dependencies, due dates, energy level     │
│  - AI can suggest context based on content       │
│  - Stage: organized → active                     │
└──────────────────────┬──────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────┐
│  ENGAGE                                          │
│  - Filter by current context (what CAN you do)   │
│  - Rank by Eisenhower (what SHOULD you do)        │
│  - Show next actions list                        │
│  - Complete / Defer / Re-capture                 │
│  - AI review: flag stale, suggest re-priority    │
│  - Stage: active → completed                     │
└─────────────────────────────────────────────────┘
```

### AI Integration Data Flow

```
User Action (e.g., "Break down project")
    │
    ▼
┌──────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Use Case    │────▶│  LLM Provider   │────▶│  LLM API        │
│  (Domain)    │     │  Abstraction    │     │  (Remote/Local) │
│              │◀────│  (LangChain.dart│◀────│                 │
│              │     │   or direct)    │     │  OpenAI         │
└──────┬───────┘     └─────────────────┘     │  Anthropic      │
       │                                      │  Ollama (local) │
       │    Embedding flow:                   └─────────────────┘
       │
       ▼
┌──────────────┐     ┌─────────────────┐
│  Vector      │────▶│  sqlite-vector  │
│  Service     │     │  (in SQLite DB) │
│              │◀────│                 │
└──────────────┘     └─────────────────┘

LLM Provider Selection:
  1. Check user-configured API key → use that provider
  2. No API key → check Ollama running locally → use local model
  3. Neither → degrade gracefully (disable AI features, show setup prompt)
```

### Sync Data Flow

```
Device A (writes)                         Device B (reads)
    │                                          │
    ▼                                          │
┌──────────────┐                               │
│  Write to    │                               │
│  SQLite DB   │                               │
│  + ops log   │                               │
└──────┬───────┘                               │
       │                                       │
       ▼                                       │
┌──────────────┐                               │
│  Sync Engine │                               │
│  writes to   │                               │
│  device_a/   │                               │
│  ops_0001.log│                               │
└──────┬───────┘                               │
       │                                       │
       ▼                                       │
  ┌─────────────────────────────┐              │
  │     FILE SYNC LAYER         │              │
  │  (iCloud / Syncthing)       │──────────────┤
  │  Syncs device_a/ folder     │              │
  └─────────────────────────────┘              │
                                               ▼
                                    ┌──────────────┐
                                    │  Sync Engine │
                                    │  reads       │
                                    │  device_a/   │
                                    │  ops_0001.log│
                                    │  merges CRDT │
                                    └──────────────┘

File structure in sync folder:
  sync_root/
  ├── device_a/           # Only device A writes here
  │   ├── ops_0001.json   # Operation chunks
  │   ├── ops_0002.json
  │   └── state.json      # Current sequence number
  ├── device_b/           # Only device B writes here
  │   ├── ops_0001.json
  │   └── state.json
  └── manifest.json       # Device registry
```

## Scaling Considerations

| Concern | At 100 tasks | At 10K tasks | At 100K tasks |
|---------|-------------|--------------|---------------|
| **SQLite performance** | Trivial | Fine with indexes | Fine — SQLite handles millions of rows |
| **Vector search** | Brute force OK | Quantize for speed | Pre-load quantized vectors, consider chunking |
| **Sync file size** | Tiny | Compact ops, periodic snapshots | Snapshot + prune old ops |
| **Embedding generation** | On-capture is fine | Batch generation for imports | Background queue with isolate |
| **UI rendering** | ListView fine | ListView.builder (lazy) | Virtual scrolling, pagination |
| **Memory** | No concern | ~50MB with vectors | Monitor, limit vector cache |

### Performance Architecture

```dart
// Use Dart Isolates for CPU-intensive work
class BackgroundService {
  // Embedding generation runs in isolate (doesn't block UI)
  static Future<Float32List> generateEmbeddingInBackground(
    String text,
    EmbeddingConfig config,
  ) async {
    return compute(_generateEmbedding, (text, config));
  }

  // Sync merge operations in isolate
  static Future<MergeResult> mergeOpsInBackground(
    List<Operation> localOps,
    List<Operation> remoteOps,
  ) async {
    return compute(_mergeOps, (localOps, remoteOps));
  }
}
```

## Anti-Patterns

### Anti-Pattern 1: Business Logic in Widgets
**What:** Putting GTD stage transitions, Eisenhower ranking, or AI calls directly in `onPressed` callbacks.
**Why bad:** Untestable, duplicated across views, impossible to maintain.
**Instead:** All business logic lives in Use Cases (domain layer). Widgets only call `ref.read(provider.notifier).doThing()`.

### Anti-Pattern 2: Direct Database Access from UI
**What:** Importing Drift or sqlite3 in presentation layer widgets.
**Why bad:** Couples UI to data implementation. Impossible to swap storage or test in isolation.
**Instead:** Repository pattern. Domain defines interfaces; data layer implements them.

### Anti-Pattern 3: Separate Graph Database
**What:** Adding Neo4j/ArangoDB for task relationships when SQLite junction tables suffice.
**Why bad:** Doubles infrastructure complexity, complicates sync (now syncing two databases), adds Dart FFI complexity for negligible benefit. Task relationships (dependencies, hierarchy) are simple tree/DAG structures well-served by SQL joins.
**Instead:** Use `TaskDependencies` junction table + recursive CTEs for ancestor/descendant queries. If relationship queries become a bottleneck later (they won't for task management), consider adding a graph layer then.

### Anti-Pattern 4: Syncing Full Database File
**What:** Syncing the entire SQLite `.db` file via iCloud/Syncthing.
**Why bad:** Binary file sync creates unresolvable conflicts. Two devices writing to the same SQLite file = corruption. iCloud cannot merge binary SQLite files.
**Instead:** Use operation-log-based sync (file-per-device pattern from Tonsky's CRDT-filesync) or use sqlite-sync extension. Never let two devices write to the same SQLite file.

### Anti-Pattern 5: Tight Coupling to Specific LLM Provider
**What:** Hardcoding OpenAI API calls throughout the codebase.
**Why bad:** Users want provider choice (BYO API key). Ollama fallback becomes impossible.
**Instead:** Abstract `LLMProvider` interface. Providers are pluggable. LangChain.dart provides this abstraction built-in.

### Anti-Pattern 6: Blocking UI with AI Calls
**What:** Awaiting LLM responses on the main isolate.
**Why bad:** LLM calls take 2-30 seconds. UI freezes. Desktop users notice immediately.
**Instead:** All AI operations run in background via Riverpod's `AsyncNotifier`. Stream partial responses for chat-like UX. Show loading/progress states.

## Integration Points

### 1. Drift + Riverpod Integration
Drift's `.watch()` returns `Stream<List<T>>`. Riverpod's `StreamProvider` or `AsyncNotifier` consumes these naturally:

```dart
@riverpod
Stream<List<Task>> inboxTasks(Ref ref) {
  final db = ref.watch(databaseProvider);
  return db.taskDao.watchInboxTasks();
}
```

### 2. sqlite-vector + Drift Coexistence
Both Drift and sqlite-vector operate on the same SQLite database. Drift manages schema/queries via generated code. sqlite-vector is loaded as an extension and accessed via raw SQL for vector operations:

```dart
// In database initialization
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'taskgtd.db'));

    // Load sqlite-vector extension
    sqlite3.loadSqliteVectorExtension();

    final db = NativeDatabase.createInBackground(file);
    return db;
  });
}
```

### 3. MCP Client + LLM Provider Selection
The MCP client connects to different LLM backends based on user configuration:

```dart
class LlmProviderFactory {
  static McpClient createClient(UserSettings settings) {
    if (settings.hasApiKey) {
      // Connect to remote LLM via HTTP transport
      return _createRemoteClient(settings.provider, settings.apiKey);
    } else if (settings.ollamaAvailable) {
      // Connect to local Ollama instance
      return _createOllamaClient(settings.ollamaUrl);
    } else {
      throw NoLlmProviderException();
    }
  }
}
```

### 4. Embedding Generation Pipeline
Embeddings are generated when tasks are created/updated and stored alongside task data:

```dart
class EmbeddingPipeline {
  final LlmProvider _llm;
  final VectorService _vectors;

  /// Generate and store embedding for a task
  Future<void> embedTask(Task task) async {
    final text = '${task.title} ${task.body}';
    final embedding = await _llm.generateEmbedding(text);
    await _vectors.storeEmbedding(task.id, embedding);
  }

  /// Find tasks semantically similar to query
  Future<List<SimilarTask>> findSimilar(String query, {int limit = 5}) async {
    final queryEmbedding = await _llm.generateEmbedding(query);
    return _vectors.findSimilar(queryEmbedding, limit: limit);
  }

  /// Detect potential duplicate before saving
  Future<List<SimilarTask>> detectDuplicates(String newTaskText) async {
    final embedding = await _llm.generateEmbedding(newTaskText);
    final similar = await _vectors.findSimilar(embedding, limit: 3);
    return similar.where((s) => s.distance < 0.15).toList(); // threshold
  }
}
```

### 5. Sync Engine Architecture

Two viable approaches — recommend starting with Option A for simplicity:

**Option A: Custom CRDT Operation Log (recommended for v1)**
- Each device writes operations to its own directory
- File sync (iCloud/Syncthing) replicates directories
- Merge engine reads ops from all devices, applies CRDT merge
- Based on Tonsky's crdt-filesync pattern (proven approach)
- Full control, no external service dependency

**Option B: sqlite-sync Extension (evaluate for v2)**
- SQLite extension with built-in CRDT and network layer
- Has Flutter package (`sqlite_sync` on pub.dev)
- Requires SQLite Cloud account for cloud sync component
- More automated but adds vendor dependency (Elastic License 2.0)
- Column-by-column CRDT merge, automatic conflict resolution

```dart
// Option A: Custom operation log
class SyncEngine {
  final String _syncDir;  // Path in iCloud/Syncthing folder
  final String _deviceId;

  Future<void> recordOperation(Operation op) async {
    final chunk = await _getCurrentChunk();
    chunk.append(op.toJson());
    if (chunk.size > maxChunkSize) {
      await _rotateChunk();
    }
  }

  Future<void> mergeRemoteOps() async {
    final devices = await _listRemoteDevices();
    for (final device in devices) {
      if (device == _deviceId) continue;
      final newOps = await _getUnseenOps(device);
      for (final op in newOps) {
        await _applyOp(op);  // CRDT merge — LWW per field
      }
    }
  }
}
```

## Eisenhower + Context Integration Pattern

The core UX innovation requires a specific query pattern:

```dart
/// Context filters WHAT you can do.
/// Eisenhower ranks WHAT you should do within that context.
class EngageQuery {
  final String contextId;  // e.g., "@computer", "@home", "@errands"
  final Set<int>? quadrants;  // Optional: filter to specific quadrants

  /// Returns tasks sorted by Eisenhower quadrant:
  /// Q1 (urgent+important) → Q2 (important) → Q3 (urgent) → Q4 (neither)
  Future<List<Task>> execute(TaskRepository repo) async {
    return repo.watchByContext(contextId, GTDStage.active)
      .map((tasks) => tasks
        ..sort((a, b) => a.eisenhowerQuadrant.compareTo(b.eisenhowerQuadrant))
      );
  }
}
```

## Key Technology Decisions Summary

| Decision | Choice | Rationale |
|----------|--------|-----------|
| State Management | **Riverpod 3.x** | Less boilerplate than BLoC, tree-independent DI, aligns with Flutter MVVM guidance |
| Database | **Drift on SQLite** | Reactive streams, type-safe queries, single-file database, mature (988 code snippets in Context7) |
| Vector Search | **sqlite-vector** | Same SQLite file, Flutter package available, 30MB memory, no separate DB server |
| AI Abstraction | **LangChain.dart + mcp_dart** | LangChain for provider abstraction/RAG; mcp_dart for MCP client+server protocol |
| Sync | **Custom CRDT ops log** | File-per-device over iCloud/Syncthing, no vendor lock-in, proven pattern |
| Graph DB | **Skip — use SQL joins** | Junction tables handle dependencies/hierarchy; graph DB adds unjustified complexity |
| Project Structure | **Feature-first + shared core** | GTD stages map naturally to features; shared infra in core/ |
| Architecture Pattern | **Clean Architecture (MVVM variant)** | Flutter official recommendation, enforced dependency rule |

## Sources

- Flutter Official Architecture Guide: https://docs.flutter.dev/app-architecture/guide (HIGH confidence)
- Flutter Architecture Recommendations: https://docs.flutter.dev/app-architecture/recommendations (HIGH confidence)
- Riverpod 3.x documentation and source: https://github.com/rrousselgit/riverpod (HIGH confidence, Context7 verified)
- BLoC library documentation: https://github.com/felangel/bloc (HIGH confidence, Context7 verified)
- Drift documentation: https://github.com/simolus3/drift (HIGH confidence, Context7 verified)
- sqlite-vector GitHub: https://github.com/sqliteai/sqlite-vector (MEDIUM confidence — newer project, actively maintained, Flutter package available)
- sqlite-sync GitHub: https://github.com/sqliteai/sqlite-sync (MEDIUM confidence — Elastic License, requires SQLite Cloud for network sync)
- mcp_dart package: https://pub.dev/packages/mcp_dart (HIGH confidence, Context7 verified, 595 snippets)
- LangChain.dart: https://github.com/davidmigloz/langchain_dart (MEDIUM confidence, Context7 verified, 1178 snippets)
- Tonsky's CRDT file sync pattern: https://tonsky.me/blog/crdt-filesync/ (HIGH confidence — proven pattern, clear explanation)
- Flutter project structure (feature-first): https://codewithandrea.com/articles/flutter-project-structure/ (HIGH confidence — widely cited community reference)
- ObjectBox Dart with vector search: https://github.com/objectbox/objectbox-dart (MEDIUM confidence — alternative to sqlite-vector, more mature but separate from SQLite)
- Clean Architecture in Flutter (2026): https://medium.com/@michealhany991/clean-architecture-in-flutter-the-complete-deep-dive-5505b482a65d (MEDIUM confidence — community article, aligns with official docs)
- Local-First Architecture patterns: https://debugg.ai/resources/local-first-apps-2025-crdts-replication-edge-storage-offline-sync (MEDIUM confidence)
- CRDT Implementation Guide: https://velt.dev/blog/crdt-implementation-guide-conflict-free-apps (MEDIUM confidence)
- MCP Architecture Guide: https://bridgeapp.ai/resources/blog/a-complete-guide-to-model-context-protocol-mcp-architecture-integration-and-best-practices (MEDIUM confidence)
- Flutter/Dart MCP Server docs: https://docs.flutter.dev/ai/mcp-server (HIGH confidence — official Flutter docs)
