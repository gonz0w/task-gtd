# Pitfalls Research

**Domain:** Adding Weekly Review + Visual Polish to Existing Flutter GTD App
**Researched:** 2026-03-07
**Confidence:** HIGH (based on deep codebase analysis of 34 files with hardcoded AppColors, 23 files with isDark branching, 28 animation call sites, existing CRDT sync across 7 tables, and extensive GTD methodology research)

<pitfalls_compact>
**Top pitfalls:**
1. **Theme change cascade breaks existing widgets** — Use golden tests as baseline before ANY color/spacing changes; modify AppTheme, not individual widgets (Phase: Visual Polish)
2. **Weekly Review reads stale provider data across 5 GTD lists** — Build review-specific aggregate providers, not reuse page-level ones; test with concurrent sync (Phase: Weekly Review)
3. **Visual polish "one more tweak" syndrome** — Define done-criteria per widget BEFORE starting; time-box polish to prevent scope creep into rewrite (Phase: Visual Polish)
4. **Animation performance diverges Linux vs macOS** — Linux uses Skia (not Impeller); test animations on BOTH platforms; avoid GPU-heavy effects (Phase: Visual Polish)
5. **Weekly Review wizard state lost on navigation/sync** — Use dedicated Riverpod notifier with persistence, not ephemeral widget state; undo stack must not clear during review (Phase: Weekly Review)

**Tech debt traps:**
- 74 hardcoded AppColors references in task_detail_panel.dart alone — don't "fix" all of them at once
- isDark() ternary pattern repeated 63+ times across 23 files — refactoring this mid-polish creates merge hell
- TaskRow has SingleTickerProviderStateMixin already; adding more animations requires TickerProviderStateMixin upgrade

**"Looks done but isn't" checks:**
- Weekly Review: verify it works when inbox has 0 items AND when it has 200
- Weekly Review: verify CRDT sync mid-review doesn't crash the wizard
- Page transitions: verify keyboard shortcuts still work during/after transitions
- Theme changes: verify dark mode AND light mode after every change
- Animation polish: verify on Linux (Skia) not just macOS (Impeller)
- Completion effects: verify existing task_row completion animation still works after polish
</pitfalls_compact>

---

## Critical Pitfalls

### Pitfall 1: Theme Change Cascade — Touching AppColors Breaks Everything

**What goes wrong:** Modifying colors, spacing, or component themes in `AppTheme` or `AppColors` causes unintended visual regressions across 34 files and hundreds of widgets. A "simple" border radius change to cards ripples through task rows, detail panels, sidebar items, search results, capture dialogs, and the clarify workflow. The developer thinks they changed one thing; they actually changed 30.

**Why it happens:** The app has two parallel theming paths that fight each other:
1. **FlexColorScheme** generates full `ThemeData` in `app_theme.dart` (371 lines of theme overrides)
2. **Direct `AppColors` references** hardcoded in 34 widget files (490+ individual references)
3. **`AppColors.isDark(context)` ternary branches** in 23 files (63+ branch points)

When you change the FlexColorScheme config, it updates the `ThemeData` — but widgets using `AppColors.textPrimary` directly bypass the theme entirely. When you change `AppColors.textPrimary`, you change it in all 34 files simultaneously. There's no way to scope a change.

**How to avoid:**
1. **Capture golden test baselines** for every existing page/widget BEFORE any theme work. Run goldens on both light and dark mode, both macOS and Linux.
2. **Never change `AppColors` values directly** — they are the canonical palette. Instead, add new semantic tokens via `ThemeExtension<T>` if you need new colors.
3. **Work top-down from AppTheme**, not bottom-up from widgets. Change the `FlexSubThemesData` config (border radius, elevation, etc.) and let Flutter propagate. Only touch individual widgets for truly custom styling.
4. **Do one component category at a time** (all buttons, then all cards, then all inputs) — never mix categories in a single commit.
5. **Test dark mode after EVERY change** — the `isDark` branching means a fix in light mode can break dark mode silently.

