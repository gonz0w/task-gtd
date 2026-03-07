# Stack Research

**Domain:** GTD Weekly Review + Visual Polish (Flutter Desktop)
**Researched:** 2026-03-07
**Confidence:** HIGH

<stack_compact>
**Core stack additions:**

| Technology | Purpose | Version |
|------------|---------|---------|
| flutter_animate | Declarative animation effects (list stagger, fade, scale, shimmer) | ^4.5.2 |
| animations | Material motion page transitions (shared axis, fade through) | ^2.1.1 |
| fl_chart | Dashboard charts (pie, bar) for weekly review statistics | ^1.1.1 |
| confetti | Task completion celebration effects | ^0.8.0 |
| percent_indicator | Circular/linear progress for review step completion | ^4.2.5 |

**Key supporting libs:** gap (semantic spacing), Flutter built-in Stepper (wizard flow), go_router CustomTransitionPage (route transitions)

**Avoid:** Lottie (heavy runtime, overkill for simple effects), rive (same), wizard_stepper/flutter_wizard (too opinionated, Material Stepper sufficient), animations_plus (6 likes, immature), motor (unnecessary abstraction over existing animation system)
</stack_compact>

## Recommended Stack Additions

### Animation & Transition Libraries

| Technology | Version | Purpose | Why Recommended |
|------------|---------|---------|-----------------|
| **flutter_animate** | ^4.5.2 | Declarative animation effects: fade, scale, slide, shimmer, stagger | 4.1k likes, gskinner quality. Eliminates AnimationController boilerplate. The `.animate()` extension + chaining API is perfect for list item stagger animations (`interval: 100.ms`), completion effects, and polish. Already supports desktop (Linux, macOS). No visibility_detector dep as of 4.5.2. |
| **animations** | ^2.1.1 | Material motion transitions: SharedAxisTransition, FadeThroughTransition, OpenContainer | 6.8k likes, official Flutter team package (flutter.dev publisher). Provides SharedAxisTransition for wizard step changes (horizontal axis) and FadeThroughTransition for page-level navigation changes. Integrates cleanly with go_router via CustomTransitionPage. |
| **confetti** | ^0.8.0 | Celebration particle effects on task/review completion | 1.5k likes, lightweight (only depends on flutter + vector_math). Perfect for weekly review completion celebration and enhanced inbox zero moment. Configurable blast direction, gravity, particle count. Runs on Canvas — no external assets needed. |

### Dashboard & Progress Libraries

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| **fl_chart** | ^1.1.1 | Pie charts, bar charts for weekly review dashboard | Weekly review dashboard: tasks completed vs remaining (pie), completion trends by day (bar), category breakdown. 7.0k likes, actively maintained (flchart.dev publisher), built-in animation support with configurable duration/curves. Supports touch interactions for desktop hover/click. |
| **percent_indicator** | ^4.2.5 | Circular and linear progress indicators | Weekly review wizard step progress (overall 1/5 to 5/5), per-step completion metrics (e.g., "3 of 7 inbox items processed"). 2.7k likes, animation support built-in. More visually warm than bare CircularProgressIndicator. |

### Spacing & Layout Consistency

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| **gap** | ^3.0.1 | Semantic spacing in Flex layouts | Replace 160+ `SizedBox(height: X)` / `SizedBox(width: X)` patterns across the codebase with `Gap(X)`. Direction-agnostic (works in both Row and Column). Reduces verbosity, improves readability. 995 likes, MIT licensed. |

## What to Use from Existing Stack (No New Dependencies Needed)

These capabilities come free with Flutter SDK and existing dependencies:

| Capability | How | Notes |
|------------|-----|-------|
| **Wizard / Stepper UI** | Flutter's built-in `Stepper` widget | Material 3 Stepper has horizontal and vertical modes. For 5-step weekly review wizard, the built-in widget is sufficient. Customize via `StepperThemeData` with flex_color_scheme. No third-party wizard package needed. |
| **Page transitions** | go_router `CustomTransitionPage` | Already in the project. Combine with `animations` package's `SharedAxisTransition` or `FadeThroughTransition` for Material motion. No separate routing package needed. |
| **Implicit animations** | Flutter SDK `AnimatedContainer`, `AnimatedSwitcher`, `AnimatedOpacity` | Already used in sidebar, tags, clarify page. Continue using for simple property animations (color, size, opacity changes). |
| **Explicit animations** | Flutter SDK `AnimationController` + transitions | Already used in `InboxZeroCelebration`. Use for complex choreographed sequences. `flutter_animate` reduces the boilerplate for most cases. |
| **Warm theming** | flex_color_scheme v8 | Already configured. Use `ThemeExtensions` to add custom tokens (border radius warmth, shadow softness, card elevation profiles). No new theming library needed. |
| **Custom fonts** | Flutter SDK | GoogleFonts or bundled fonts. Consider a rounded sans-serif (e.g., Nunito, Quicksand) for Wunderlist warmth. Font package adds ~100KB. |

