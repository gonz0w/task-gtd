# Project Research Summary

**Project:** TaskGTD v1.1 — Weekly Review + Visual Polish
**Domain:** GTD Weekly Review + Visual Polish (Flutter Desktop)
**Researched:** 2026-03-07
**Confidence:** HIGH

<compact_summary>
**Summary:** TaskGTD v1.1 adds GTD's missing Reflect stage via a guided 5-step weekly review wizard with dashboard overview, and elevates the entire app's visual quality with warm component styling, page transitions, list animations, and completion effects. All required foundation views (Inbox, Next Actions, Projects, Waiting For, Someday/Maybe) are already built — the review wraps them, and visual polish cross-cuts them.

**Recommended stack additions:** flutter_animate ^4.5.2, animations ^2.1.1, fl_chart ^1.1.1, confetti ^0.8.0, percent_indicator ^4.2.5, gap ^3.0.1

**Architecture:** New `lib/features/review/` module with Riverpod state machine + Drift persistence; cross-cutting `lib/core/animations/` and `lib/core/theme/` extensions for visual polish — no structural changes to existing architecture.

**Top pitfalls:**
1. **Theme change cascade breaks 34 files** — Capture golden test baselines before ANY changes; modify AppTheme top-down, not individual widgets
2. **Weekly Review reads stale data across 5 GTD lists** — Build review-specific aggregate providers with live Riverpod streams; persist each step immediately
3. **Animation performance diverges Linux (Skia) vs macOS (Impeller)** — Test on Linux first; keep transitions ≤300ms; batch list stagger to ≤10 items

**Suggested phases:**
1. Phase 6: Component Warmth + Spacing Foundation
2. Phase 7: Animated Transitions + Completion Effects
3. Phase 8: Weekly Review Core (Wizard + Dashboard)
4. Phase 9: Review Enhancements + Final Polish

**Confidence:** HIGH | **Gaps:** Customizable review checklist deferred; exact wizard step UX needs design iteration during build
</compact_summary>

## Executive Summary

TaskGTD v1.1 delivers two tightly coupled capabilities: GTD's Reflect stage (the weekly review) and a visual polish pass that elevates the app from functional to delightful. Research confirms these are the right next step — David Allen calls the weekly review "the critical success factor" for GTD, and 78% of GTD users who do weekly reviews succeed versus 12% who skip them. The visual polish is equally strategic: the app's existing Material aesthetic feels clinical compared to benchmarks like Things 3 and Wunderlist, and the review wizard is the highest-visibility new feature to showcase improved visual quality.

The technical approach is low-risk. All five GTD lists the review needs (Inbox, Next Actions, Projects, Waiting For, Someday/Maybe) are already built as functional views. The review wizard wraps them with a Riverpod state machine and Drift persistence. Visual polish leverages Flutter's existing animation system augmented by 6 well-maintained packages (flutter_animate, animations, fl_chart, confetti, percent_indicator, gap) adding ~270KB total. No structural architecture changes are needed — just a new feature module and cross-cutting theme/animation extensions.

The primary risks are: (1) theme changes cascading across 34 files with hardcoded AppColors references, mitigated by golden test baselines and top-down ThemeData changes; (2) stale data during the multi-step review wizard when CRDT sync runs every 30 seconds, mitigated by live Riverpod providers with review-specific wrappers; and (3) animation performance diverging between macOS (Impeller) and Linux (Skia), mitigated by testing on Linux first and keeping transitions under 300ms.

## Key Findings

### Recommended Stack Additions

| Package | Version | Purpose | Impact |
|---------|---------|---------|--------|
| **flutter_animate** | ^4.5.2 | Declarative animation effects: list stagger, fade, scale, shimmer | ~50KB, 4.1k likes, gskinner quality |
| **animations** | ^2.1.1 | Material motion page transitions (SharedAxisTransition, FadeThroughTransition) | ~30KB, official Flutter team |
| **fl_chart** | ^1.1.1 | Dashboard charts (pie, bar) for weekly review statistics | ~150KB, 7.0k likes |
| **confetti** | ^0.8.0 | Task/review completion celebration effects | ~20KB, lightweight |
| **percent_indicator** | ^4.2.5 | Circular/linear progress for review wizard step completion | ~15KB |
| **gap** | ^3.0.1 | Semantic spacing in Flex layouts, replacing verbose SizedBox patterns | ~5KB |