**Warning signs:** "It looks fine on my machine" (tested one theme mode on one platform), QA finding color inconsistencies in screenshots.

**Phase to address:** Visual Polish — must be the FIRST step (capture baselines before changing anything)

---

### Pitfall 2: Weekly Review Reads Stale Data During Multi-Step Wizard

**What goes wrong:** The weekly review wizard walks through 5 GTD lists (Inbox → Next Actions → Projects → Someday/Maybe → Waiting For). If the user takes 30+ minutes to complete the review, the underlying data changes — tasks sync from another device, due dates arrive, deferred tasks become available. The wizard shows stale data, and actions taken during the review conflict with the real state.

**Why it happens:** The existing pages (SomedayPage, WaitingForPage, etc.) each have their own Riverpod providers (`somedayTasksProvider`, `waitingForTasksProvider`). If the review wizard creates its own providers or snapshots data at review-start, those snapshots go stale. If it reuses the page providers, the wizard state can shift under the user as sync events arrive.

**Evidence from codebase:**
- `SyncOrchestrator` runs periodic import every 30 seconds (line 293)
- `ChangesetEngine.mergeChangeset()` runs in a single DB transaction — it can insert/update/skip rows that the review wizard is currently displaying
- The 7 synced tables include tasks, projects, areas — all entities the review touches

**How to avoid:**
1. **Use live Riverpod providers, not snapshots** — the review should show current state, not frozen state. If a task gets completed on another device during review, the wizard step count should update.
2. **Build review-specific aggregate providers** that combine all 5 lists with review metadata (reviewed/not-reviewed flags). Don't try to reuse `somedayTasksProvider` directly in the wizard — wrap it.
3. **Handle the "list changed mid-step" case explicitly** — if the user is reviewing Someday items and sync adds 3 more, show them with a "New since review started" indicator, don't silently append.
4. **Never batch-write review progress** — persist each "reviewed" decision immediately. If the app crashes at step 3 of 5, steps 1-2 should be saved.
5. **Test with sync running** — simulate a sync event arriving during each wizard step.

**Warning signs:** Review wizard showing different counts than the sidebar badges, user reviewing an item that was already completed on another device.

**Phase to address:** Weekly Review

---

### Pitfall 3: Animation Performance Diverges Between Linux (Skia) and macOS (Impeller)

**What goes wrong:** Animations that run smoothly on macOS (Impeller rendering engine) stutter or jank on Linux (Skia rendering engine). The developer builds and tests on macOS, ships, and Linux users report "laggy" animations. This is especially problematic for page transitions and list animations that involve many simultaneous widgets.

**Why it happens:**
- **macOS uses Impeller** (pre-compiled shaders, no runtime shader compilation jank)
- **Linux uses Skia** (still the default in 2026 per State of Flutter report; Impeller thread merge landed on macOS/Windows with Linux coming later)
- Skia compiles shaders at runtime on first use, causing "first-run jank" for new animation types
- The Great Thread Merge (Flutter 3.29+) reduced latency on macOS but isn't available on Linux yet
- The app already has 28 animation call sites — adding page transitions and list animations could push Skia past its budget on Linux

**Evidence:**
- State of Flutter 2026: "Impeller is default on iOS and Android API 29+. Skia remains on Linux (and web)."
- Flutter 3.35 merges threads on macOS and Windows, "with Linux coming at a later date"
- Existing `task_row.dart` has a 1200ms multi-phase animation (checkbox scale → flash → slide out) with `SingleTickerProviderStateMixin` — adding page transitions means multiple concurrent AnimationControllers