## Integration Points

### flutter_animate + Existing Widgets

```dart
// List item stagger — wrap existing task rows
ListView(
  children: taskRows
    .animate(interval: 80.ms)
    .fadeIn(duration: 200.ms)
    .slideX(begin: -0.02, end: 0),
);

// Completion effect — enhance existing InboxZeroCelebration
checkIcon.animate()
  .scale(duration: 400.ms, curve: Curves.elasticOut)
  .then()  // sequential
  .shimmer(duration: 600.ms);
```

### animations + go_router

```dart
// In app_router.dart — apply to page transitions
GoRoute(
  path: '/weekly-review',
  pageBuilder: (context, state) => CustomTransitionPage(
    key: state.pageKey,
    child: const WeeklyReviewPage(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      FadeThroughTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      ),
  ),
);
```

### fl_chart + Weekly Review Dashboard

```dart
// Completion pie chart
PieChart(
  PieChartData(
    sections: [
      PieChartSectionData(value: completed, color: successColor),
      PieChartSectionData(value: remaining, color: mutedColor),
    ],
  ),
  duration: Duration(milliseconds: 400),
  curve: Curves.easeOutCubic,
);
```

### SharedAxisTransition for Wizard Steps

```dart
// Inside weekly review wizard — step transitions
PageTransitionSwitcher(
  transitionBuilder: (child, primary, secondary) =>
    SharedAxisTransition(
      animation: primary,
      secondaryAnimation: secondary,
      transitionType: SharedAxisTransitionType.horizontal,
      child: child,
    ),
  child: _buildStep(currentStep),  // keyed by step index
);
```

## Alternatives Considered

| Recommended | Alternative | When to Use Alternative |
|-------------|-------------|-------------------------|
| **flutter_animate** | Raw AnimationController + Tween | When you need frame-precise control or physics-based spring animations that flutter_animate can't express. Already used in InboxZeroCelebration — keep existing explicit animations, use flutter_animate for new work. |
| **animations** (Material motion) | Custom PageRouteBuilder transitions | If Material motion feels too opinionated or you want asymmetric enter/exit animations. go_router's CustomTransitionPage supports any transitionsBuilder. |
| **fl_chart** | Custom Canvas painting | If you need only one very specific chart and want zero dependencies. fl_chart is worth it when you need multiple chart types with animations and interactions. |
| **confetti** | flutter_animate shimmer + scale effects | For subtler completion celebrations. Confetti is best for milestone moments (weekly review complete, inbox zero). Don't overuse. |
| **percent_indicator** | Flutter SDK CircularProgressIndicator + TweenAnimationBuilder | If you want to minimize dependencies. percent_indicator adds polish (gradient support, custom arc, center text) that the SDK widget doesn't have without significant custom code. |
| **gap** | SizedBox (current pattern) | If the team prefers explicit directional spacing. Gap is a convenience — the app works fine without it. Consider adopting during the layout polish pass since you're touching spacing across all views anyway. |
| Built-in **Stepper** | wizard_stepper (51 likes) or flutter_wizard (72 likes) | Only if built-in Stepper proves too rigid for the wizard UX you want. Both third-party packages are small-audience and add coupling risk. Custom wizard with PageView + indicator is always an option. |

## What NOT to Use

