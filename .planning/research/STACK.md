# Stack Research

**Domain:** GTD Desktop Task Manager with AI
**Researched:** 2026-03-06
**Confidence:** HIGH (core stack) / MEDIUM (vector/AI integration)

<stack_compact>
Flutter desktop (Linux + macOS) with Riverpod 3.x state management. Drift + SQLite for primary storage with sqlite_vector extension for embedded vector search. llm_dart for unified LLM API access (OpenAI, Anthropic, Ollama). mcp_dart 2.0 for MCP protocol. drift_crdt for CRDT-based conflict resolution with file-level sync. ObjectBox evaluated but rejected in favor of SQLite-unified approach. No separate graph DB needed -- SQLite recursive CTEs handle task hierarchies and dependency graphs.
</stack_compact>

## Recommended Stack

### Core Technologies

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| **Flutter** | 3.38+ (stable) | Desktop UI framework | Only serious cross-platform desktop framework that isn't Electron. Native rendering, hot reload, mature Linux/macOS support (stable since Flutter 3.0). Used by RustDesk, Ubuntu installer. | HIGH |
| **Dart** | 3.8+ | Language | Comes with Flutter. Strong typing, null safety, excellent async support, FFI for native libs. | HIGH |
| **Riverpod** | 3.x | State management | Industry consensus for 2025-2026. Compile-time safety, code generation with `@riverpod`, built-in caching, no `BuildContext` dependency. BLoC is enterprise-grade but more boilerplate; Riverpod wins for team size = 1-3. | HIGH |
| **Drift** | 2.x | Primary database (SQLite) | The best SQLite toolkit for Dart. Type-safe queries, reactive streams via `watch()`, code generation, migrations, joins, raw SQL escape hatch. Battle-tested, actively maintained by simolus3. | HIGH |
| **SQLite** | 3.46+ (via sqlite3_flutter_libs) | Storage engine | Universal, embedded, file-based, zero-config. Perfect for local-first apps. Syncthing/iCloud-friendly (single file or WAL). | HIGH |
| **sqlite_vector** | 0.9.x | Vector search extension | SQLite extension bringing HNSW vector search to SQLite. Published by sqlite.ai, supports Float32/Float16/Int8, ~30MB memory. Cross-platform (Linux, macOS, Android, iOS, Windows). Integrates directly with Drift. Eliminates need for separate vector DB. | MEDIUM |
| **llm_dart** | 0.10.x | LLM API client | Unified interface for OpenAI, Anthropic, Google, DeepSeek, Ollama, xAI, Groq. Streaming, tool calling, embeddings, thinking process access, MCP integration. Builder pattern API. MIT licensed. All platforms including Linux/macOS. | MEDIUM |
| **mcp_dart** | 2.0.0 | MCP protocol | Full MCP spec 2025-11-25 implementation. Client + server in one package. Stdio, StreamableHTTP transports. 55 likes, verified publisher, active development (last push 2 days ago). Official Dart MCP SDK. | HIGH |
| **ollama_dart** | 1.2.x | Local LLM integration | Official Dart client for Ollama. Chat completions, streaming, tool calling, embeddings. Published by langchaindart.dev (verified). All platforms. | HIGH |
| **drift_crdt** | 2.2.x | CRDT conflict resolution | CRDT layer on top of Drift/SQLite. Hybrid Logical Clocks, changeset export/import, soft deletes, automatic conflict resolution. Enables file-level sync without a server. | MEDIUM |