**How to avoid:**
1. **Test every animation on Linux first, macOS second** — Skia is the harder target. If it's smooth on Skia, Impeller will be fine.
2. **Use implicit animations** (`AnimatedContainer`, `AnimatedOpacity`, `AnimatedSize`) over explicit ones where possible — they're simpler and have fewer jank vectors.
3. **Keep page transitions under 300ms** — longer transitions are more likely to drop frames.
4. **Avoid opacity-based animations on large subtrees** — `Opacity` widget forces offscreen compositing on Skia. Use `FadeTransition` (which is already used in the codebase) or `AnimatedOpacity`.
5. **Profile with `flutter run --profile`** on Linux — DevTools Timeline view shows frame budget violations.
6. **Don't animate during list rebuilds** — if a task list is rebuilding from a Riverpod provider change, don't also run a page transition. Sequence them.
7. **Batch list item animations** — when showing staggered entry animations for list items, limit to 5-10 visible items, not the entire list.

**Warning signs:** Animation DevTools showing frames >16ms on Linux, "first-run" stutter that disappears after shader warm-up.

**Phase to address:** Visual Polish — must be validated on Linux throughout, not just at the end

---

### Pitfall 4: Weekly Review Wizard State Management — Ephemeral State Gets Lost

**What goes wrong:** The wizard (multi-step review flow) stores progress as widget-level `State` — current step index, which items have been reviewed, notes added during review. When the user navigates away (to check a project detail, handle a capture notification, or the app resizes), the wizard state resets. User loses 20 minutes of review progress.

**Why it happens:** Multi-step flows in Flutter are notoriously fragile. The codebase uses `StatefulShellRoute.indexedStack` which preserves navigation state per branch, but the review wizard would be a new branch/overlay. Common mistakes:
1. Using `StatefulWidget` for wizard state instead of a state management solution
2. Using `AutoDisposeAsyncNotifier` which disposes when all listeners are removed (navigating away = disposed)
3. Not persisting in-progress review state to the database

**Evidence from codebase:**
- `ShellPage` uses `StatefulShellRoute.indexedStack` (13 branches) — adding a review branch works but switching away disposes state unless using `indexedStack`
- UndoService uses a `Queue<UndoAction>` in memory — review actions pushed to undo must survive navigation
- Quick capture dialog is an overlay that appears over any page — if user captures during review, the review must survive underneath

**How to avoid:**
1. **Use a non-auto-dispose Riverpod `Notifier`** for review state — `@Riverpod(keepAlive: true)` ensures the notifier survives navigation.
2. **Persist review progress to the database** — a `review_sessions` table or a settings key. If the app crashes at step 4/5, restart from step 4.
3. **Add the review as a new StatefulShellBranch** in the router, not as a dialog or overlay — `indexedStack` will preserve its state when switching to other branches.
4. **Guard the undo stack** — review mutations (marking items reviewed, moving tasks) should be undoable, but clearing the undo stack during review would lose pre-review undo history.
5. **Test the interrupt scenario** — open review, switch to Inbox, capture a task, switch back. Review state must be intact.

**Warning signs:** "My review progress disappeared" bug reports, review widget rebuilding from step 1 when returning to it.

**Phase to address:** Weekly Review

---

### Pitfall 5: Visual Polish Scope Creep — "One More Tweak" Syndrome

**What goes wrong:** Visual polish is unbounded work. Every widget "could look a little better." The team starts with "add page transitions" and ends up rewriting the sidebar, redesigning the task row, overhauling the detail panel, and refactoring the color system. The milestone takes 3x longer than planned because "polish" has no natural stopping point.

**Why it happens:** Unlike feature work (which has a clear "it works or it doesn't" finish line), visual work is subjective. Each improvement reveals adjacent imperfections. The Wunderlist-inspired aesthetic goal is aspirational but not measurable — when is the app "warm enough"?

**Evidence from codebase:**
- `task_detail_panel.dart` is 639+ lines with 74 AppColors references — "polishing" this one file could take days
- The sidebar (`sidebar.dart`) has 605+ lines with 27 AppColors references and 3 AnimatedContainers — any spacing change cascades
- 23 files have isDark ternary branching — "fixing the pattern" is a refactor, not polish

