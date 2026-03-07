# Architecture Patterns

**Domain:** GTD Weekly Review + Visual Polish (Flutter Desktop)
**Researched:** 2026-03-07

## Recommended Architecture

The v1.1 features fit cleanly into the existing architecture without structural changes. The weekly review is a new feature module; visual polish is cross-cutting enhancement to existing modules.

### New Module: Weekly Review

```
lib/features/review/
├── data/
│   ├── models/          # Drift tables: review_sessions, review_steps
│   └── repositories/    # ReviewRepository (Drift queries)
├── domain/
│   └── models/          # Freezed: ReviewSession, ReviewStep, ReviewStats
└── presentation/
    ├── pages/
    │   ├── weekly_review_page.dart      # Entry point (wizard vs dashboard toggle)
    │   ├── review_wizard_page.dart      # 5-step guided wizard
    │   └── review_dashboard_page.dart   # Overview/health dashboard
    ├── widgets/
    │   ├── review_stepper.dart          # Custom stepper with SharedAxisTransition
    │   ├── review_step_content.dart     # Per-step review content
    │   ├── review_completion.dart       # Summary + confetti celebration
    │   ├── review_stats_card.dart       # Dashboard stat card
    │   └── completion_chart.dart        # fl_chart pie/bar wrappers
    └── providers/
        ├── review_session_provider.dart # Active review state (Riverpod)
        └── review_stats_provider.dart   # Historical stats queries
```

### Cross-Cutting: Animation & Theme Infrastructure

```
lib/core/
├── theme/
│   ├── colors.dart              # (existing) — add warm color tokens
│   ├── spacing.dart             # (NEW) spacing constants
│   └── app_theme_extensions.dart # (NEW) ThemeExtension for warmth tokens
├── animations/
│   ├── page_transitions.dart    # (NEW) reusable transition builders
│   ├── list_animations.dart     # (NEW) flutter_animate list helpers
│   └── completion_effects.dart  # (NEW) shared completion animations
└── widgets/
    ├── warm_card.dart           # (NEW) styled card with theme extensions
    ├── warm_button.dart         # (NEW) styled button variants
    └── animated_task_list.dart  # (NEW) list with stagger entrance
```

### Component Boundaries

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| **ReviewRepository** | CRUD for review sessions/steps in Drift | Drift database, ReviewSession providers |
| **ReviewSessionProvider** | Active wizard state: current step, step data, completion | ReviewRepository, existing task/project/context providers |
| **ReviewStatsProvider** | Historical data: completion rates, streaks, trends | ReviewRepository, existing task providers for counts |
| **PageTransitions** | Reusable transition builders for go_router | app_router.dart (applied via CustomTransitionPage) |
| **SpacingConstants** | Centralized spacing values (4, 8, 12, 16, 24, 32) | All presentation widgets across all features |
| **ThemeExtensions** | Warmth tokens (border radius, shadow, elevation) | flex_color_scheme theme, all styled widgets |

### Data Flow

```
Weekly Review Wizard Flow:
┌─────────────┐     ┌──────────────┐     ┌───────────────┐
│ User starts  │────▶│ ReviewSession │────▶│ Step 1: Inbox │
│ review       │     │ created in   │     │ Query inbox   │
└─────────────┘     │ Drift        │     │ items via     │
                    └──────────────┘     │ existing      │
                                         │ TaskProvider   │
                                         └───────┬───────┘
                                                 │ User processes
                                                 │ items, marks
                                                 │ step complete
                                                 ▼
                    ┌──────────────┐     ┌───────────────┐
                    │ Step complete │◀────│ Step 2: Next  │
                    │ saved to     │     │ Actions       │
                    └──────────────┘     │ Query via     │
                                         │ existing      │
                                         │ providers     │
                                         └───────────────┘
                                                 │
                                                 ▼ ... steps 3-5 ...
                                                 │
                                         ┌───────────────┐
                                         │ Completion    │
                                         │ Summary +     │
                                         │ Confetti      │
                                         └───────────────┘

Review Dashboard Flow:
┌──────────────┐     ┌────────────────┐     ┌──────────────┐
│ Dashboard    │────▶│ ReviewStats    │────▶│ fl_chart     │
│ page loads   │     │ Provider       │     │ widgets      │
└──────────────┘     │ (aggregation   │     │ (pie, bar)   │
                     │ queries)       │     └──────────────┘
                     └────────────────┘
                            │
                            ▼
                     ┌────────────────┐
                     │ Task/Project   │
                     │ count queries  │
                     │ (existing      │
                     │ providers)     │
                     └────────────────┘
```

## Patterns to Follow

### Pattern 1: Centralized Spacing Constants

**What:** Define all spacing values as named constants. Use consistently everywhere.
**When:** All layout work in v1.1 and beyond.

```dart
// lib/core/theme/spacing.dart
abstract final class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

// Usage with gap package:
Column(
  children: [
    HeaderWidget(),
    const Gap(Spacing.lg),     // instead of SizedBox(height: 16)
    ContentWidget(),
    const Gap(Spacing.sm),     // instead of SizedBox(height: 8)
    FooterWidget(),
  ],
);
```

### Pattern 2: ThemeExtension for Warmth Tokens

**What:** Extend Flutter's theme with custom properties for visual warmth.
**When:** Styling buttons, cards, inputs to feel less Material-sterile.