### Supporting Libraries

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| **window_manager** | 0.5.x | Window management | Always. Title bar customization, window sizing/positioning, close behavior, system tray prep. 1.1k likes, used by RustDesk, Ubuntu installer. |
| **system_tray** | 2.0.x | System tray | When implementing minimize-to-tray, quick capture via tray icon. Supports Linux + macOS + Windows. 282 likes. |
| **hotkey_manager** | 0.2.x | Global hotkeys | For system-wide quick capture (e.g., Cmd+Shift+Space to add task). Desktop-only. |
| **flutter_riverpod** | 3.x | Riverpod Flutter bindings | Always (comes with Riverpod). |
| **riverpod_annotation** | 3.x | Riverpod code generation | Always. Use `@riverpod` annotations for cleaner provider definitions. |
| **build_runner** | 2.x | Code generation | Dev dependency. Required for Riverpod and Drift code generation. |
| **riverpod_generator** | 3.x | Riverpod codegen | Dev dependency. Generates provider code from annotations. |
| **drift_dev** | 2.x | Drift code generation | Dev dependency. Generates database code from table definitions. |
| **path_provider** | 2.x | App directory paths | Always. Resolves platform-specific directories for database files, config, sync data. |
| **path** | 1.8.x | Path manipulation | Always. File path construction and manipulation. |
| **sqlite3_flutter_libs** | 0.5.x | SQLite native libs | Always. Bundles SQLite binaries for all platforms. |
| **dio** | 5.x | HTTP client | Comes as dependency of llm_dart. Can also use for any HTTP needs. |
| **json_annotation** | 4.x | JSON serialization | For data models, changeset serialization, API payloads. |
| **json_serializable** | 6.x | JSON codegen | Dev dependency. Generates JSON serialization code. |
| **freezed** | 2.x | Immutable data classes | For domain models (Task, Project, Context). Generates copyWith, equality, sealed unions. |
| **freezed_annotation** | 2.x | Freezed annotations | Always with freezed. |
| **uuid** | 4.x | UUID generation | For task/project IDs. CRDTs need globally unique IDs, not auto-increment. |
| **intl** | 0.x | Internationalization | Date/time formatting, future i18n support. |
| **flex_color_scheme** | 8.x | Theming | Wunderlist-inspired warm theming. Pre-built Material 3 color schemes with easy customization. |
| **flutter_adaptive_scaffold** | 0.2.x | Responsive layout | Adaptive layouts for different window sizes (compact, medium, expanded). |
| **crdt_lf** | 2.5.x | Pure CRDT primitives | If drift_crdt doesn't meet needs. Standalone CRDT implementation in Dart with HLC, set/map/list/text editing. Alternative/complement to drift_crdt. |

### Development Tools

| Tool | Version | Purpose | Why |
|------|---------|---------|-----|
| **flutter_lints** | 5.x | Lint rules | Standard Flutter lint rules for consistent code style. |
| **very_good_analysis** | 7.x | Strict lints | Stricter lint rules from Very Good Ventures. Use instead of flutter_lints if you want higher quality enforcement. |
| **mocktail** | 1.x | Mocking | Null-safe mocking for unit tests. No codegen needed unlike mockito. |
| **flutter_test** | (bundled) | Widget testing | Built into Flutter SDK. |
| **integration_test** | (bundled) | Integration testing | Built into Flutter SDK. Desktop integration tests. |
| **patrol** | 3.x | E2E testing | If native desktop E2E tests are needed beyond Flutter's integration_test. |
| **dart_code_linter** | 1.x | Code metrics | Cyclomatic complexity, lines of code, maintainability checks. |

## Installation

```bash
# Core dependencies
flutter pub add flutter_riverpod riverpod_annotation \
  drift drift_flutter sqlite3_flutter_libs path_provider path \
  sqlite_vector \
  llm_dart ollama_dart mcp_dart \
  drift_crdt \
  window_manager system_tray hotkey_manager \
  freezed_annotation json_annotation uuid intl \
  flex_color_scheme dio

# Dev dependencies  
flutter pub add -d riverpod_generator build_runner \
  drift_dev freezed json_serializable \
  very_good_analysis mocktail

# Generate code after defining models
dart run build_runner build --delete-conflicting-outputs
```

## Alternatives Considered

### Database Layer

