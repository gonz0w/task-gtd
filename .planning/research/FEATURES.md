# Feature Research

**Domain:** GTD Weekly Review + Visual Polish
**Researched:** 2026-03-07
**Confidence:** HIGH (weekly review patterns well-documented), MEDIUM (visual polish — subjective/design-dependent)

<features_compact>
**Table stakes (must have):**
- Guided weekly review wizard — step-by-step flow through GTD's Reflect stage (inbox zero → review next actions → review projects → review waiting for → review someday/maybe)
- Review progress indicator — shows which steps completed, how many remain
- Dashboard/overview mode — non-wizard view showing system health at a glance (stale projects count, inbox count, orphaned tasks)
- Page transitions — smooth animated navigation between views (fade/slide, not jarring cuts)
- Task completion animation — satisfying visual feedback when checking off tasks (the "most important micro-interaction")
- Consistent spacing/typography — unified padding, margins, font scale across all views

**Differentiators:**
- Review streak tracking — "12 consecutive reviews" gamification that encourages the habit
- Customizable review checklist — user adds personal steps to standard GTD review flow (FacileThings-inspired)
- Warm component styling — rounded corners, subtle shadows, organic colors, Wunderlist-inspired approachability vs Material sterility
- Staggered list animations — items animate in sequentially when switching views (Things 3-inspired delight)
- Completion celebration effects — confetti/particle burst for clearing inbox to zero or finishing review (Not Boring-inspired)

**Defer (v2+):** AI review assistant, calendar integration in review, energy-level tagging, review analytics/trends, sound design, haptic feedback (desktop-irrelevant), natural project planning wizard

**Key dependencies:** Weekly review depends on existing Inbox, Projects, Next Actions, Waiting For, Someday/Maybe views (all built). Visual polish is cross-cutting — touches every existing view.
</features_compact>

## Feature Landscape

### Table Stakes — Weekly Review