| Avoid | Why | Use Instead |
|-------|-----|-------------|
| **Lottie** (lottie package) | Requires external .json animation files, heavy runtime (~300KB+ per animation), overkill for UI micro-interactions. Asset management overhead. | flutter_animate for declarative effects, confetti for celebrations, Flutter SDK for explicit animations |
| **Rive** (rive package) | Even heavier than Lottie (runtime + editor dependency). Designed for complex character animation, not UI polish. | flutter_animate + Flutter implicit animations |
| **simple_animations** | High benchmark score (93.1) but overlaps heavily with flutter_animate. Adding both creates API confusion. flutter_animate has more pre-built effects and better list animation support. | flutter_animate |
| **wizard_stepper** (pub.dev) | Only 51 likes, version 0.0.10. Immature. Couples your wizard to their widget hierarchy. | Flutter's built-in Stepper or custom PageView + step indicator |
| **flutter_wizard** | 72 likes, last update 2 years ago. BLoC-coupled architecture conflicts with Riverpod state management. | Flutter's built-in Stepper or custom widget |
| **multi_step_widgets** | 1 like, BLoC-dependent. Would force a BLoC dependency into a Riverpod project. | Custom wizard or built-in Stepper |
| **animations_plus** | 6 likes, single developer. Redundant with flutter_animate. | flutter_animate |
| **motor** | 203 likes but solves a problem you don't have. Adds unnecessary abstraction over Flutter's already-good animation system. | Flutter SDK animations + flutter_animate |
| **fl_chart_flutter** | Fork confusion. This is a re-publish of fl_chart under a different name (0.70.x). The official fl_chart (1.1.1) is the canonical package from flchart.dev. | fl_chart ^1.1.1 |
| **animated_containers** | 1 like. Niche use case (animated Wrap/Flex). Flutter's built-in AnimatedContainer covers standard needs. | Flutter SDK AnimatedContainer |
| **Separate spacing system** (styled_widget, etc.) | Adds architectural layer for marginal benefit. gap is focused and minimal. | gap for convenience, SizedBox when explicit |

## Installation

```bash
# New runtime dependencies for v1.1
flutter pub add flutter_animate animations fl_chart confetti percent_indicator gap

# Pinned versions (for pubspec.yaml):
#   flutter_animate: ^4.5.2
#   animations: ^2.1.1
#   fl_chart: ^1.1.1
#   confetti: ^0.8.0
#   percent_indicator: ^4.2.5
#   gap: ^3.0.1
```

No new dev dependencies needed — existing build_runner, freezed, riverpod_generator continue to work.

## Version Verification

| Package | Verified Version | Source | Date |
|---------|-----------------|--------|------|
| flutter_animate | 4.5.2 | pub.dev changelog | 2024-11-25 (latest stable) |
| animations | 2.1.1 | pub.dev | Published by flutter.dev |
| fl_chart | 1.1.1 | pub.dev | Published by flchart.dev |
| confetti | 0.8.0 | pub.dev | Published by funwith.app |
| percent_indicator | 4.2.5 | pub.dev | Published by diegoveloper.com |
| gap | 3.0.1 | pub.dev | MIT licensed |

## Dependency Weight Analysis

Total new dependencies added: 6 packages

| Package | Transitive Deps | Size Impact |
|---------|----------------|-------------|
| flutter_animate | flutter_shaders | Minimal (~50KB) |
| animations | flutter only | Minimal (~30KB) |
| fl_chart | equatable, vector_math | Moderate (~150KB) — only loads charts when used |
| confetti | vector_math | Minimal (~20KB) |
| percent_indicator | flutter only | Minimal (~15KB) |
| gap | flutter only | Minimal (~5KB) |

**Total estimated impact:** ~270KB. No native dependencies, no platform-specific concerns. All packages support Linux + macOS desktop.

## Sources

- flutter_animate: pub.dev/packages/flutter_animate, Context7 /gskinner/flutter_animate (HIGH confidence)
- animations: pub.dev/packages/animations, flutter.dev official (HIGH confidence)
- fl_chart: pub.dev/packages/fl_chart, Context7 /imanneo/fl_chart (HIGH confidence)
- confetti: pub.dev/packages/confetti (MEDIUM confidence — verified via pub.dev, 1.5k likes)
- percent_indicator: pub.dev/packages/percent_indicator (MEDIUM confidence — 2.7k likes, active)
- gap: pub.dev/packages/gap (MEDIUM confidence — 995 likes, stable at v3)
- go_router CustomTransitionPage: Context7 /websites/pub_dev_packages_go_router (HIGH confidence)
- Flutter Stepper: Context7 /flutter/website (HIGH confidence)
- Flutter built-in animations: Context7 /flutter/website (HIGH confidence)