| Category | Recommended | Alternative | Why Not Alternative |
|----------|-------------|-------------|---------------------|
| Primary DB | **Drift + SQLite** | ObjectBox | ObjectBox has built-in vector search (HNSW) and is fast, but it's not open source (proprietary C core). SQLite is universally understood, has better tooling, and file-level sync is simpler with a single .db file. ObjectBox sync requires their server. |
| Primary DB | **Drift + SQLite** | Isar | Isar was popular but development stalled in 2024. Isar 4.0 was never released. Community has moved to Drift. Not a safe bet for a new project. |
| Primary DB | **Drift + SQLite** | Hive | Hive is key-value only, no relational queries. Task management needs joins, filtering, complex queries. Hive is for simple caching. |

### Vector Search

| Category | Recommended | Alternative | Why Not Alternative |
|----------|-------------|-------------|---------------------|
| Vector DB | **sqlite_vector** (SQLite extension) | ObjectBox (built-in HNSW) | ObjectBox has excellent vector search deeply integrated, but adds a second DB engine. Using sqlite_vector keeps everything in SQLite -- one file, one engine, simpler sync. |
| Vector DB | **sqlite_vector** (SQLite extension) | sqlite-vec (Alex Garcia) | sqlite-vec uses brute-force scan, not HNSW. Works for small datasets but doesn't scale. sqlite_vector uses HNSW with much better performance at scale. |
| Vector DB | **sqlite_vector** (SQLite extension) | Qdrant (embedded/local) | Qdrant's embedded mode is Python-only. Running Qdrant as a sidecar process adds complexity. No Dart client exists. Overkill for a desktop app with <100K vectors. |
| Vector DB | **sqlite_vector** (SQLite extension) | LanceDB | LanceDB is excellent but Python/JS/Rust only. No Dart bindings. Would need FFI bridge to Rust lib, adding significant build complexity. |
| Vector DB | **sqlite_vector** (SQLite extension) | Chroma | Chroma requires a server process or Python runtime. Not embeddable in a Flutter desktop app. |

### State Management

| Category | Recommended | Alternative | Why Not Alternative |
|----------|-------------|-------------|---------------------|
| State Mgmt | **Riverpod 3.x** | BLoC | BLoC is more verbose (events, states, blocs for everything). Better for large enterprise teams needing strict patterns. For a solo/small team, Riverpod's flexibility and lower boilerplate win. |
| State Mgmt | **Riverpod 3.x** | GetX | GetX is opinionated, tightly couples routing/DI/state. Community has consolidated around Riverpod as the "right way" in 2025-2026. GetX has maintenance concerns. |
| State Mgmt | **Riverpod 3.x** | Signals | Signals (flutter_signals) is rising for performance-critical apps but ecosystem is smaller. Riverpod has more packages, patterns, community support. Signals worth watching. |

### LLM Integration

| Category | Recommended | Alternative | Why Not Alternative |
|----------|-------------|-------------|---------------------|
| LLM Client | **llm_dart** | openai_dart + anthropic_dart separately | llm_dart provides a unified interface across all providers. Using separate packages means managing different APIs, different error handling, different streaming patterns. llm_dart abstracts this away. |
| LLM Client | **llm_dart** | langchain_dart | LangChain Dart exists but is heavier, more opinionated. We don't need chains/agents/memory abstractions -- we need clean API access. llm_dart is lighter and more appropriate for direct integration. |
| MCP | **mcp_dart** | dart_mcp (official Google) | dart_mcp is Google's official package but focused on Dart tooling (IDE integration). mcp_dart is community-built specifically for app integration, has 55 likes, verified publisher, more active development (v2.0.0 just released). Both are viable; mcp_dart has better Flutter integration story. |

### CRDT / Sync