**How to avoid:**
1. **Write explicit done-criteria BEFORE starting each polish task** — "Page transitions: Hero transition on sidebar nav, 200ms FadeTransition between pages, done when 3 page switches animate smoothly in both themes."
2. **Time-box each widget's polish** — 2 hours max per widget. If it needs more, it's a refactor, not polish.
3. **Create a reference screenshot grid** — screenshot every page in both themes before and after. If it looks better in both, ship it. Don't iterate forever.
4. **Don't refactor the color system during polish** — the AppColors direct-reference pattern is tech debt, but fixing it is not polish. Document it as future work.
5. **Ship polish in small PRs, each independently revertable** — don't batch all visual changes into one massive commit.

**Warning signs:** PR descriptions that say "also cleaned up..." or "while I was there I...", polish taking longer than the weekly review feature.

**Phase to address:** Visual Polish — define scope constraints before starting

---

## Moderate Pitfalls

### Pitfall 6: Keyboard Shortcuts Break During/After Page Transitions

**What goes wrong:** The existing keyboard shortcuts (`Ctrl+N`, `Ctrl+K`, `1-6` navigation, `D` complete, `M` move, `Backspace` delete) stop working intermittently after page transitions are added. Some shortcuts fire on the wrong page, or don't fire at all during an animation.

**Why it happens:** The `ShellPage` registers shortcuts via `CallbackShortcuts` + `Focus.onKeyEvent` (shell_page.dart). Page transitions introduce intermediate widget states where focus is lost or trapped. The `_isEditingText()` guard may fail to detect text fields in transitioning pages, allowing bare-key shortcuts to fire during text input.

**How to avoid:**
1. **Test every keyboard shortcut after every page transition change** — create a manual test checklist or automated integration test.
2. **Ensure focus returns to the correct widget after transitions complete** — use `FocusScope` callbacks.
3. **Don't animate focus-receiving widgets** — if a text field is being animated, focus events can be swallowed.
4. **Keep the existing `Focus.onKeyEvent` handler at the shell level** — don't move it into animated page wrappers.

**Warning signs:** Shortcuts working on first visit but not on second, `Ctrl+N` not working after switching tabs.

**Phase to address:** Visual Polish — page transitions

---

### Pitfall 7: Weekly Review Touches Too Many Entities — Blast Radius Problem

**What goes wrong:** The weekly review needs to read and potentially modify items across ALL data entities: tasks (multiple statuses), projects (check next actions, check completion), areas (review scope), someday/maybe (reactivate or archive), waiting for (follow up or drop). A bug in the review's mutation logic can corrupt data across the entire app.

**Why it happens:** The review is the only feature that crosses all entity boundaries. Every other page in the app is scoped to one entity type or one status. The review's aggregate queries touch the same repositories used by all other pages — shared mutable state.

**Evidence from codebase:**
- 7 tables synced by CRDT: areas → projects → contexts → tags → tasks → subtasks → task_tags
- Each review step queries different providers: `somedayTasksProvider`, `waitingForTasksProvider`, `projectListProvider`, inbox via `taskListProvider`
- Mutation calls go through `taskMutationsProvider`, `clarifyMutationsProvider` — same notifiers used by the main app

**How to avoid:**
1. **Review should READ from existing providers but WRITE through a dedicated review mutations notifier** — this creates an audit trail and allows review-specific undo.
2. **Each review action should be individually undoable** — don't batch all review actions into one mega-undo.
3. **Write integration tests for the review that verify data integrity across all 7 tables** after a complete review cycle.
4. **Add defensive queries** — if the review tries to modify a task that was deleted by sync, handle the "row not found" case gracefully.

**Warning signs:** Tasks changing status unexpectedly after a review, undo after review restoring wrong state.

**Phase to address:** Weekly Review

---

### Pitfall 8: CRDT Sync During Weekly Review Creates Race Conditions