```dart
// lib/core/theme/app_theme_extensions.dart
class AppWarmth extends ThemeExtension<AppWarmth> {
  final double cardBorderRadius;
  final double buttonBorderRadius;
  final List<BoxShadow> cardShadow;
  final List<BoxShadow> elevatedShadow;
  final EdgeInsets cardPadding;
  final Duration transitionDuration;

  // ... constructor, copyWith, lerp

  static final light = AppWarmth(
    cardBorderRadius: 12.0,       // Wunderlist-warm vs Material's 4.0
    buttonBorderRadius: 10.0,
    cardShadow: [BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 8,
      offset: Offset(0, 2),
    )],
    cardPadding: EdgeInsets.all(Spacing.lg),
    transitionDuration: Duration(milliseconds: 200),
  );
}

// Access in widgets:
final warmth = Theme.of(context).extension<AppWarmth>()!;
```

### Pattern 3: Reusable Page Transition Builders

**What:** Define 2-3 transition types and apply consistently via go_router.
**When:** All route definitions in app_router.dart.

```dart
// lib/core/animations/page_transitions.dart
CustomTransitionPage<T> fadeThroughPage<T>({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      FadeThroughTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      ),
  );
}

CustomTransitionPage<T> sharedAxisPage<T>({
  required LocalKey key,
  required Widget child,
  SharedAxisTransitionType type = SharedAxisTransitionType.horizontal,
}) {
  return CustomTransitionPage(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      SharedAxisTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        transitionType: type,
        child: child,
      ),
  );
}
```

### Pattern 4: flutter_animate for List Entrance

**What:** Apply stagger animations to list children using flutter_animate's extension.
**When:** Any list/grid that renders multiple items on first load.

```dart
// lib/core/animations/list_animations.dart
extension AnimatedListExtension on List<Widget> {
  List<Widget> withStaggerEntrance({
    Duration interval = const Duration(milliseconds: 80),
    Duration duration = const Duration(milliseconds: 200),
  }) {
    return animate(interval: interval)
      .fadeIn(duration: duration)
      .slideX(begin: -0.02, end: 0, duration: duration);
  }
}
```

### Pattern 5: Review Step as Riverpod State Machine

**What:** Model the 5-step wizard as explicit state with a Riverpod notifier.
**When:** Weekly review wizard flow.

```dart
@freezed
class ReviewWizardState with _$ReviewWizardState {
  const factory ReviewWizardState({
    required String sessionId,
    required int currentStep,    // 0-4
    required List<bool> stepsCompleted,
    required Map<int, ReviewStepData> stepData,
  }) = _ReviewWizardState;
}

@riverpod
class ReviewWizard extends _$ReviewWizard {
  @override
  ReviewWizardState build() => ReviewWizardState(
    sessionId: uuid.v4(),
    currentStep: 0,
    stepsCompleted: List.filled(5, false),
    stepData: {},
  );

  void nextStep() { /* ... */ }
  void previousStep() { /* ... */ }
  void completeStep(int step, ReviewStepData data) { /* ... */ }
  Future<void> finishReview() { /* persist to Drift */ }
}
```

## Anti-Patterns to Avoid

### Anti-Pattern 1: Animation Spaghetti
**What:** Different animation patterns in every widget — some using AnimationController, some flutter_animate, some AnimatedContainer, with inconsistent durations and curves.
**Why bad:** Jarring UX. Users notice when one list fades in 200ms and another in 500ms, or one uses easeOut and another bounces.
**Instead:** Define animation constants (standard duration: 200ms, standard curve: easeOutCubic). Use flutter_animate for most new work. Keep existing AnimationController code in InboxZeroCelebration but align its timing with the new constants.

### Anti-Pattern 2: Over-Animating
**What:** Every widget entrance, every state change, every hover gets an animation.
**Why bad:** Productivity app. Users interact rapidly — animations that were delightful on first use become barriers by day 3.
**Instead:** Animate: page transitions, list entrances (first load only, not rebuilds), completion moments, wizard step changes. Don't animate: sidebar item clicks (instant), checkbox toggles beyond the completion effect, every hover state.

### Anti-Pattern 3: Wizard State in Local Widget State
**What:** Managing the 5-step review flow with setState in a StatefulWidget.
**Why bad:** Can't persist review progress (user closes app mid-review), can't share state between wizard and dashboard, can't test.
**Instead:** Riverpod provider (ReviewWizard notifier) backed by Drift persistence. If user closes mid-review, they can resume.

### Anti-Pattern 4: Charts Without Data
**What:** Building the dashboard before collecting review data.
**Why bad:** Dashboard with zero data looks broken. Charts with "No data" are worse than no charts.
**Instead:** Build wizard first, persist review data. Dashboard comes after at least a few reviews have data to show. Include empty states ("Complete your first weekly review to see stats here").

## Scalability Considerations

Not a primary concern for this milestone — desktop app, local data, single user. Performance notes:

| Concern | Approach |
|---------|----------|
| flutter_animate with long lists (100+ items) | Use `interval` with capped stagger count. Don't stagger-animate 500 items — animate first 20, instant-render rest |
| fl_chart with large datasets | Weekly review data grows slowly (52 reviews/year). No performance concern for years |
| confetti particle count | Keep numberOfParticles ≤ 30. Desktop GPUs handle it but don't be wasteful |
| Page transition jank | Use `animations` package (GPU-accelerated). Test on both Linux and macOS |

## Sources

- Flutter architecture patterns: Context7 /flutter/website (HIGH confidence)
- Riverpod state management patterns: Context7 (HIGH confidence)
- go_router CustomTransitionPage: Context7 /websites/pub_dev_packages_go_router (HIGH confidence)
- Material motion transition types: pub.dev/packages/animations official docs (HIGH confidence)
- flutter_animate list API: Context7 /gskinner/flutter_animate (HIGH confidence)
- ThemeExtension pattern: Flutter official documentation (HIGH confidence)
