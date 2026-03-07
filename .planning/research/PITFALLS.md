# Pitfalls Research

**Domain:** GTD Desktop Task Manager with AI (Flutter, local-first sync, LLM integration)
**Researched:** 2026-03-06
**Confidence:** MEDIUM-HIGH (strong evidence for Flutter desktop, iCloud sync, GTD UX, and LLM integration pitfalls; MEDIUM for VectorDB-in-desktop which is a newer pattern)

<pitfalls_compact>
**Top pitfalls by severity:**
1. **iCloud file sync is fundamentally unreliable** — an academic paper ("Why iCloud Fails", arxiv 2602.19433) documents it as a category mistake in distributed computing; Obsidian, Logseq, Joplin all have open issues with data loss via iCloud sync. Build CRDT-based conflict resolution from day one, not as an afterthought.
2. **Flutter Linux desktop is the least mature platform** — segfaults in libflutter_linux_gtk.so, X11 freezes on startup, blank windows, app freezes on bleeding-edge Ubuntu. Budget 30%+ extra QA time for Linux.
3. **GTD apps fail when they expose methodology instead of workflow** — over-complicating contexts, vague next actions ("work on X"), skipping weekly review, zombie someday/maybe lists. The #1 GTD killer is eroded trust in the system.
4. **AI task breakdown will hallucinate subtasks** — LLMs produce plausible but incorrect decompositions. Users who trust AI-generated subtasks without review will end up doing wrong work. Must be "suggest, not commit."
5. **SQLite + VectorDB bloat** — sqlite-vec doesn't shrink on VACUUM after deletions (open issue #220); a user's DB grew to 3.7GB with only 80K rows of 1024-dim vectors. Segfaults reported on insert (issue #245). This extension is not yet production-hardened.
6. **Eisenhower + GTD hybrid creates cognitive overload** — users must understand contexts AND quadrants. If the UI doesn't hide this complexity, it becomes a "methodology tax" that drives users to simpler apps.
7. **LLM API latency blocks UI** — cloud API round-trips of 300ms-2s will freeze Flutter UI if not handled in background isolates. Ollama local models need 8GB+ VRAM for usable response times.
</pitfalls_compact>

---

## Critical Pitfalls

### CP-1: iCloud File Sync Is Architecturally Broken for App Data

**What goes wrong:** iCloud Drive presents a filesystem interface but implements cloud sync semantics that violate POSIX assumptions. Files can be evicted (removed locally without notice on iOS/macOS), writes can be silently dropped during conflicts, and there is no transactional guarantee across multiple files.

**Why it happens:** iCloud is designed for documents (photos, Pages files), not structured application data that spans multiple files with referential integrity. An academic paper (Borrill, "Why iCloud Fails", arxiv 2602.19433v2, Feb 2026) formally documents this as a "Category Mistake" — applying file-sync semantics to what requires database-level consistency.

**Evidence:**
- Obsidian users report iCloud sync losing entries on non-iOS platforms (logseq/logseq#10499)
- Obsidian LiveSync documents corruption during sync that breaks plugin files locally AND in remote DB (vrtmrz/obsidian-livesync#553)
- Joplin sync fails on desktop with conflict errors in sync_time metadata (laurent22/joplin#12777)
- Developer Carlo Zottmann's deep dive (Sep 2025) concludes his one-word answer for "Can I use iCloud sync?" is "Don't"
- MoldStud research: 61% of iCloud sync conflict reports trace to incorrect timestamp handling from clock drift; 30% of connection drops come from aggressive retry loops

**Consequences:**
- User data loss (tasks disappear between devices)
- Corrupted database files requiring manual recovery
- Silent data divergence (different task states on different machines, no error shown)

**Prevention:**
1. **Never store a single SQLite file via iCloud** — atomic multi-file writes are not guaranteed
2. **Use CRDT-based data format** from the start — each task/project as a separate CRDT document that can merge independently
3. **Design for the "split-brain" scenario** — two devices editing the same task offline must always converge to a valid state
4. **Implement conflict detection UI** — when conflicts can't auto-merge, show them to the user immediately, don't silently pick a winner
5. **Treat iCloud as one sync backend, not the architecture** — the sync layer must be backend-agnostic (iCloud, Syncthing, manual folder sync)

**Detection (warning signs):**
- Tasks appearing/disappearing intermittently
- "Last modified" timestamps jumping backwards
- Database size growing unexpectedly (duplicate records from failed merges)

**Confidence:** HIGH — documented extensively across multiple apps and academic research

---

### CP-2: Flutter Linux Desktop Stability

**What goes wrong:** Flutter Linux apps crash, freeze, or render blank windows. Issues are disproportionately concentrated on Linux compared to macOS or Windows.

**Why it happens:** Flutter desktop entered "stable" but Linux has the most display server fragmentation (X11, Wayland, XWayland). The Impeller rendering engine is mature on iOS/Android but Linux GPU driver compatibility varies wildly. The flutter/flutter issue tracker has multiple P2/P3 open issues for Linux crashes.

**Evidence:**
- flutter/flutter#169470: App freezes/crashes on startup running on X11
- flutter/flutter#170937: Linux desktop window is blank
- flutter/flutter#178977: Segfault in libflutter_linux_gtk.so on Ubuntu 24.04 (stack memory exhaustion), labeled P2
- flutter/flutter#180729: Frequent app freezes on bleeding-edge Ubuntu 25.10, labeled P2
- flutter/flutter#180614: Build failures when Flutter is installed via snap on Fedora/non-Ubuntu distros
- State of Flutter 2026 report: Impeller is default on iOS and Android API 29+, but **Skia remains on Linux** (and web)

**Consequences:**
- Users on certain Linux distros/GPU combos can't launch the app at all
- Random crashes lose unsaved work
- Snap-based distribution creates additional compatibility issues on non-Ubuntu distros

**Prevention:**
1. **Test on at least 3 Linux distros** (Ubuntu LTS, Fedora, Arch) with both X11 and Wayland from the first build
2. **Don't distribute via Snap alone** — offer AppImage or Flatpak as alternatives for non-Ubuntu users
3. **Pin Flutter version carefully** — some releases introduce regressions on Linux; don't chase latest
4. **Implement crash recovery** — auto-save state on every meaningful change so crashes don't lose work
5. **Add startup diagnostics** — detect display server, GPU driver, and log for support

**Detection:**
- Crash reports from Linux-only users
- "Blank screen on launch" reports
- Segfaults in libflutter_linux_gtk.so in crash logs

**Confidence:** HIGH — well-documented in Flutter issue tracker with P2 priority labels

---

### CP-3: GTD Apps Fail When Users Stop Trusting the System

**What goes wrong:** Users set up GTD with enthusiasm, experience clarity for 1-2 weeks, then slowly abandon the system as lists become stale and overwhelming. The app gets blamed, but the real failure is that the app didn't make GTD maintenance frictionless.

**Why it happens:** Five predictable GTD killers (per community research and the GTD methodology community):
1. **Leaky Capture** — if capture isn't instant and universal, items slip through and trust erodes
2. **Fake Next Actions** — "Work on API integration" isn't a next action. If the app accepts vague tasks without nudging toward specificity, the list becomes unusable
3. **Over-Complicated Organization** — too many contexts, tags, and folders create decision paralysis during the Organize phase
4. **Zombie Someday/Maybe** — items accumulate and never get reviewed, creating a guilt-inducing graveyard
5. **Skipped Weekly Reviews** — 78% of people who do weekly reviews consider themselves successful GTD practitioners vs only 12% who skip them (survey of 127 GTD users)

**Evidence:**
- "Why GTD Fails" (smartremotegigs.com, Jan 2026): "Each mistake erodes trust. Once you stop trusting the system, you stop using it."
- r/gtd post (Mar 2025, 24 upvotes): Argues most GTD apps fail by not organizing by Area of Focus, causing context-switching overhead
- GTD Episode #321 (gettingthingsdone.com, Jul 2025): Eric Mack's 5 principles of productivity software design emphasize the app must reduce friction, not add methodology tax
- "Why All-in-One Productivity Apps Keep Failing" (journalit.app, Feb 2026): "The app wasn't built to hold what you're describing" — the gap between methodology theory and app UX
- Asian Efficiency: The #1 mistake new GTD users make is treating it as a rigid system rather than adapting it

**Consequences:**
- Users churn within weeks/months
- App gets negative reviews ("too complicated", "I gave up on it")
- The GTD methodology gets blamed instead of the implementation

**Prevention:**
1. **Make capture zero-friction** — global hotkey, always-visible quick-add, paste-and-parse. If capture takes more than 2 seconds, it won't happen
2. **Nudge toward actionable next actions** — AI can help: "This looks like a project, not a task. What's the first physical step?"
3. **Limit initial contexts** — start with 3-5 default contexts (e.g., @computer, @phone, @errands, @home, @office), let power users add more
4. **Build the Weekly Review into the app** — guided, time-boxed (45 min), with automated staleness detection
5. **AI review assistant is critical, not optional** — flag stale tasks, suggest archival, detect items that haven't moved

**Detection:**
- Inbox items older than 48 hours (capture is broken)
- Tasks without a clear next action verb
- Weekly review hasn't happened in 2+ weeks
- Someday/Maybe list growing but never shrinking

**Confidence:** HIGH — extensive community documentation, methodology literature, and real-world app failures

---

### CP-4: AI-Generated Task Breakdowns Will Hallucinate

**What goes wrong:** When an LLM decomposes "Build website" into subtasks, it generates plausible but potentially incorrect, irrelevant, or impossible subtasks. Users who blindly accept AI suggestions end up with task lists that don't match reality.

**Why it happens:** LLMs don't have context about the user's skills, available tools, project constraints, or organizational reality. They generate "generic best practice" breakdowns that may be wrong for the specific situation. Hallucination rates in 2025 benchmarks (SimpleQA) still show 5-30% incorrect factual outputs depending on the model and domain.

**Evidence:**
- HalluLens benchmark (Meta, Apr 2025): Formally categorizes hallucination types — extrinsic hallucinations (content not in training data) are especially relevant for task decomposition
- "The reality of AI-Assisted software engineering productivity" (Addy Osmani, Aug 2025): 66% of developers cite AI's "almost correct" solutions as their biggest time sink
- Hallucination Rates in 2025 (Brinsa, Jan 2026): "Hallucinations are not a single measurable property — they are a family of failure modes"

**Consequences:**
- Users do work that doesn't need doing (hallucinated subtasks)
- Users miss critical steps the LLM omitted
- Trust in the AI assistant erodes, users stop using it entirely
- Incorrect time/effort estimates cascade through project planning

**Prevention:**
1. **AI suggests, user confirms** — never auto-create subtasks. Present as "Suggested breakdown" with explicit accept/edit/reject
2. **Ground decomposition in user context** — use VectorDB to include similar past tasks/projects in the LLM prompt (RAG for task breakdown)
3. **Allow partial acceptance** — user can accept some subtasks and reject others
4. **Show confidence/reasoning** — "I suggested this because..." gives users basis for evaluation
5. **Track acceptance rates** — if users reject >50% of suggestions, the prompt or model needs tuning
6. **Validate against project constraints** — cross-check generated tasks against known contexts, skills, and dependencies

**Detection:**
- Low acceptance rate of AI suggestions
- Users frequently editing AI-generated subtasks immediately after acceptance
- Subtasks that never get completed (were irrelevant)
- User feedback: "The AI doesn't understand my project"

**Confidence:** HIGH — LLM hallucination is extensively documented; application to task decomposition is a logical extension

---

## Technical Debt Patterns

### TD-1: Single SQLite File for Everything

**The trap:** Starting with one SQLite database for tasks, projects, settings, AI memory, and vector embeddings because "it's simpler."

**Why it's debt:** As the DB grows, you can't sync individual pieces, can't vacuum the vector store without locking everything, and a corruption in the vector index takes down the whole app.

**Prevention:** Separate databases from the start:
- `tasks.db` — core task/project data (small, frequently synced)
- `vectors.db` — embedding storage (large, infrequently synced, rebuildable)
- `settings.db` — user preferences (tiny, rarely changes)
- `ai_memory.db` — AI context/history (medium, append-only)

### TD-2: Tight Coupling Between GTD Workflow and UI

**The trap:** Building the GTD pipeline (Capture → Clarify → Organize → Engage) directly into the widget tree instead of as a separate state machine.

**Why it's debt:** When you want to add the Eisenhower layer, change the clarify flow, or add AI-assisted processing, you're rewriting UI code instead of business logic. GTD is a state machine — model it as one.

**Prevention:** Domain layer with explicit states (InboxItem → ClarifiedItem → OrganizedTask → EngagedTask). UI renders state, doesn't manage it.

### TD-3: Embedding Model Lock-in

**The trap:** Choosing one embedding model (e.g., all-MiniLM-L6-v2, 384 dimensions) and storing vectors without recording which model generated them.

**Why it's debt:** When you switch to a better model (e.g., nomic-embed-text-v1.5, 768 dimensions), all existing embeddings are incompatible. You need to re-embed everything, but you can't if you don't know which vectors are from which model.

**Prevention:** Store model ID and version alongside every embedding. Build a re-embedding migration pipeline from the start. Design vector dimensions as configurable, not hardcoded.

### TD-4: No Offline-First Testing

**The trap:** Developing and testing with always-on internet connectivity, never testing the offline → online transition.

**Why it's debt:** The app claims "local-first" but breaks subtly when going offline (pending LLM requests hang, sync queues overflow, embeddings can't be generated).

**Prevention:** CI pipeline must include "airplane mode" test runs. All LLM calls need timeout + graceful degradation. Embedding generation must queue and retry.

---

## Integration Gotchas

### IG-1: Ollama Availability Is Not Guaranteed

**What breaks:** The app assumes Ollama is running at `localhost:11434` for local LLM fallback. But Ollama might not be installed, might be running a different model than expected, or might be serving another application.

**Prevention:**
- Health-check Ollama on app startup, cache result
- Show clear "local AI unavailable" state (not an error — a mode)
- Let user configure Ollama URL (it might be on another machine)
- List available models from Ollama API, don't assume model availability
- Queue requests when Ollama is temporarily busy (it's single-threaded by default)

### IG-2: BYO API Key UX Is Terrible By Default

**What breaks:** Users must obtain, paste, and manage API keys for OpenAI/Anthropic. Keys get invalidated, rate-limited, or exhausted. The app must handle all these states gracefully.

**Prevention:**
- **Guided setup wizard** with direct links to API key pages
- **Key validation on entry** — make a cheap API call to verify the key works before saving
- **Cost estimation** — show approximate cost per AI operation ("This breakdown will use ~500 tokens, ~$0.002")
- **Rate limit detection** — exponential backoff with user-visible status ("Waiting for API availability...")
- **Key rotation support** — don't assume one key forever
- Store keys in platform secure storage (macOS Keychain, Linux libsecret via `flutter_secure_storage`)

### IG-3: Flutter Desktop Plugin Ecosystem Gaps

**What breaks:** Many Flutter plugins are mobile-first. Platform channels that work on iOS/Android may not have Linux/macOS implementations. You discover this late when a critical feature (e.g., system tray, file picker, notifications) doesn't work on one platform.

**Common gaps on desktop:**
- System tray integration (inconsistent across Linux DEs)
- Native notifications (Linux requires D-Bus/libnotify)
- File drag-and-drop (works differently on Wayland vs X11)
- Keyboard shortcut handling (modifier keys differ macOS vs Linux)
- Window management (multi-window support is newer)

**Prevention:**
- Audit every planned plugin for Linux AND macOS support before committing to it
- Budget for writing platform-specific code via MethodChannels for gaps
- Test all platform integrations in the first milestone, not later

### IG-4: sqlite-vec Extension Loading on Multiple Platforms

**What breaks:** sqlite-vec is a C extension that must be compiled and loaded per-platform. Loading native extensions in Flutter desktop requires platform-specific build configuration. The extension may not load on all Linux distros due to glibc version differences.

**Prevention:**
- Bundle pre-compiled sqlite-vec binaries for each target platform (linux-x64, macos-arm64, macos-x64)
- Test extension loading on oldest supported OS versions
- Have a pure-Dart fallback for basic vector operations (brute-force KNN) when extension fails to load
- Monitor sqlite-vec issue tracker — segfaults on insert (issue #245) and VACUUM not shrinking (issue #220) are still open

---

## Performance Traps

### PT-1: SQLite Locking Blocks Flutter UI

**What goes wrong:** SQLite operations on the main isolate block the UI thread. A complex query or batch insert causes frame drops (>16ms per frame budget at 60fps, >8ms at 120fps). Users see "jank" — stuttering animations, unresponsive buttons.

**Evidence:** Drift documentation explicitly warns: "Since SQLite is a C library, it executes SQL statements synchronously. The thread issuing a statement is blocked during I/O operations."

**Prevention:**
- **Always use `NativeDatabase.createInBackground`** — Drift's background isolate factory
- **Enable WAL mode** — Write-Ahead Logging allows concurrent reads and writes
- **Use read pools** — Drift supports `readPool: 4` for parallel read isolates, preventing long reads from blocking others
- **Batch writes in transactions** — single transaction for multiple inserts, not individual INSERT per task
- **Paginate queries** — never load all tasks into memory. Use `LIMIT`/`OFFSET` or cursor-based pagination

### PT-2: Embedding Generation Blocks Everything

**What goes wrong:** Generating embeddings for semantic search is CPU/GPU-intensive. Running an embedding model (even small ones like all-MiniLM at 80MB) on the main thread freezes the UI. Embedding 1000 tasks on first launch could take minutes.

**Model sizes to budget for:**
- all-MiniLM-L6-v2: ~80MB model, 384 dimensions, fast but lower quality
- nomic-embed-text-v1.5: ~270MB model, 768 dimensions, better quality, slower
- OpenAI text-embedding-3-small: cloud-only, 1536 dimensions, API cost per call

**Prevention:**
- Run embedding generation in a separate Dart isolate or native process
- Embed incrementally: on task creation/edit, not batch
- Queue and throttle: max N embeddings per second to avoid CPU saturation
- Show progress for bulk operations ("Indexing tasks for semantic search... 47/230")
- Make semantic search a progressive enhancement — app works without embeddings, they just make search better

### PT-3: VectorDB Storage Bloat

**What goes wrong:** sqlite-vec doesn't properly reclaim space on deletion. A database with frequent inserts and deletes grows unboundedly. One user reported a 3.7GB database with only 80K rows of 1024-dim vectors (sqlite-vec issue #220).

**Prevention:**
- Use smaller embedding dimensions (384 with MiniLM vs 1536 with OpenAI)
- Implement periodic "rebuild" — copy vectors to new table, drop old, VACUUM
- Set maximum vector count (e.g., 50K tasks before archival)
- Monitor DB file size and warn users proactively
- Consider binary quantization for storage reduction (nomic-embed supports this)

### PT-4: Startup Time with Large Datasets

**What goes wrong:** App loads all task metadata, initializes sync state, checks Ollama availability, and builds UI in `main()`. With 10K+ tasks, startup takes 5+ seconds. Users perceive the app as slow and switch to something else.

**Prevention:**
- **Lazy loading** — show UI shell immediately, load data in background
- **Prioritize visible data** — load only the current view's tasks first
- **Defer AI initialization** — don't health-check Ollama or validate API keys until first AI action
- **Cache last-known state** — restore the previous view from a lightweight cache, then sync with DB
- **Measure and budget** — set a startup time budget (< 2 seconds to interactive) and track it in CI

---

## Security Mistakes

### SM-1: API Keys Stored in Plain Text

**What goes wrong:** API keys for OpenAI/Anthropic stored in a config file, SQLite database, or shared preferences. Anyone with file access (or malware) reads the keys and runs up the user's API bill.

**Prevention:**
- Use `flutter_secure_storage` (v10.0.0, Dec 2025) — uses macOS Keychain, Linux libsecret (via D-Bus secret service)
- **Verify libsecret is available on Linux** — some minimal distros don't have it; provide fallback with encrypted file + master password
- Never log API keys, even in debug mode
- Implement key scoping — if the API provider supports it, use keys with minimal permissions

### SM-2: Local Task Data Unencrypted

**What goes wrong:** All tasks, projects, notes stored as plaintext SQLite. If the device is stolen or compromised, private task data is readable.

**Prevention:**
- SQLCipher for encrypted SQLite (Drift supports it via `encrypted_drift`)
- Encrypt at-rest by default with a key derived from system credentials
- On macOS: leverage FileVault (most users have it on)
- On Linux: document that full-disk encryption is recommended
- Don't encrypt sync files differently than local — same encryption, same keys

### SM-3: LLM Prompts Leak Private Data

**What goes wrong:** Task content sent to cloud LLMs for breakdown/analysis contains private information (client names, project codenames, financial details). This data is now on OpenAI/Anthropic's servers.

**Prevention:**
- **Warn users before first cloud LLM call** — "Your task content will be sent to [provider]. Use local model for private data."
- **Allow per-task AI opt-out** — mark sensitive tasks as "don't send to cloud"
- **Implement local-only mode** — all AI features work with Ollama, cloud is an upgrade not a requirement
- **Strip context** — when possible, anonymize task content before sending to cloud (replace names with placeholders)
- **Show what's being sent** — "The following will be sent to OpenAI: [preview]" before API calls

---

## UX Pitfalls

### UX-1: Eisenhower + GTD Hybrid Creates Cognitive Overload

**What goes wrong:** Users must understand both GTD concepts (inbox, next actions, contexts, someday/maybe, waiting for) AND Eisenhower concepts (urgent/important quadrants). The UI shows both systems simultaneously, overwhelming new users.

**Evidence:** The Eisenhower Matrix is already criticized as "misleading" for standalone use (stephan-voigt.com, Mar 2025). Combining it with GTD's own complexity doubles the cognitive load.

**Prevention:**
- **Progressive disclosure** — start with GTD only. Eisenhower quadrants are a "lens" users can activate, not a default view
- **Context narrows, Eisenhower ranks** — this is the project's core design. Make the UI reinforce this: first pick your context (what CAN you do), then see tasks ranked by Eisenhower (what SHOULD you do)
- **Don't show the 2x2 matrix** — rank tasks as a priority-sorted list within context. The Eisenhower logic drives sort order, but users see a simple prioritized list
- **Default priorities** — new tasks auto-classify as "Important, Not Urgent" (quadrant 2). Only require explicit classification when user engages

### UX-2: Inbox Anxiety

**What goes wrong:** The inbox grows faster than users can process it. The inbox count becomes a source of stress rather than relief. Users avoid opening the app because seeing "47 inbox items" feels overwhelming.

**Prevention:**
- **Don't show inbox count prominently** — or show it as "items to clarify" not "overdue items"
- **AI-assisted bulk clarification** — "Process 5 items" mode where AI suggests organize/action for each
- **Time-boxed processing** — "Spend 5 minutes processing inbox" with a timer
- **Auto-archive old inbox items** — items older than 30 days auto-move to someday/maybe with a notification
- **Zero-inbox celebration** — positive reinforcement when inbox is empty

### UX-3: Context Explosion

**What goes wrong:** Power users create 20+ contexts (@computer-work, @computer-home, @computer-laptop, @phone-iphone, @phone-android...). The context picker becomes unusable. Finding the right context takes longer than doing the task.

**Prevention:**
- **Start with 5 default contexts**, gently discourage proliferation
- **Context suggestions** — AI suggests merging similar contexts
- **Context usage stats** — show which contexts are actually used; suggest archiving unused ones
- **Hierarchical contexts** — @computer with sub-contexts, collapsed by default
- **"Anywhere" context** — for tasks that don't need a specific context (most tasks)

### UX-4: The "Clarify" Step Is Invisible in Most GTD Apps

**What goes wrong:** Most GTD apps jump from Inbox to Organize. The Clarify step ("Is this actionable? If yes, what's the next action? If no, trash/reference/someday?") is the most important part of GTD but is rarely modeled explicitly in software.

**Prevention:**
- Build Clarify as an explicit UI step between Inbox and Lists
- AI-assisted clarification: "This looks like a project with multiple steps. Want me to break it down?"
- Decision tree UI: "Is this actionable?" → Yes/No → branches
- Don't allow items to leave inbox without being clarified (enforce the workflow)

---

## "Looks Done But Isn't" Checklist

These features appear complete after initial implementation but will fail in production:

| Feature | Looks Done When... | Actually Done When... |
|---------|-------------------|----------------------|
| Sync | Two devices see the same tasks | Two devices edit the same task offline, go online, and both changes are preserved or conflicts are shown |
| AI Task Breakdown | LLM returns subtasks | User can accept/reject individual subtasks, AI learns from acceptance patterns, hallucinated tasks are caught |
| Semantic Search | Vector similarity returns results | Results are ranked meaningfully, synonyms work, performance is <200ms for 10K+ tasks, index rebuilds gracefully |
| GTD Pipeline | Tasks move through Inbox → Lists | The Clarify step has an explicit UI, next actions are validated as actionable, contexts filter correctly |
| Offline Mode | App opens without internet | App captures, clarifies, organizes, and completes tasks offline, then syncs cleanly when back online |
| Eisenhower Priority | Tasks have priority labels | Priority affects sort order within context-filtered views, not globally; default priorities are sensible |
| API Key Management | User can paste a key | Key is validated, stored securely, rate limits are handled, key expiry is detected, cost is estimated |
| Linux Support | App launches on Ubuntu | App launches on Fedora, Arch, Ubuntu (X11 and Wayland), handles missing system dependencies gracefully |
| VectorDB | Embeddings are stored and queried | DB size is bounded, VACUUM works, model migration is possible, extension loads on all platforms |

---

## Recovery Strategies

### RS-1: Data Corruption Recovery

**When:** Sync corrupts the database, sqlite-vec segfaults mid-write, iCloud drops a file.

**Strategy:**
1. Keep rolling backups (last 5 DB states, rotated)
2. Implement WAL checkpoint recovery
3. Embeddings are always rebuildable — if vectors.db corrupts, regenerate from tasks.db
4. Store task data in a format that's human-readable as fallback (JSON export always available)
5. Never delete the previous sync state until new state is confirmed written

### RS-2: AI Service Outage

**When:** Cloud LLM provider is down, Ollama crashes, API key is revoked.

**Strategy:**
1. All AI features must be non-blocking — the app works 100% without AI
2. Cache recent AI responses for similar requests
3. Graceful degradation chain: Cloud LLM → Ollama → Cached responses → Manual mode
4. Show status clearly: "AI features temporarily unavailable" (not an error modal)

### RS-3: Performance Degradation

**When:** App gets slow as data grows past 5K, 10K, 50K tasks.

**Strategy:**
1. Implement task archival — completed tasks older than N months move to archive DB
2. Lazy-load everything — virtual scrolling for long lists
3. Background maintenance — VACUUM, re-index, embedding cleanup during idle time
4. Performance budgets in CI — fail the build if startup time exceeds threshold

---

## Pitfall-to-Phase Mapping

| Phase Topic | Likely Pitfall | Severity | Mitigation |
|-------------|---------------|----------|------------|
| Core data model & SQLite setup | TD-1: Single DB file, PT-1: Main-thread SQLite | Critical | Separate DBs from start, background isolates, WAL mode |
| GTD Pipeline (Capture/Clarify/Organize) | CP-3: Trust erosion, UX-4: Invisible Clarify | Critical | Explicit Clarify UI, zero-friction capture, actionable next-action validation |
| Eisenhower integration | UX-1: Cognitive overload | High | Progressive disclosure, Eisenhower as sort-order not as visible matrix |
| Sync infrastructure | CP-1: iCloud data loss, IG-4: Extension loading | Critical | CRDT-based data format, file-per-entity, conflict UI |
| AI task breakdown | CP-4: Hallucination, IG-1: Ollama availability | High | Suggest-not-commit UI, graceful degradation chain |
| VectorDB / semantic search | PT-3: Storage bloat, TD-3: Model lock-in | Medium | Separate vectors.db, model versioning, periodic rebuild |
| API key management | SM-1: Plaintext keys, IG-2: Key UX | High | flutter_secure_storage, validation wizard, cost estimation |
| Linux packaging & distribution | CP-2: Linux stability | High | Multi-distro CI testing, AppImage distribution, crash recovery |
| Performance at scale | PT-2: Embedding blocks UI, PT-4: Slow startup | Medium | Background isolates, lazy loading, startup budget |
| Offline → Online transition | TD-4: No offline testing | Medium | CI airplane-mode tests, queue-and-retry for all network ops |

---

## Sources

### Context7 / Official Documentation (HIGH confidence)
- Flutter Desktop Support docs: https://docs.flutter.dev/platform-integration/desktop
- Flutter macOS deployment: https://docs.flutter.dev/deployment/macos
- Flutter Linux deployment (snapcraft): https://docs.flutter.dev/deployment/linux
- Drift documentation on isolates and WAL: https://github.com/simolus3/drift (via Context7)
- flutter_secure_storage v10.0.0: https://pub.dev/packages/flutter_secure_storage

### Academic / Research Papers (HIGH confidence)
- Borrill, "Why iCloud Fails: The Category Mistake of Cloud Synchronization" (arxiv 2602.19433v2, Feb 2026)
- Schiefer, Litt, Jackson, "Merge What You Can, Fork What You Can't" (MIT CSAIL, PaPoC 2022) — CRDT integrity constraints
- Meta "HalluLens: LLM Hallucination Benchmark" (Apr 2025)

### Flutter Issue Tracker (HIGH confidence)
- flutter/flutter#169470: Linux X11 freezes/crashes on startup
- flutter/flutter#170937: Linux desktop window is blank
- flutter/flutter#178977: Segfault in libflutter_linux_gtk.so (Ubuntu 24.04, P2)
- flutter/flutter#180729: Frequent freezes on Ubuntu 25.10 (P2)
- flutter/flutter#180614: Build failures with Flutter snap on non-Ubuntu

### sqlite-vec Issues (MEDIUM confidence — active development)
- asg017/sqlite-vec#220: VACUUM doesn't shrink after deletions
- asg017/sqlite-vec#245: Segfault on insert into vec0 table

### Community / Industry Sources (MEDIUM confidence)
- State of Flutter 2026 (devnewsletter.com): Impeller status across platforms
- Carlo Zottmann, "iOS iCloud Drive Synchronization Deep Dive" (Sep 2025)
- "Why GTD Fails: 5 Mistakes" (smartremotegigs.com, Jan 2026)
- GTD Episode #321 (gettingthingsdone.com, Jul 2025): App design principles
- "Why All-in-One Productivity Apps Keep Failing" (journalit.app, Feb 2026)
- Addy Osmani, "The reality of AI-Assisted software engineering productivity" (Aug 2025)
- Tonsky, "Local, first, forever" (Jun 2024): Local-first sync patterns
- Holtwick, "Resilient Sync for Local First" (Jun 2024, updated Feb 2025)
- "Running Local LLMs in 2026: Ollama, LM Studio, and Jan Compared" (dev.to, Mar 2026)
- "Failover Strategies for LLM API Dependencies" (grizzlypeaksoftware.com, Feb 2026)
- Embedding model benchmarks: all-MiniLM vs nomic-embed-text comparison (medium.com, Sep 2025)
- Open-source embedding model benchmark of 16 models (aimultiple.com, Jan 2026)
- Obsidian LiveSync corruption: vrtmrz/obsidian-livesync#553
- Joplin sync failures: laurent22/joplin#12777
- Logseq iCloud issues: logseq/logseq#10499
- MoldStud iCloud developer guide (Sep 2025): Timestamp/retry statistics

### Web Search Only (LOW confidence — needs validation)
- "The Eisenhower Matrix is Misleading" (stephan-voigt.com, Mar 2025)
- Various Flutter performance optimization guides (multiple sources, 2025-2026)