| Category | Recommended | Alternative | Why Not Alternative |
|----------|-------------|-------------|---------------------|
| CRDT | **drift_crdt** | crdt_lf | crdt_lf is excellent pure CRDT library but operates at a different abstraction level. drift_crdt integrates directly with Drift (our DB layer), adding HLC columns automatically and providing changeset export/import. Less glue code needed. |
| CRDT | **drift_crdt** | Custom HLC implementation | Building CRDT from scratch is educational but risky. drift_crdt is battle-tested and handles edge cases (soft deletes, merge conflicts, timestamp ordering). |
| Sync | **File-level (iCloud/Syncthing)** | CouchDB / PouchDB sync | Requires a server. Project explicitly rules out backend servers. |

### Graph Database

| Category | Recommended | Alternative | Why Not Alternative |
|----------|-------------|-------------|---------------------|
| Graph queries | **SQLite recursive CTEs** | Dedicated graph DB (Neo4j embedded, GraphLite) | Task hierarchies and dependency graphs are relatively shallow (typically <10 levels deep). SQLite's WITH RECURSIVE handles this well. Adding a second database engine adds complexity, build issues, and sync challenges. Graph DBs shine at millions of relationships with complex traversals -- a task manager won't have that. |
| Graph queries | **SQLite recursive CTEs** | sqlitegraph (Rust crate) | Interesting project (graph + vector in SQLite), but Rust crate with no Dart bindings. Would require FFI bridge. Immature (GPL-3 license, beta). |
| Graph queries | **SQLite recursive CTEs** | graphqlite (SQLite extension) | Adds Cypher query language to SQLite. Cool but unnecessary -- Drift's query builder + raw SQL for recursive CTEs is sufficient and doesn't add a C extension dependency. |

## What NOT to Use

| Technology | Why Not | What to Use Instead |
|------------|---------|---------------------|
| **Electron / Tauri** | Project requires Flutter, not JS/HTML. Electron is 200MB+ and slow. | Flutter desktop |
| **Isar** | Development stalled. Isar 4.0 never released. Community exodus. | Drift + SQLite |
| **Hive** | Key-value only. No relational queries, no joins, no vector search. | Drift + SQLite |
| **GetX** | Maintenance concerns, tight coupling, community moving away. | Riverpod |
| **Provider (original)** | Predecessor to Riverpod. Riverpod fixes all of Provider's limitations. Official migration path exists. | Riverpod |
| **Firebase** | Requires Google cloud backend. Violates local-first, privacy-first constraints. | Drift + drift_crdt |
| **Supabase** | Cloud service. Violates no-backend-server constraint. | Drift + drift_crdt |
| **SharedPreferences** | For simple key-value settings only. Not for structured data. | Drift for data, SharedPreferences only for app settings |
| **sqflite** | Older SQLite package. Drift wraps SQLite with much better DX (type safety, reactive queries, migrations). | Drift |
| **Neo4j / ArangoDB** | Client-server graph DBs. Way too heavy for a desktop task manager. | SQLite recursive CTEs |
| **Pinecone / Weaviate** | Cloud vector databases. Violates local-first constraint. | sqlite_vector |
| **realm_flutter_vector_db** | Realm/MongoDB Atlas deprecated Device Sync in Sept 2024. Dead technology. | sqlite_vector |

## Stack Patterns

### Pattern 1: Layered Architecture

```
UI Layer (Flutter Widgets)
    |
State Layer (Riverpod providers)
    |
Service Layer (business logic, GTD pipeline)
    |
Repository Layer (data access abstraction)
    |
Data Layer (Drift DAOs, sqlite_vector, LLM clients)
    |
Storage (SQLite file on disk)
```

### Pattern 2: Feature-First Project Structure

```
lib/
  core/             # Shared utilities, theme, routing
  features/
    inbox/          # GTD Inbox capture
    clarify/        # GTD Clarify stage
    organize/       # GTD Organize (contexts, lists)
    engage/         # GTD Engage (next actions)
    projects/       # Project management
    ai/             # AI integration (LLM, embeddings)
    sync/           # File sync, CRDT
    settings/       # App settings, API keys
  data/
    database/       # Drift database, tables, DAOs
    vector/         # Vector search service
    models/         # Freezed data models
    repositories/   # Data access repositories
```

