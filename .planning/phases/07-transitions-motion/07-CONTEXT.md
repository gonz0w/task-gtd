# Phase 7 Context: Transitions + Motion

## Decisions

### Page Transition Character

- **Lateral navigation** (sidebar switches: Inbox → Next Actions → Projects): **Fade-through** — current view fades out briefly, new view fades in. ~250ms. Clean, calm, no implied spatial relationship
- **Drill-down navigation** (project → task list, context → filtered view): **Shared-axis vertical/forward** — content slides up and slightly scales in, implying depth. Back reverses the motion. Clear parent→child metaphor
- **Rapid navigation**: **Interrupt and snap** — cancel any in-progress transition immediately, start the new one. Never queue animations. App must feel responsive above all
- **Detail panel** (selecting a different task): **Subtle content crossfade** — panel frame stays in place, content inside fades out/in ~150ms. Polished without being distracting for frequent selection changes
- **Sidebar expand/collapse** (area groups, context sections): **Smooth height animation** — items below slide down/up smoothly as groups expand/collapse. ~200ms ease-out
- **Dialog entrance/exit** (task creation, context picker, etc.): **Scale-up + fade** — dialog scales from 95%→100% while fading in. Reverse on close. Subtle, modern
- **Capture modal** (Ctrl+N quick capture): **Fast scale + fade** — ~150ms. Capture must feel instant and snappy. No waiting on animation
- **Scroll restoration**: **Preserve scroll position** — when returning to a previously-visited view, it's where you left it. IndexedStack already handles this for shell branches

### List Animation Personality

- **List entrance** (navigating to a list view): **Stagger cascade** — items fade+slide in one after another with 50-60ms delays. Top items appear first, creating a waterfall effect. Capped at ~10 visible items to avoid frame drops
- **Item insert** (new task added via capture/inline): **Slide down + fade in** — new item slides into position from above while fading in. Other items smoothly shift to make room. ~200ms
- **Item remove** (completed, moved, deleted): **Fade + collapse height** — item fades out while collapsing to zero height. Remaining items slide up smoothly. ~250ms. Must coordinate with existing TaskRow 1200ms completion animation — remove happens at the end of that sequence for completions
- **Filter/sort changes** (context filter, Eisenhower sort): **Crossfade list content** — old list fades out, new filtered list fades in. ~200ms. Filters are functional — animation should be quick, not theatrical

### Empty States & Celebration Moments

- **Empty state visual style**: **Warm icon + text** — a large warm-colored icon (40-60px) with a short message below. Minimal, clean, consistent with the app's warm aesthetic. No illustrations, emojis, or Lottie animations
- **Empty state copy tone**: **Encouraging + actionable** — warm and helpful, sometimes suggesting what to do next. Examples:
  - Inbox: "All clear! Your inbox is empty."
  - Next Actions: "No next actions — time to review your projects."
  - Projects: "No projects yet. Capture a multi-step outcome to get started."
  - Waiting For: "Nothing waiting — everything's in your hands."
  - Someday/Maybe: "No someday items. Capture ideas you're not ready to commit to."
  - Logbook: "No completed tasks yet. Your accomplishments will appear here."
  - Search: "No results found. Try different keywords."
  - Contexts: "No contexts defined. Contexts help you see what's available where you are."
- **Celebration animation style**: **Subtle glow + checkmark** as base, with **escalating intensity** across three tiers:
  - **Inbox zero** (tier 1 — subtle): Warm glow pulse in content area with animated checkmark
  - **Project complete** (tier 2 — medium): Glow + checkmark with slightly more intensity
  - **Weekly review complete** (tier 3 — biggest): Glow + checkmark + confetti burst. Full celebration
- **Celebration scope**: **Subtle full-view overlay** — a very faint warm pulse/glow washes over the entire view briefly (~500ms) before settling into the empty state. Noticeable but not disruptive
- **Reduce motion**: **Respect system reduce-motion setting** — if the OS has accessibility reduce-motion enabled, skip celebrations and tone down all animations. No separate app toggle needed
- **Keyboard focus indicators**: **Warm glow ring** — reuse the warm focus glow ring established in Phase 6 for inputs, extended to all focusable elements (buttons, list items, sidebar items). Consistent warm visual language

## Deferred Ideas

- Task Completion Ceremony redesign — existing 1200ms TaskRow animation is kept as-is; any redesign of the completion choreography is a separate effort
- Weekly review celebration specifics — tier 3 celebration triggers in Phase 8 when the review wizard exists; Phase 7 builds the animation infrastructure and tier 1/2 triggers
- Sound/haptic feedback on completion — not in scope for Phase 7 (motion only, no audio)

## Agent's Discretion

- Exact easing curves for all transitions (ease-out, ease-in-out, custom cubic)
- Precise duration tuning within the ranges specified (e.g., 230ms vs 270ms for fade-through)
- flutter_animate vs AnimationController implementation choices per effect
- go_router CustomTransitionPage configuration specifics
- Stagger delay fine-tuning (50ms vs 60ms vs 80ms) based on frame budget testing
- Confetti particle count, colors, spread angle for tier 3 celebration
- Warm glow ring exact color, blur radius, and spread values for focus indicators
- AnimatedList vs custom animation approach for insert/remove effects
- Platform scroll physics implementation (BouncingScrollPhysics on macOS, ClampingScrollPhysics on Linux)
- Empty state icon selection per view (which Material/custom icon represents each state)
- Animation performance optimization strategy (repaint boundaries, layer caching)
- How shared-axis vertical transition coordinates with go_router's route hierarchy
- Whether stagger entrance replays on back-navigation or only on first visit