**What goes wrong:** The user is doing a weekly review on Device A. Device B makes changes (completing tasks, adding projects). SyncOrchestrator imports changes every 30 seconds. The review wizard's displayed data becomes inconsistent — a task the user just marked "reviewed" gets updated by sync, the project list shifts, counts change mid-step.

**Why it happens:** The `SyncOrchestrator.importChanges()` method modifies the underlying database, which triggers Drift's reactive streams, which updates Riverpod providers, which rebuilds widgets — including the review wizard's views.

**How to avoid:**
1. **Don't pause sync during review** — users should see current data, not stale snapshots.
2. **Track review progress by entity ID, not by list position** — if sync inserts items, the review marks them as "not yet reviewed" and the count adjusts.
3. **Show a subtle indicator when sync changes affect the current review step** — "3 new items added since review started."
4. **Test with simulated sync events during each wizard step** — specifically test: task deleted by sync, project added by sync, task status changed by sync.

**Warning signs:** Review step counts don't match sidebar badge counts, reviewed items reappearing as unreviewed.

**Phase to address:** Weekly Review

---

### Pitfall 9: Adding Animations to TaskRow Conflicts with Existing AnimationController

**What goes wrong:** `TaskRow` already has a `SingleTickerProviderStateMixin` with a complex 1200ms completion animation (checkbox scale → background flash → slide out). Adding new animations (hover effects, entry animations, polish effects) to TaskRow requires upgrading to `TickerProviderStateMixin` (multiple tickers), which can introduce performance issues with hundreds of rows in a list.

**Why it happens:** `SingleTickerProviderStateMixin` only supports one `AnimationController`. The existing completion animation uses it. Any additional animation needs its own controller, requiring the `TickerProviderStateMixin` upgrade. But with 50+ task rows on screen, having multiple active tickers per row multiplies the render cost.

**How to avoid:**
1. **Don't add per-row animation controllers for list animations** — use the list's parent widget for staggered entry animations, not individual row widgets.
2. **If TaskRow needs a second animation**, upgrade to `TickerProviderStateMixin` but ensure idle rows have no active controllers (create controllers lazily).
3. **Use implicit animations** for hover effects — `AnimatedContainer` for background color changes, not `AnimationController`.
4. **Profile list scrolling** after changes — 50+ rows with active tickers can drop below 60fps on Linux/Skia.

**Warning signs:** Scroll jank in task lists after adding animations, memory usage growing with list length.

**Phase to address:** Visual Polish — list animations

---

### Pitfall 10: Hardcoded Light-Mode Colors in Existing Widgets

**What goes wrong:** Several widgets use hardcoded light-mode colors without the `isDark` check. During visual polish, fixing these in some files but not others creates a patchwork where some widgets respect dark mode properly and others don't — worse than the current consistent (but sometimes wrong) state.

**Evidence from codebase:**
- `SomedayPage` header uses `AppColors.textPrimary` without `isDark` check (line 37) — works in light mode, wrong in dark mode
- `_SomedayInlineAdd` uses `AppColors.textPrimary` and `AppColors.textHint` hardcoded (lines 268, 275)
- Similar patterns in `LogbookPage`, `WaitingForPage`, and several other widgets
- These widgets likely "look okay" in dark mode because `textPrimary` (0xFF2C2C2C) is close enough to `darkTextPrimary` (0xFFF0EBE5) that it's only noticeable on careful inspection

**How to avoid:**
1. **Don't partially fix the isDark pattern** — either fix all instances in a file or none. Partial fixes are worse than the status quo.
2. **Consider using `Theme.of(context).textTheme.bodyMedium?.color` instead of `AppColors` direct references** — this automatically respects the current theme mode.
3. **If you do fix isDark patterns, do it as a dedicated "dark mode audit" step** with before/after screenshots of every page in dark mode.
4. **Don't combine dark-mode fixes with other visual changes** — isolate the variable.