### Pattern 3: Database + Vector Unified

```dart
// Single SQLite database with vector extension loaded
// Drift handles relational queries
// sqlite_vector handles vector similarity search
// Both operate on the same .db file

// In database setup:
sqlite3.loadSqliteVectorExtension();  // Load once at startup

// Tasks table (Drift)
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  BlobColumn get embedding => blob().nullable()();  // Vector stored as blob
  // ... GTD fields (context, status, priority)
}

// Vector search (raw SQL through Drift)
// SELECT t.*, v.distance FROM tasks AS t
// JOIN vector_full_scan('tasks', 'embedding', vector_as_f32(?), 10) AS v
// ON t.id = v.rowid
// WHERE t.is_deleted = 0
```

### Pattern 4: LLM Provider Abstraction

```dart
// llm_dart handles provider switching transparently
final provider = await ai()
    .provider(userSelectedProvider)  // 'openai', 'anthropic', 'ollama'
    .apiKey(userApiKey)
    .model(userSelectedModel)
    .build();

// Same code works regardless of provider
final response = await provider.chat(messages);

// Embeddings for vector search
final embeddingProvider = await ai()
    .ollama()  // Local embeddings, no API cost
    .model('nomic-embed-text')
    .buildEmbedding();
final vectors = await embeddingProvider.embed(['task description']);
```

### Pattern 5: File-Level Sync with CRDT

```
User's Machine
  └── ~/Library/Application Support/TaskGTD/  (macOS)
  └── ~/.local/share/TaskGTD/                 (Linux)
      ├── taskgtd.db          # Main SQLite database (with CRDT columns)
      ├── taskgtd.db-wal      # WAL file (excluded from sync)
      └── sync/
          ├── changeset_*.json  # Exported CRDT changesets
          └── .sync_state       # Last sync timestamp

Sync Flow:
1. On save: drift_crdt automatically adds HLC timestamps
2. On sync trigger: Export changeset since last sync → JSON file
3. File sync service (iCloud/Syncthing) moves files
4. On incoming changeset: drift_crdt.merge() applies with conflict resolution
5. Reactive Drift watchers auto-update UI
```

## Version Compatibility

| Package | Min Dart SDK | Min Flutter SDK | Notes |
|---------|-------------|-----------------|-------|
| flutter_riverpod 3.x | 3.6+ | 3.27+ | Riverpod 3.0 requires latest Dart |
| drift 2.x | 3.0+ | 3.0+ | Stable, well-maintained |
| sqlite_vector 0.9.x | 3.10+ | 3.38+ | Very new (Feb 2026). Requires latest Dart/Flutter. May need to wait for stable release. |
| llm_dart 0.10.x | 3.5+ | any | Pre-v1 but functional |
| mcp_dart 2.0.0 | 3.0+ | any | Stable v2 release |
| ollama_dart 1.2.x | 3.8+ | any | Mature, verified publisher |
| drift_crdt 2.2.x | 3.0+ | any | Active development |
| window_manager 0.5.x | 2.12+ | 1.20+ | Very mature, 1.1k likes |

**Flutter SDK target:** 3.38+ (latest stable as of early 2026)
**Dart SDK target:** 3.10+ (for sqlite_vector compatibility)

## Risk Assessment