**Already available (no new deps needed):** Flutter built-in Stepper (wizard flow), go_router CustomTransitionPage (route transitions), AnimatedContainer/Switcher/Opacity (implicit animations), flex_color_scheme ThemeExtensions (warmth tokens).

**Explicitly avoid:** Lottie/Rive (heavy runtime, overkill for UI polish), simple_animations (overlaps flutter_animate), wizard_stepper/flutter_wizard (immature, wrong state management), motor (unnecessary abstraction).

### Expected Features

**Must-Have (table stakes):**
- Guided 5-step weekly review wizard (Empty Inbox → Review Next Actions → Review Projects → Review Waiting For → Review Someday/Maybe)
- Review progress indicator (step X of 5, estimated time)
- Dashboard/overview mode (system health at a glance: stale projects, inbox count, orphaned tasks)
- Page transitions (smooth animated navigation, not jarring cuts)
- Task completion animation (checkbox fill + strikethrough sweep + row fade-collapse)
- Consistent spacing/typography across all views
- Warm component styling (rounded corners, soft shadows, warm color palette)

**Should-Have (differentiators):**
- Review streak tracking ("12 consecutive reviews" — encourages the habit)
- Review-time quick capture (capture thoughts without leaving review flow)
- Project health indicators (traffic-light: has next action? stalled?)
- Staggered list animations (Things 3-inspired cascade entry)
- Completion celebration (confetti for inbox zero, review complete)
- Weekly review summary (what changed during review session)
- Keyboard-driven review flow (PgUp/PgDown between steps)

**Defer (v2+):**
- AI review assistant
- Calendar integration in review
- Review analytics/trends over time
- Sound effects (Linux audio unreliable)
- Per-project review intervals
- Customizable review checklist (nice but not essential for v1.1)
- Gamification beyond streaks

### Architecture Approach

**New module:** `lib/features/review/` follows existing feature structure (data → domain → presentation). ReviewRepository for Drift persistence, ReviewWizard Riverpod notifier as state machine, review-specific aggregate providers wrapping existing task/project providers.

**Cross-cutting extensions:**
- `lib/core/theme/spacing.dart` — centralized spacing constants (4, 8, 12, 16, 24, 32, 48)
- `lib/core/theme/app_theme_extensions.dart` — ThemeExtension for warmth tokens (border radius, shadows, card padding)
- `lib/core/animations/page_transitions.dart` — reusable FadeThrough and SharedAxis transition builders
- `lib/core/animations/list_animations.dart` — flutter_animate stagger helpers
- `lib/core/widgets/` — warm_card, warm_button, animated_task_list shared components

**Key architectural decisions:**
- Review wizard state in `@Riverpod(keepAlive: true)` notifier — survives navigation, persists to Drift
- Review added as StatefulShellBranch in go_router (indexedStack preserves state)
- Live providers, not snapshots — review shows current data as CRDT sync updates arrive
- Theme changes via ThemeData/FlexSubThemesData top-down, not per-widget bottom-up

### Critical Pitfalls

| # | Pitfall | Severity | Mitigation |
|---|---------|----------|------------|
| 1 | **Theme change cascade** — modifying AppColors/AppTheme ripples across 34 files, 490+ references | HIGH | Golden test baselines before any changes; work top-down from AppTheme; one component category per commit; test dark mode after every change |
| 2 | **Weekly Review stale data** — 30-second CRDT sync changes data under the wizard | HIGH | Live Riverpod providers (not snapshots); review-specific aggregate providers; persist each step immediately; handle "list changed mid-step" with indicators |
| 3 | **Linux vs macOS animation divergence** — Skia (Linux) drops frames where Impeller (macOS) is smooth | HIGH | Test on Linux first; keep transitions ≤300ms; batch stagger to ≤10 visible items; profile with `flutter run --profile` |
| 4 | **Wizard state lost on navigation** — ephemeral State/AutoDispose clears on route change | MEDIUM | `keepAlive: true` Riverpod notifier; Drift persistence; StatefulShellBranch preserves widget tree; guard undo stack |
| 5 | **Visual polish scope creep** — "one more tweak" syndrome, no natural stopping point | MEDIUM | Written done-criteria per widget before starting; 2-hour time-box per widget; don't refactor AppColors pattern (that's tech debt, not polish) |