**Warning signs:** Dark mode screenshots showing mixed warm-white and dark-gray text on the same page.

**Phase to address:** Visual Polish — as a dedicated dark mode audit, not mixed with other polish

---

## UX Pitfalls

| Pitfall | User Impact | Better Approach |
|---------|-------------|----------------|
| Weekly Review takes too long (30+ min) | Users skip it, system decays | Time-box each step (5 min default), show progress bar, allow "skip step" |
| Review wizard feels like a chore | Users dread it, avoid the feature | Make it satisfying — show stats ("You completed 12 tasks this week!"), celebration on completion |
| "Get Clear" step is confusing | Users don't understand inbox processing vs. review processing | Label as "Empty your inboxes" with explicit count, not abstract GTD jargon |
| Dashboard mode shows too much data | Information overload, users don't know where to start | Progressive disclosure — summary cards first, expandable detail on tap |
| Review forces sequential steps | Power users feel constrained | Allow step skipping and reordering while tracking what's been reviewed |
| Someday/Maybe review is boring | Users rubber-stamp everything | Show how long items have been on the list, suggest archival for old items |
| Visual polish makes app feel "different" | Existing users disoriented by changed familiar UI | Polish incrementally, keep spatial layout identical, only change aesthetics |
| Page transitions feel slow | Desktop users expect instant navigation | Keep transitions ≤200ms, allow keyboard nav to bypass transitions |
| Completion celebration too intrusive | Power users annoyed by delay | Make celebration duration configurable, respect "reduced motion" system preference |

---

## "Looks Done But Isn't" Checklist

