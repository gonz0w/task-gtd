# Phase 4 Context: Sync Infrastructure

**Phase Goal:** Two devices can edit tasks independently (including offline) and converge to a consistent state via file-level sync without any backend server

**Locked constraints (from roadmap/research):**
- CRDT metadata columns (HLC timestamps, device IDs) exist in schema since Phase 1
- File-per-device operation log pattern (Tonsky approach) — never sync raw SQLite
- iCloud Drive (macOS) + Syncthing (Linux) as file transport — no backend server or user accounts
- Auto-resolution only — conflict resolution UI is v2 (ADV-04)
- Separate DB files already exist (tasks.db, settings.db)
- drift_crdt 2.2.x migration limitations — evaluate custom HLC columns on plain Drift as alternative

## Sync Setup & Folder UX

### Activation Timing
- Sync is NOT part of onboarding wizard — onboarding briefly mentions sync exists ("You can sync between devices in Settings")
- Actual setup happens in **Settings > Sync** when user is ready
- App is fully functional without sync enabled

### Folder Selection
- **Auto-detect + manual override**: App auto-detects iCloud Drive (macOS) or common Syncthing folders
- If auto-detection fails, prompt manual folder picker: "No sync folder detected. Pick a folder manually or set up iCloud/Syncthing first."
- No setup guidance/tutorial for iCloud/Syncthing — just the folder picker

### Device Discovery
- **Automatic via manifest.json**: A manifest.json file in the sync folder root lists all registered devices
- New device registers itself in the manifest on sync setup
- Other devices detect new entries on next sync poll — no manual pairing or confirmation required

### Device Identity
- **Auto-named from OS hostname + editable**: Device gets automatic name from OS hostname (e.g., "MacBook-Pro", "arch-desktop")
- User can rename their device in Settings > Sync
- Device name shown in sync log, change attribution, and device list

### Sync Verification
- **Passive verification**: No explicit "test sync" step
- Settings > Sync shows "Last synced: never" until another device's ops appear
- User trusts their iCloud/Syncthing setup is working

### Folder Unavailable
- **Banner warning + local mode**: Non-blocking banner in app: "Sync folder unavailable — working locally"
- App remains fully functional — all ops queued locally
- Ops auto-sync when folder becomes available again

### Disabling Sync
- **Leave files, stop writing**: When user disables sync, stop writing new ops and reading remote ops
- Existing op log files left untouched in the sync folder
- No cleanup prompt or automatic deletion

## CRDT Merge Granularity

### Field-Level Last-Writer-Wins
- **Each column merges independently** via HLC timestamp comparison
- If Device A changes title and Device B changes due date → both changes preserved
- Every field write records its own HLC timestamp for independent merge

### List Ordering
- **Accept interleaving**: If both devices reorder tasks, merge produces an interleaving of both orderings
- Preserves intent from both sides rather than one device winning entirely
- Not guaranteed to match either device's exact ordering, but no data loss

### Delete vs Edit Conflict
- **Configurable, default: delete wins**: User can choose in Settings whether deletes or edits take priority
- Default is "delete wins" — deletion is final even if another device edited the task
- Alternative setting: "edit wins" — edits resurrect tombstoned items
- Soft delete (tombstone) mechanism required to support both modes

### Sync Scope
- **Everything syncs**: Tasks, projects, areas, contexts, tags, subtasks, recurring rules, AND settings
- Full data parity between devices — user expects the same app state everywhere
- Settings sync means theme, sidebar state, etc. are consistent across devices

### Subtask Merge
- **Union merge**: Adding subtasks is a non-conflicting operation
- If Device A adds subtask X and Device B adds subtask Y → both appear
- Subtask completion status and content use field-level LWW independently

### Clock Skew
- **Standard HLC self-correcting**: When receiving a remote timestamp ahead of local clock, advance local HLC to match
- No explicit skew detection, warnings, or rejection of future timestamps
- Standard HLC algorithm handles moderate clock differences naturally

### Change Attribution
- **Visible in detail panel**: Track which device made each change in metadata
- Show "Last modified by [Device Name]" in the task detail panel
- Helps users understand why something changed after sync

## Sync Visibility & Feedback

### Status Indicator
- **Subtle icon in sidebar footer**: Small icon at bottom of sidebar
  - Green check: synced (all caught up)
  - Spinning/arrows: syncing in progress
  - Orange warning: sync issue (click for details)
- Always visible when sidebar is expanded

### Sync Icon Interaction
- **Popover with details**: Clicking sync icon opens a small popover showing:
  - Last sync timestamp
  - Connected devices list
  - Recent sync activity summary
  - "Sync now" manual trigger button

### Polling Frequency
- **File system watcher + fallback poll**: Use OS file system events (inotify on Linux, FSEvents on macOS) for near-instant change detection
- Fallback poll every 30-60 seconds in case file system events are missed
- Immediate sync attempt when app gains focus

### Incoming Changes
- **Badge on sync icon**: When changes arrive from another device, the sync status icon briefly shows a count badge (e.g., "3")
- No toast, snackbar, or other interruption
- Badge clears after a few seconds or when user clicks the icon

### Error Visibility
- **Icon change only**: Sync status icon turns orange/red on error
- User clicks the icon to see error details in the popover
- No banner, toast, or blocking dialog for sync errors
- Errors also logged in sync activity log

### Sync Activity Log
- **Detailed log in Settings > Sync**: Full log with per-entity changes
  - "Task 'Buy groceries' updated by MacBook Pro at 3:42 PM"
  - Searchable/filterable
  - Enough detail for users to understand what synced and debug issues

### Initial Sync Progress
- **Progress indicator**: Show "Syncing: 47/230 items..." or progress bar during first-time sync on a new device
- User knows how long to wait and that progress is being made
- Regular incremental syncs are too fast to need progress display

## Operation Log Lifecycle

### Op Log Chunking
- **Time-based rotation**: Create a new op log file at regular time intervals (e.g., hourly or daily)
- Regardless of how many operations are in the current file
- File naming by timestamp for easy chronological ordering

### Snapshot Strategy
- **Threshold-based**: Create a snapshot when total op log size exceeds a threshold (e.g., >10MB of accumulated ops)
- Snapshot is a full state dump — complete database state at a point in time
- Snapshot replaces the need to replay all preceding ops

### New Device Bootstrap
- **Latest snapshot + replay**: New device loads the most recent snapshot, then replays only ops created after the snapshot
- Fast bootstrap regardless of how long the sync folder has been in use
- No need to replay months of operation history

### Op Log Pruning
- **Prune with grace period**: After creating a snapshot, delete op logs older than N days (e.g., 30 days)
- Grace period gives offline devices time to come back online and catch up
- If a device is offline longer than the grace period, it bootstraps from the latest snapshot instead

## Deferred Ideas

None identified during discussion — all topics stayed within phase scope.

## Open Questions for Research

1. What's the optimal time interval for op log rotation (hourly vs daily)?
2. What size threshold triggers snapshot creation?
3. What grace period before pruning old op logs (30 days? 7 days?)?
4. How to implement fractional/interleaved list ordering for concurrent reorders?
5. Best approach for file system watching on both Linux (inotify) and macOS (FSEvents) in Flutter/Dart?
6. drift_crdt vs custom HLC columns on plain Drift — which approach for this specific op-log pattern?
7. How to efficiently implement union merge for subtasks while maintaining sort order?
8. iCloud Drive auto-detection: what path/API to check on macOS?