Features users expect from a GTD Reflect implementation. OmniFocus is the gold standard; FacileThings is the most guided.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **Guided review wizard** | David Allen calls weekly review "the critical success factor." GTD users who stop reviewing stop using GTD. A step-by-step wizard lowers the activation energy. FacileThings has a 10-step guided flow. OmniFocus has a dedicated Review perspective. | High | 5-8 sequential steps. Each step surfaces the relevant list (inbox, next actions, projects, waiting for, someday/maybe) with review-specific actions. FacileThings is the most guided (10 steps with keyboard shortcuts). Our 5-step matches Allen's canonical structure. |
| **Inbox zero check** | Step 1 of every GTD review. If inbox isn't empty, system isn't trusted. All GTD apps surface this. | Low | Show inbox count, link to clarify view. Gate: "Inbox must be at zero to mark this step complete" or allow skip with warning. |
| **Next Actions review** | Step 2. Mark completed items, remove stale ones, ensure actions are concrete. | Medium | Surface Next Actions list with batch-action capabilities (complete, defer, reassign to waiting-for). Highlight items not touched in >2 weeks. |
| **Projects review** | Step 3. OmniFocus's signature feature — per-project review with "Mark Reviewed" button. Every active project must have at least one next action. | High | OmniFocus shows one project at a time with Previous/Next navigation. Each project has "Review every" interval (default: weekly). "Mark Reviewed" advances to next project and stamps review date. Our version should show project health: has next action? stalled? recently active? |
| **Waiting For review** | Step 4. Check delegated items, send follow-ups. Without this, delegated work falls through cracks. | Low | Surface Waiting For list. Highlight items older than 1 week. Allow quick-capture of follow-up actions. |
| **Someday/Maybe review** | Step 5. Promote items whose time has come, delete dead dreams. Without review, this list becomes a guilt graveyard. | Low | Surface Someday/Maybe list. Allow quick promote-to-project or delete. Consider filtering out "cold storage" items (books to read, etc.) per FacileThings pattern. |
| **Review progress indicator** | Users need to know where they are in the flow. Wizard without progress feels endless. | Low | Step indicator bar (1/5, 2/5, etc.) or progress dots. Show estimated time remaining. |
| **Mark step complete** | Each review step needs explicit completion. OmniFocus has "Mark Reviewed" per project. FacileThings uses page-down navigation. | Low | Button or keyboard shortcut to advance to next step. Allow skipping with visual indicator of skipped steps. |
| **Review scheduling** | Users need reminders. OmniFocus auto-schedules project reviews. Todoist offers a recurring "Weekly Review" task template. | Low | Create a recurring task or show badge when review is due. Configurable day/time (default: Friday afternoon per Allen's recommendation). |
| **Dashboard overview mode** | Not everyone wants a wizard every time. Power users want a single-screen health check. OmniFocus Review perspective doubles as a dashboard showing all projects due for review. | Medium | Single view showing: inbox count, stale projects (no next action), overdue items, waiting-for items older than threshold, review streak. Like a "system health" dashboard. |

### Table Stakes — Visual Polish

Features that make a desktop task app feel finished and professional. Things 3 is the benchmark for polish.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **Page transitions** | Jarring cuts between views feel unfinished. Every polished app (Things 3, Superlist) has smooth view-to-view transitions. Users expect this in 2026. | Medium | Flutter's `Hero` widgets for shared elements, `PageRouteBuilder` for custom transitions. Shared Z-axis for drill-down, fade-through for lateral navigation. 200-350ms duration, `Curves.easeOutCubic`. |
| **Task completion animation** | The single most important micro-interaction in a task app. Not Boring won Apple Design Award for their checkbox alone. Wunderlist had a satisfying "ding" + strikethrough. Things 3 has a subtle check-and-fade. | Medium | Checkbox fill animation (scale from center, 150ms), strikethrough text sweep (left-to-right, 200ms), row fade-and-collapse (300ms with delay). Sound optional but impactful. Desktop doesn't have haptics, so visual weight carries all the "feel." |
| **List item animations** | Items appearing/disappearing without animation feels like a database dump. AnimatedList/AnimatedSwitcher are expected. | Medium | Use Flutter's `AnimatedList` for insert/remove. Stagger timing for batch operations. Slide + fade for insertions, scale + fade for deletions. |
| **Consistent spacing** | Inconsistent margins/padding is the #1 tell of an unpolished app. Material's 8px grid is standard but must be applied rigorously. | Low | Define spacing scale (4, 8, 12, 16, 24, 32, 48). Apply consistently across all views. Audit every view for spacing consistency. |
| **Consistent typography** | Font size jumps, weight inconsistencies, and poor hierarchy make apps feel amateur. | Low | Define type scale (caption, body, subtitle, title, headline). Maximum 3-4 weights. Consistent line heights. |
| **Smooth scrolling** | Scroll physics should feel native. Flutter desktop scroll can feel "off" without tuning. | Low | Use `BouncingScrollPhysics` on macOS, `ClampingScrollPhysics` on Linux. Consider `ScrollController` for scroll position persistence between view switches. |
| **Loading states** | Empty views without explanation feel broken. Skeleton screens or empty states with illustration are expected. | Low | Empty state illustrations per view ("No tasks in inbox — you're all caught up!"). Skeleton screens for initial data load. |
| **Focus indicators** | Desktop apps need keyboard-navigable focus rings. Accessibility and power-user requirement. | Low | Visible focus rings on all interactive elements. Custom focus styling that matches warm aesthetic. |

### Table Stakes — Component Warmth

Features that make a task app feel warm and approachable rather than sterile. Wunderlist and Things 3 are the benchmarks.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **Rounded corners (generous)** | Material default 4px feels sharp and clinical. Wunderlist used 8-12px. Things 3 uses generous rounding on cards and inputs. Apple's "Liquid Glass" in OS 26 pushed this even further. | Low | Cards: 12-16px radius. Buttons: 8-12px. Input fields: 8px. Dialogs: 16-20px. Consistent radius scale across all components. |
| **Subtle shadows / elevation** | Flat Material feels like a spreadsheet. Wunderlist had soft, warm shadows that gave depth without heaviness. | Low | Use low-opacity, large-blur shadows (`BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 4))`). Layer 2-3 shadows for more realistic depth. Avoid Material's harsh elevation system. |
| **Warm color palette** | Pure whites (#FFFFFF) and pure blacks (#000000) feel cold. Wunderlist used warm grays and soft backgrounds. Things 3 uses off-white. | Low | Background: warm off-white (e.g., #FAFAF8 or #F5F5F0). Surface: slightly warmer. Avoid pure grays — tint toward warm (slight yellow/orange bias). Dark mode: warm dark grays, not pure black. |
| **Custom button styling** | Default Material buttons (ElevatedButton, TextButton) feel generic. Wunderlist had distinctive, friendly buttons. | Low | Rounded, slightly larger than Material default. Subtle gradient or soft shadow on primary buttons. Hover states with color shift rather than Material ripple. |
| **Input field styling** | Material outlined inputs look like forms, not like a creative tool. Things 3's inline editing feels natural. | Low | Borderless or subtly bordered. Background-fill style rather than outlined. Smooth transition on focus (expand, darken background slightly). |
| **Card / list item styling** | Default ListTile is functional but cold. Wunderlist's task rows had generous padding, warm backgrounds, and clear hierarchy. | Low | More vertical padding than Material default (12-16px vs 8px). Subtle hover background. Clear visual hierarchy: title > due date > tags. |

### Differentiators

Features that would set TaskGTD apart. Not expected, but valued by GTD practitioners.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| **Review streak tracking** | "Don't break the chain" motivation. GTD's #1 failure mode is stopping reviews. Showing "12 consecutive weekly reviews" creates positive pressure. No competitor does this well. | Low | Track last_reviewed timestamps. Calculate streak. Display prominently on dashboard. Show streak break risk ("Review due in 2 days"). Super Productivity blog explicitly recommends this. |
| **Customizable review checklist** | FacileThings lets users add personal notes/steps to each review stage ("check company Slack," "review OKRs"). Makes the review personal and comprehensive. No other GTD app does this. | Medium | Per-step customizable checklist items. User adds their own items to standard GTD steps. Persisted per-user. Shown before each standard step. |
| **Review-time quick capture** | During review, thoughts arise. FacileThings has Ctrl+1 to capture during any review step. OmniFocus lets you edit during review. Capture without leaving the review flow is essential. | Low | Quick capture overlay/modal during review. Items go to inbox for later clarification (don't interrupt review flow with full clarify). Keyboard shortcut (Ctrl+N or similar). |
| **Project health indicators** | OmniFocus shows individual project review status but not aggregate health. A dashboard showing "3 projects have no next action, 2 projects stalled >2 weeks" surfaces problems before they become crises. | Medium | Compute per-project health: has next action? Last action completed? Age of oldest action? Show traffic-light indicators (green/yellow/red) on dashboard and in project list. |
| **Staggered list animations** | Things 3's lists feel alive — items don't just appear, they cascade in with slight delays. This "stagger" effect creates a sense of craft and intentionality. | Medium | Flutter `AnimationController` with `Interval` offsets per item. 50ms stagger between items. Slide-in from right + fade. Only on view transitions, not on every rebuild. Performance-critical: use `RepaintBoundary` and `AnimatedBuilder`. |
| **Completion celebration** | Not Boring's checkbox won an Apple Design Award. A small burst/confetti when clearing inbox to zero or completing a review creates positive reinforcement. | Medium | Lightweight particle effect or Lottie animation. Triggered on specific milestones: inbox zero, review complete, all projects have next actions. Subtle — not Candy Crush, more like Things 3's gentle satisfaction. |
| **Weekly review summary** | After completing review, show what changed: "You processed 12 inbox items, marked 3 projects complete, promoted 2 someday items." Creates a sense of accomplishment. | Low | Track actions taken during review session. Display summary screen at end. Optional: persist summaries for trend viewing (defer detailed trends to v2+). |
| **Keyboard-driven review flow** | FacileThings uses PgDown/PgUp to navigate review steps. Power users want to fly through review without touching mouse. Desktop advantage over mobile apps. | Low | Arrow keys or PgUp/PgDown between steps. Enter to mark step complete. Tab to cycle through items within a step. Keyboard shortcut reference card in review view. |

### Anti-Features

Features that seem logical but should be avoided. Either out of scope, counterproductive, or better deferred.

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| **AI review assistant** | "AI could suggest what to defer/promote/delete." Sounds powerful. | Out of scope (v2.0 per PROJECT.md). AI features are load-bearing and deserve their own milestone. Bolting AI onto review before the base review UX is solid will create confusion about what's AI-suggested vs user-controlled. | Build manual review first. AI assistant in v2.0 can layer on top of the same wizard steps. |
| **Calendar integration in review** | David Allen's full 11-step review includes "review past calendar" and "review upcoming calendar." FacileThings includes this. | No calendar integration in v1.x. Adding calendar just for review creates a partial feature that's hard to maintain. Desktop calendar integration (iCal, Google) is a significant scope expansion. | Include a manual step "Review your calendar" with a prompt to check their external calendar app. Don't try to embed calendar data. |
| **Review analytics / trends** | "Show me how my system health changed over time." Interesting for power users. | Significant UI/data work for a feature used monthly at best. Trends need several months of data to be meaningful — users won't see value immediately. | Track review completion data from v1.1 (timestamps, actions taken). Build analytics UI in a future milestone when data has accumulated. |
| **Gamification beyond streaks** | Points, badges, levels, leaderboards. | GTD is serious methodology. Over-gamification undermines trust. Wunderlist avoided gamification entirely. Things 3 avoids it. The streak is enough. | Streak tracking only. Subtle celebration on milestones (10 reviews, 25 reviews). No points/badges/levels. |
| **Sound effects on desktop** | Not Boring's checkbox sound is iconic. Wunderlist had a completion "ding." | Desktop sound is culturally fraught — most desktop users work in shared spaces or wear headphones. Sound on desktop apps is controversial and often immediately disabled. Linux audio stack is also unreliable across distros. | Skip sound for v1.1. Focus on visual feedback which is universally reliable. Sound could be an opt-in setting in a future polish pass. |
| **Per-project review intervals** | OmniFocus lets you set "review every 2 weeks" per project. Powerful but complex. | Adds complexity to project inspector, review scheduling logic, and review queue management. Most GTD users review everything weekly anyway. | All projects reviewed on the same weekly cadence. Single configurable "review day." Per-project intervals can be added later if users request it. |
| **Horizontal timeline / Gantt view** | Some project review approaches show project timelines. | Out of scope (list-only UI per PROJECT.md). Gantt/timeline is a fundamentally different view paradigm. | Project health indicators (has next action, stalled duration) give similar at-a-glance status without a new view type. |
| **Habit tracking** | TickTick has habit tracking. Weekly review could track "habits." | Out of scope. Habit tracking is a separate product category. GTD reviews are about system maintenance, not behavior tracking. | Recurring tasks already serve the "regular activity" use case. |

## Feature Dependencies

```
Weekly Review Wizard
├── Step 1: Empty Inbox → depends on: Inbox view, Clarify flow (BUILT)
├── Step 2: Review Next Actions → depends on: Next Actions view (BUILT)
├── Step 3: Review Projects → depends on: Projects view (BUILT)
│   └── Project health indicators → depends on: task-project relationships (BUILT)
├── Step 4: Review Waiting For → depends on: Waiting For view (BUILT)
├── Step 5: Review Someday/Maybe → depends on: Someday/Maybe view (BUILT)
├── Review quick capture → depends on: Quick capture (BUILT)
├── Review streak tracking → depends on: review completion data (NEW)
├── Review summary → depends on: review session tracking (NEW)
└── Dashboard overview → depends on: all list views + computed health data

Visual Polish (cross-cutting)
├── Page transitions → depends on: navigation system (BUILT, needs wrapper)
├── Task completion animation → depends on: task completion handler (BUILT)
├── List animations → depends on: list views (BUILT, needs AnimatedList migration)
├── Staggered animations → depends on: list animations
├── Completion celebrations → depends on: task completion + inbox zero detection
├── Component warmth → depends on: theme system (BUILT, needs customization)
│   ├── Rounded corners → theme modification
│   ├── Shadow system → theme modification
│   ├── Color palette warmth → theme modification
│   ├── Button restyling → theme modification
│   └── Input restyling → theme modification
└── Spacing consistency → depends on: spacing constants (needs audit + enforcement)
```

## Competitor Feature Analysis

### Weekly Review Implementations

| Feature | OmniFocus 4 | Things 3 | Todoist | FacileThings | Nirvana | Our Approach |
|---------|-------------|----------|--------|-------------|---------|--------------|
| **Built-in review** | Yes — dedicated Review perspective. The gold standard. | No built-in review. Users create a recurring task with a checklist. | No built-in review. Offers a "Weekly Review" project template with checklist tasks. | Yes — 10-step guided wizard. Most structured implementation. | Yes — "Focus" feature for review-like filtering. "Reviewing Your Lists" section in GTD guide. | Guided wizard (FacileThings-inspired) + dashboard (OmniFocus-inspired). Best of both worlds. |
| **Per-project review** | Yes — each project has "Review every" interval and "Next review date." Shows one project at a time. "Mark Reviewed" button. Sidebar lists all projects due for review. | No — projects don't have review metadata. | No — no review metadata. | Yes — projects reviewed as a step in the wizard flow. | Partial — Focus feature can surface projects needing attention. | Yes — project review step shows one project at a time with health indicators. Weekly cadence (no per-project intervals in v1.1). |
| **Review scheduling** | Automatic — projects accumulate review dates based on intervals. Review perspective shows what's due. | Manual — user creates recurring task. | Manual — recurring task in template. | Automatic — weekly review appears in Engage view when due. | Manual. | Automatic — configurable review day. Badge/notification when due. |
| **Progress tracking** | Shows "X projects to review" count. | N/A | N/A | Step indicator (Step 3 of 10). | N/A | Step progress bar (Step 2 of 5) with estimated time. |
| **Review during review** | Full editing — can add/edit/delete actions during project review. | N/A | N/A | Quick capture (Ctrl+1) during any step. Can't do full editing in-flow. | N/A | Quick capture during review. Full editing available but "stay in flow" encouraged. |
| **Post-review summary** | No explicit summary. | N/A | N/A | No summary. | N/A | **Differentiator** — show summary of actions taken during review. |

### Visual Polish Implementations

| Feature | Things 3 | Wunderlist | Superlist | Material Default | Our Approach |
|---------|----------|-----------|-----------|-----------------|--------------|
| **Page transitions** | Smooth slide transitions. Feels like native iOS/macOS. Very subtle — you barely notice them but you'd notice their absence. | Subtle cross-fade between views. | Path-based line animations between views (unique signature effect). | Harsh cuts or basic fade. | Shared Z-axis for drill-down (list → detail), fade-through for lateral (sidebar navigation). 250-300ms. |
| **Completion animation** | Subtle — checkbox fills, slight delay, task fades. No fireworks. Elegant restraint. | Satisfying "ding" + check mark + strikethrough. The sound was iconic. | Quick checkmark with line-through. Clean. | Instant state change. No animation. | Checkbox scale-fill (150ms) + text strikethrough sweep (200ms) + row fade-collapse (300ms). No sound in v1.1. |
| **List feel** | Generous spacing, clean typography, warm white background. Items feel like they have room to breathe. | Warm colors, generous padding, linen-texture backgrounds (early versions). Items felt crafted. | Modern, clean, generous whitespace. Playful micro-interactions on hover. | Dense, functional, clinical. | Generous padding (12-16px vertical per item). Warm off-white backgrounds. Subtle hover state. Clear hierarchy. |
| **Visual warmth** | Off-white backgrounds. Blue accent color. Rounded elements. Everything feels considered. Won multiple Apple Design Awards. | Warm grays, soft shadows, nature-inspired backgrounds. Felt like a physical notebook. | Clean white with colorful accents. Playful but modern. | Pure white/black. Gray. Functional. | Warm off-white (#FAFAF8). Warm gray text (#333 not #000). Soft shadows. Rounded corners (12px cards). |
| **Empty states** | Helpful messages with clean design. | Illustrated empty states — friendly and encouraging. | Illustrated empty states with character. | Generic "No items" text. | Illustrated or icon-based empty states with encouraging copy ("All clear! Time for focused work."). |
| **Hover effects** | Subtle background change on macOS. | Background highlight. | Playful — elements respond dynamically. | Material ripple (can feel clinical on desktop). | Subtle background warmth shift on hover. No Material ripple — use color transition instead. |

### What Made Wunderlist Feel Warm (Design Principles to Adopt)

Based on research into Wunderlist's design philosophy (Vishnu Dileesh analysis, Christian Reber interviews, Superlist successor patterns):

1. **Approachability over power** — Wunderlist never showed you everything at once. Progressive disclosure. Simple by default, powerful when needed.
2. **Organic materials** — Early versions used textures (linen, paper). Later versions dropped textures but kept the warmth through color temperature and spacing.
3. **Sound as reward** — The completion sound was a tiny moment of celebration. It made checking off a task feel meaningful.
4. **Generous whitespace** — Tasks weren't crammed. Each item had room to breathe. This communicated "you have time, you're in control."
5. **Personal backgrounds** — Users could customize backgrounds. Made the app feel like "theirs" rather than a corporate tool.
6. **Human copy** — Error messages, empty states, and prompts were written in a conversational tone.

### What Makes Things 3 Feel Premium (Design Principles to Adopt)

Based on MacStories review, Wired review, Cultured Code blog:

1. **Restraint** — Things 3 never uses animation for animation's sake. Every motion has a purpose.
2. **Native feel** — Deep platform integration. Things 3 on macOS feels like an Apple app.
3. **Typography as UI** — Large, clear type. Headers communicate hierarchy without heavy visual chrome.
4. **Magic Plus button** — Their "plus" button for task creation is the hero interaction. It's positioned, animated, and designed to be the first thing you reach for.
5. **Blue as accent** — A single, distinctive accent color used sparingly. Makes the app instantly recognizable.
6. **Keyboard-first** — Extensive keyboard shortcuts. Things 3 can be used entirely without a mouse.

### Not Boring's "World's Most Satisfying Checkbox" (Lessons for Task Completion)

Based on detailed analysis of Not Boring's Apple Design Award-winning approach:

1. **Game feel (juice)** — Borrow from video game design. The mundane, repeated interactions need the most attention, not the rare celebrations.
2. **Redundancy is good** — In game feel, you layer animation + sound + haptics + particles for one action. Each alone is subtle; together they're powerful. On desktop (no haptics), we need to compensate with richer visual feedback.
3. **Build-up and release** — Anticipation before the payoff. A slight delay or build animation before the completion burst creates satisfaction.
4. **The everyday interaction matters most** — Checking a task off is the thing users do most. It deserves the most design attention, not onboarding or settings.
5. **Desktop adaptation** — No haptics on desktop. No touch. Sound is risky (shared spaces). Visual weight must carry the entire "feel." This means our checkbox animation needs to be visually stronger than a mobile app's would be.

## Implementation Complexity Summary

| Category | Feature Count | Avg Complexity | Notes |
|----------|--------------|----------------|-------|
| Weekly Review — Core Wizard | 9 features | Medium | 5-step wizard is the main deliverable. Each step wraps an existing view. |
| Weekly Review — Differentiators | 4 features | Low-Medium | Streak, checklist, summary are low-cost high-impact additions. |
| Visual Polish — Transitions | 3 features | Medium | Page transitions, list animations, staggered effects. Flutter has good tooling. |
| Visual Polish — Completion | 2 features | Medium | Checkbox animation + celebration effects. Most design-intensive work. |
| Component Warmth | 6 features | Low | Theme modifications. Can be done systematically via ThemeData customization. |
| Spacing/Typography | 2 features | Low | Audit + enforce. Define constants and apply across all views. |

## MVP Recommendation

**Build in this order:**

1. **Component warmth + spacing consistency** (2-3 days) — Biggest visual impact for least effort. Change ThemeData: border radius, colors, shadows, padding. Audit all views for spacing. Every subsequent feature benefits from the warmer foundation.

2. **Task completion animation** (1-2 days) — The single most important micro-interaction. Users will notice and appreciate this immediately. Checkbox fill + strikethrough + fade.

3. **Page transitions** (1-2 days) — Wrap route changes in consistent `PageRouteBuilder`. Shared Z-axis for drill-down, fade-through for lateral navigation.

4. **Weekly review wizard (5 core steps)** (3-5 days) — The milestone's flagship feature. Wizard with progress indicator. Each step surfaces the relevant existing view. "Mark complete" per step. Quick capture overlay.

5. **Dashboard overview** (1-2 days) — Single-screen system health view. Inbox count, stale projects, overdue items. Alternative to wizard for experienced reviewers.

6. **List animations + stagger** (2-3 days) — Migrate to AnimatedList where not already used. Add staggered entry animations on view transitions.

7. **Review streak + summary** (1 day) — Track review completion. Show streak. Display summary at end of review.

8. **Completion celebration** (1 day) — Lightweight particle/Lottie effect for inbox zero and review completion.

**Defer:** Customizable review checklist (nice but not essential for v1.1 launch), per-project review intervals, sound effects, review analytics.

## Sources

- OmniFocus 4 Review Perspective — Official documentation (support.omnigroup.com/documentation/omnifocus/universal/4.8.5/) [HIGH confidence]
- FacileThings Weekly Review Tutorial — facilethings.com/learning/en/tutorial/the-weekly-review [HIGH confidence]
- David Allen's 11 Steps of the Weekly Review — gettingthingsdone.com/2025/01/11-steps-of-the-weekly-review/ [HIGH confidence]
- Super Productivity GTD Weekly Review Guide — super-productivity.com/blog/gtd-weekly-review-guide/ (Jan 2026) [HIGH confidence]
- Asian Efficiency GTD Weekly Review Guide — asianefficiency.com/productivity/gtd-weekly-review/ (Feb 2026) [HIGH confidence]
- Todoist GTD Weekly Review Template — todoist.com/templates/gtd-weekly-review [HIGH confidence]
- Nirvana GTD Setup Guide — gettingthingsdone.com (official David Allen Company guide for Nirvana) [HIGH confidence]
- Things 3 MacStories Review — macstories.net/reviews/things-3/ [HIGH confidence]
- Things 3 Wired Review — wired.com/2017/05/things-might-prettiest-list-app-ever/ [HIGH confidence]
- Things for OS 26 Blog — culturedcode.com/things/blog/2025/09/ (Sep 2025) [HIGH confidence]
- Not Boring "World's Most Satisfying Checkbox" — notboring.software/words/the-most-satisfying-checkbox [HIGH confidence]
- Wunderlist Design Analysis — Vishnu Dileesh, Medium (Sep 2025) [MEDIUM confidence]
- Superlist Launch — The Verge (Feb 2024) — Wunderlist successor design philosophy [MEDIUM confidence]
- Flutter Animation Documentation — flutter.dev official docs, Context7-verified [HIGH confidence]
- Micro-Interactions UX Patterns 2025 — Multiple sources (Medium, bricxlabs.com, eleken.co) [MEDIUM confidence]
- OmniFocus Community Forums — reddit.com/r/omnifocus, forum.gettingthingsdone.com [MEDIUM confidence]
- TickTick GTD Setup Patterns — Multiple community sources [MEDIUM confidence]