**Additional risks:** Keyboard shortcuts breaking during page transitions (test full shortcut matrix after each transition change), TaskRow animation conflict with existing SingleTickerProviderStateMixin (use parent widget for list animations, not per-row controllers), hardcoded isDark patchwork (fix all instances per file or none).

## Implications for Roadmap

### Phase 6: Component Warmth + Spacing Foundation
**Rationale:** Must come first because every subsequent phase benefits from the warmer foundation. Theme changes are the highest-risk visual work (34 files affected) — isolating them lets us capture golden test baselines and validate before layering animations and features on top. This is also the fastest path to visible improvement.
**Delivers:**
- Warm color palette (off-white backgrounds, warm grays, no pure black/white)
- Rounded corners on cards (12-16px), buttons (8-12px), inputs (8px), dialogs (16-20px)
- Soft shadow system replacing Material's harsh elevation
- Centralized spacing constants + audit of all views for consistency
- ThemeExtension infrastructure for warmth tokens
- Button, card, and input restyling (less Material, more Wunderlist)
- Typography refinement (consistent type scale, line heights)
- Empty state improvements with encouraging copy

### Phase 7: Animated Transitions + Completion Effects
**Rationale:** Animations build on the warm foundation. Page transitions must be added before the review wizard (which needs SharedAxisTransition between steps). Task completion animation is the "most important micro-interaction" — it should be polished before the review wizard showcases it during the review flow.
**Delivers:**
- Page transitions: FadeThrough for lateral navigation, SharedAxis for drill-down
- Task completion animation: checkbox scale-fill → text strikethrough sweep → row fade-collapse
- Staggered list entrance animations (flutter_animate, 80ms interval, 5-10 visible items max)
- Completion celebration effects (confetti on inbox zero, configurable)
- Smooth scrolling tuning (platform-specific scroll physics)
- Hover state warmth (background color transition, not Material ripple)

### Phase 8: Weekly Review Core (Wizard + Dashboard)
**Rationale:** The flagship feature of v1.1. Depends on warm components (Phase 6) and animated transitions (Phase 7) to look and feel right. All underlying GTD views are already built — the review wraps them.
**Delivers:**
- 5-step guided review wizard (Inbox zero → Next Actions → Projects → Waiting For → Someday/Maybe)
- Review progress indicator (step X/5 with percent_indicator)
- Per-step review content with mark-complete and skip capabilities
- Wizard state machine (Riverpod notifier + Drift persistence, survives navigation)
- Dashboard overview mode (system health: inbox count, stale projects, overdue items, orphaned tasks)
- fl_chart dashboard visualizations (completion pie, category breakdown)
- Review scheduling (configurable review day, badge when due)
- Review-time quick capture overlay (capture without leaving review flow)
- Project health indicators (has next action? stalled? traffic-light)

### Phase 9: Review Enhancements + Final Polish
**Rationale:** Layer differentiating features after the core review is solid. Streak tracking, summary, and keyboard navigation make the review habit-forming. Final cross-platform validation ensures everything works together.
**Delivers:**
- Review streak tracking ("12 consecutive reviews", streak break warning)
- Post-review summary screen (items processed, tasks completed, projects reviewed)
- Keyboard-driven review flow (PgUp/PgDown, Enter to advance, Tab within step)
- Dark mode audit (fix isDark patchwork per-file, before/after screenshots)
- Cross-platform animation QA (Linux Skia + macOS Impeller, 60fps verification)
- Focus indicators and accessibility polish
- Final "looks done but isn't" checklist verification

### Phase Ordering Rationale

The order follows strict dependency chains and risk mitigation:

1. **Component Warmth first** — Highest-risk visual work (cascading theme changes across 34 files). Must be isolated and validated with golden tests before anything else touches the UI. Every subsequent phase benefits from the warm foundation.

2. **Animations second** — Page transitions and completion effects are infrastructure that the review wizard needs. SharedAxisTransition powers wizard step changes; FadeThroughTransition powers page navigation. Building these as reusable utilities before the review means the review gets them "for free."

3. **Review Core third** — The flagship feature. Depends on both warm components and animated transitions to deliver the intended UX. Building it after visual infrastructure means review pages look polished from first implementation, not retrofitted.

4. **Review Enhancements last** — Streak, summary, and keyboard flow are differentiators that layer on a working review. Polish and cross-platform QA wrap the milestone.