- [ ] **Weekly Review wizard**: verify it survives app minimize + restore (Linux window manager edge case)
- [ ] **Weekly Review wizard**: verify it works when a GTD list is empty (0 Someday items = step auto-skips or shows "all clear")
- [ ] **Weekly Review wizard**: verify it works with 200+ inbox items (doesn't load all into memory, paginates)
- [ ] **Weekly Review dashboard**: verify counts match sidebar badge counts exactly (shared providers, not duplicate queries)
- [ ] **Weekly Review**: verify Ctrl+Z undo works for actions taken DURING the review
- [ ] **Weekly Review**: verify CRDT sync mid-review doesn't crash or lose review progress
- [ ] **Page transitions**: verify Ctrl+N quick capture still works during a page transition animation
- [ ] **Page transitions**: verify pressing 1-6 navigation shortcuts rapidly doesn't queue/overlap transitions
- [ ] **Page transitions**: verify transitions work with indexedStack (each branch preserved, not rebuilt)
- [ ] **Theme changes**: verify in BOTH light and dark mode after every single change
- [ ] **Theme changes**: verify high-contrast text remains readable (WCAG AA) in both themes
- [ ] **List animations**: verify scrolling 100+ tasks stays ≥60fps on Linux (Skia renderer)
- [ ] **Completion effects**: verify existing TaskRow completion animation (1200ms, checkbox → flash → slide) still works unchanged
- [ ] **Sidebar polish**: verify collapsible sidebar still animates correctly after visual changes
- [ ] **Dark mode audit**: verify every page in dark mode — look for warm-white text on warm-white background (same-on-same)
- [ ] **Spacing consistency**: verify detail panel AnimatedSize sections still expand/collapse smoothly after spacing changes

---

## Pitfall-to-Phase Mapping

| Pitfall | Prevention Phase | Verification |
|---------|-----------------|-------------|
| P1: Theme cascade breaks widgets | Visual Polish (first step) | Golden test baselines captured before any changes; goldens pass after each component category |
| P2: Weekly Review stale data | Weekly Review | Integration test: start review, trigger sync, verify data updates |
| P3: Animation Linux vs macOS | Visual Polish (throughout) | Every animation tested on Linux + macOS; DevTools frame budget check |
| P4: Wizard state lost on navigation | Weekly Review | Test: open review → switch to inbox → capture task → return to review → state intact |
| P5: Visual polish scope creep | Visual Polish (planning) | Written done-criteria per widget; time-box enforced; no "also cleaned up" PRs |
| P6: Keyboard shortcuts break | Visual Polish (page transitions) | Full shortcut matrix test after each transition change |
| P7: Review blast radius | Weekly Review | Integration test: complete full review, verify all 7 tables have consistent data |
| P8: CRDT sync race during review | Weekly Review | Test: simulated sync during each wizard step; counts remain accurate |
| P9: TaskRow animation conflict | Visual Polish (list animations) | Scroll performance profile: 100+ rows, 60fps minimum on Linux |
| P10: isDark patchwork | Visual Polish (dark mode audit) | Before/after dark mode screenshots of every page |

---

## Sources

### Codebase Analysis (HIGH confidence)
- `lib/core/theme/app_theme.dart`: 371 lines, FlexColorScheme v8.2.0 configuration with extensive `copyWith` overrides
- `lib/core/theme/colors.dart`: 122 lines, 40+ static color constants with light/dark variants
- `lib/features/tasks/presentation/widgets/task_row.dart`: 907 lines, SingleTickerProviderStateMixin, 1200ms completion animation
- `lib/core/sync/sync_orchestrator.dart`: 341 lines, 30-second periodic sync, FileSystemEvent watcher
- `lib/core/sync/changeset_engine.dart`: 283 lines, 7-table CRDT merge in dependency order
- `lib/core/routing/app_router.dart`: 208 lines, 13 StatefulShellBranches
- 34 files reference AppColors directly; 23 files use isDark() branching; 28 animation call sites

### Flutter Platform Status (HIGH confidence)
- State of Flutter 2026 (devnewsletter.com): "Impeller is default on iOS and Android API 29+. Skia remains on Linux."
- Flutter 3.35/3.41: Thread merge on macOS/Windows, "Linux coming at a later date"
- Flutter 3.29+: Great Thread Merge reduced frame rendering latency by 1-2ms (macOS/Windows only)

### GTD Weekly Review (HIGH confidence)
- "The GTD Weekly Review" (downloadchaos.com): Survey of 127 GTD users — 78% who do weekly reviews succeed vs 12% who skip
- "GTD Weekly Review Checklist" (smartremotegigs.com, Jan 2026): Pro review = 45-60 min, defined steps, not guilt-driven
- GTD Episode #314 (gettingthingsdone.com): David Allen's 11-step weekly review process
- Super Productivity blog: "Those who abandon GTD typically don't fail at capturing or organizing — they stop reviewing"

### Flutter Animation Performance (MEDIUM confidence — WebSearch verified)
- "How to Achieve Smooth, High-Performance Animations in Flutter" (digia.tech, Nov 2025): 16.67ms frame budget, rebuild patterns
- "Flutter Performance Deep Dive" (niwat tongkan, Feb 2026): Widget rebuild fixes, AnimationController memory leaks
- "Stop Doing These Flutter Performance Mistakes (2026 Edition)" (medium.com, Jan 2026): const constructors, repaint boundaries

### Visual Regression Testing (MEDIUM confidence)
- "Flutter Golden Tests" (solguruz.com, Nov 2025): Catch visual bugs before users, baseline comparison methodology
- "Golden Tests with Dynamic Themes and Layouts" (vibe-studio.ai, Oct 2025): Deterministic golden tests for theme/layout variations
- "Visual Regression Testing: Catch UI Bugs Before Users Do" (medium.com, Feb 2026): Pixel-level comparison in CI

### Multi-Step Form State in Flutter (MEDIUM confidence)
- "How I Handle Complex Form State in Flutter" (medium.com, Jan 2026): Multi-step forms lose state on navigation, Riverpod solution
- "Beyond the Empty Build: Evolving Riverpod Architecture" (shtein.me, Jan 2026): Notifier state management patterns for complex workflows