### sqlite_vector (MEDIUM risk)
- Very new package (first published Feb 2026, only 2 versions)
- Published by sqlite.ai (verified publisher) -- good sign
- Only 0 likes and 191 downloads so far -- low adoption
- **Mitigation:** If sqlite_vector proves unstable, fallback to ObjectBox for vector search (well-proven HNSW) alongside Drift for relational data. This adds complexity but is a viable escape hatch.
- **Alternative fallback:** sqlite-vec (Alex Garcia's brute-force approach) works for small datasets (<10K tasks) and is more battle-tested.

### drift_crdt (MEDIUM risk)
- 16 likes, 186 downloads. Small user base.
- Warning in docs: requires pubspec overrides for upstream packages
- Migrations not fully supported yet
- **Mitigation:** If drift_crdt proves too fragile, implement custom HLC columns manually on Drift tables (the Jei-sKappa/drift_crdt alternative is simpler). Or use crdt_lf for CRDT primitives with manual Drift integration.

### llm_dart (LOW-MEDIUM risk)
- Pre-v1 (0.10.x). API may change.
- Unverified publisher.
- But: actively maintained, good test coverage, comprehensive provider support.
- **Mitigation:** The individual provider packages (openai_dart, ollama_dart) from langchaindart.dev are verified and more mature. Can use those directly if llm_dart proves unstable, at the cost of unified interface.

### Graph DB Decision: DO NOT ADD (HIGH confidence)
- SQLite recursive CTEs handle: task dependencies, project hierarchies, subtask trees, context relationships
- Example query for task dependency chain:
  ```sql
  WITH RECURSIVE deps(id, depth) AS (
    SELECT depends_on_id, 1 FROM task_dependencies WHERE task_id = ?
    UNION ALL
    SELECT td.depends_on_id, d.depth + 1 
    FROM task_dependencies td JOIN deps d ON td.task_id = d.id
    WHERE d.depth < 20
  )
  SELECT t.* FROM tasks t JOIN deps d ON t.id = d.id;
  ```
- A separate graph DB would add: second data store to sync, second set of CRDT logic, build complexity (native libs), runtime overhead
- **Verdict:** Skip entirely. Re-evaluate only if recursive CTE performance becomes a bottleneck with >50K tasks (very unlikely for a personal task manager).

## Sources

### Context7 (HIGH confidence)
- Flutter desktop documentation: https://docs.flutter.dev/desktop
- Drift documentation and examples: https://drift.simonbinder.eu/
- Riverpod 3.x documentation: https://riverpod.dev/
- ObjectBox Dart documentation: https://github.com/objectbox/objectbox-dart
- Qdrant documentation: https://qdrant.tech/documentation/
- LanceDB documentation: https://docs.lancedb.com/

### Official Package Pages (HIGH confidence)
- sqlite_vector 0.9.85: https://pub.dev/packages/sqlite_vector
- llm_dart 0.10.6: https://pub.dev/packages/llm_dart
- mcp_dart 2.0.0: https://pub.dev/packages/mcp_dart
- ollama_dart 1.2.0: https://pub.dev/packages/ollama_dart
- drift_crdt 2.2.2: https://pub.dev/packages/drift_crdt
- window_manager 0.5.1: https://pub.dev/packages/window_manager
- system_tray 2.0.3: https://pub.dev/packages/system_tray
- crdt_lf 2.5.0: https://pub.dev/packages/crdt_lf

### Community / Web Search (MEDIUM confidence)
- "Best Flutter State Management Libraries in 2026": https://foresightmobile.com/blog/best-flutter-state-management (Jan 2026)
- "State Management in Flutter: Best Practices for 2025": https://vibe-studio.ai/ (May 2025)
- ObjectBox on-device vector database for Dart: https://objectbox.io/on-device-vector-database-for-dart-flutter/
- "The State of Vector Search in SQLite" by Marco Bambini: https://marcobambini.substack.com/p/the-state-of-vector-search-in-sqlite (Sep 2025)
- MCP Dart implementation (leehack/mcp_dart): https://github.com/leehack/mcp_dart
- iCloud File Provider APIs: https://claudiocambra.com/posts/build-file-provider-sync/
- Jei-sKappa/drift_crdt (lightweight alternative): https://github.com/Jei-sKappa/drift_crdt