### Research Flags

| Phase | Research Status | Notes |
|-------|----------------|-------|
| Phase 6: Component Warmth | **Standard patterns** | FlexColorScheme ThemeExtension is well-documented. Gap package is straightforward. Main risk is cascade scope, not technical unknowns. |
| Phase 7: Animations | **Standard patterns, Linux flag** | flutter_animate and animations packages have strong docs. **Flag:** Must verify flutter_animate stagger performance on Linux/Skia early — if >10 items causes jank, need fallback strategy. |
| Phase 8: Review Core | **Standard patterns** | Riverpod state machine, Drift persistence, Stepper widget — all well-documented. **Flag:** Exact UX of per-project review step (one-at-a-time vs list) needs design iteration during build. |
| Phase 9: Enhancements | **Standard patterns** | Streak tracking is simple date math. Keyboard navigation follows existing ShellPage pattern. Dark mode audit is systematic, not research-dependent. |

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack additions | HIGH | All 6 packages verified on pub.dev with high like counts, active maintenance, desktop support |
| Weekly review feature set | HIGH | GTD weekly review is extensively documented (David Allen, FacileThings, OmniFocus). Clear feature boundaries. |
| Architecture approach | HIGH | Extends existing patterns (Riverpod + Drift + go_router). No new architectural concepts. |
| Visual polish scope | MEDIUM | "Warm enough" is subjective. Mitigated by explicit done-criteria per component and time-boxing. |
| Animation performance (Linux) | MEDIUM | Skia rendering is the harder target. flutter_animate is well-tested but stagger performance with 100+ items needs real profiling. |
| Phase estimates | MEDIUM | Standard depth roadmap. Visual polish has unbounded scope risk — the time-box discipline in pitfalls is the mitigation. |

## Gaps to Address

- **Built-in Stepper adequacy:** Could not fully evaluate whether Flutter's Stepper widget supports the exact UX desired for weekly review without prototyping. Recommendation: time-box Stepper evaluation to 2-4 hours, have custom PageView + indicator fallback ready.
- **Linux Wayland rendering performance:** Confetti and stagger animations untested on Wayland with software rendering. Flag for QA during Phase 9.
- **Reduce motion accessibility:** Need to verify how Flutter desktop surfaces OS-level "reduce motion" settings on Linux (macOS is `MediaQuery.disableAnimations`). May need manual setting.
- **Font warm-up:** Researched rounded sans-serif fonts (Nunito, Quicksand) for Wunderlist warmth but did not evaluate integration with flex_color_scheme. Lower priority — can ship with current font.
- **Customizable review checklist:** Deferred to v2+ per feature research. Nice but not essential for v1.1 launch.

## Sources

### Primary (HIGH confidence)
- **Codebase analysis:** 34 files with AppColors refs, 23 with isDark branching, 28 animation call sites, 7 CRDT-synced tables, 907-line TaskRow with 1200ms completion animation
- **Flutter official:** flutter.dev docs, Context7-verified animation/theme/routing patterns
- **Package docs:** pub.dev for flutter_animate (4.1k likes), animations (6.8k, flutter.dev publisher), fl_chart (7.0k), confetti (1.5k), percent_indicator (2.7k), gap (995)
- **GTD methodology:** David Allen's 11-step weekly review (gettingthingsdone.com), Episode #314, Super Productivity blog
- **Competitor analysis:** OmniFocus 4 Review perspective, FacileThings 10-step wizard, Things 3 design principles (MacStories, Wired, Cultured Code)
- **go_router:** Context7 /websites/pub_dev_packages_go_router (CustomTransitionPage integration)

### Secondary (MEDIUM confidence)
- **Design benchmarks:** Wunderlist design analysis (Vishnu Dileesh), Not Boring "World's Most Satisfying Checkbox", Superlist launch coverage (The Verge)
- **Performance:** State of Flutter 2026 (Impeller/Skia status), Flutter 3.35/3.41 thread merge notes
- **UX patterns:** Micro-interaction patterns 2025 (Medium, bricxlabs, eleken), multi-step form state management in Flutter
- **GTD usage data:** 78% success rate for weekly reviewers vs 12% for non-reviewers (downloadchaos.com survey, n=127)
- **Visual regression testing:** Golden test methodology (solguruz.com, vibe-studio.ai)
