# Phase 6 Context: Visual Foundation + Component Warmth

## Decisions

### Warm Palette Identity

- **Light mode warmth**: Barely warm — subtle warm undertone on surfaces that looks clean/white at first glance but isn't pure white. Professional and modern, not obviously cream or linen
- **Dark mode warmth**: Warm charcoal — dark grays with brown/amber undertones. Feels cozy, not clinical or terminal-like
- **Primary accent color**: Warm orange/amber — energetic, GTD-productive, Wunderlist-adjacent personality
- **Functional colors**: All warmed — tomato instead of pure red for overdue, forest instead of pure green for completed, warm variants for all Eisenhower quadrant colors and status indicators. Unified warm palette, no clinical outliers
- **No pure black or pure white**: Anywhere in the app, in either mode

### Corner Radius & Shadow Personality

- **Radius values (mid-range)**: Cards 14px, buttons 10px, inputs 8px, dialogs 18px — noticeably rounded but not bubbly
- **Shadow style**: Warm-tinted, soft spread — shadows have a warm color tint (brown/amber at ~3-5% opacity) with large blur radius. Natural light feel, not Material elevation
- **Surface depth**: Subtle float — cards sit slightly above the background with soft warm shadow, clear visual hierarchy without dramatic elevation
- **Sidebar treatment**: Slightly darker/warmer surface than the main content area — creates clear zones without a hard divider line

### Input & Button Interaction Feel

- **Button hover**: Darken/lighten shift — button background smoothly darkens (light mode) or lightens (dark mode) on hover. No Material ripple effect anywhere in the app
- **Input field style**: Filled background — inputs have a subtle warm-tinted background fill with no border in unfocused state. Clean, modern
- **Focus indicators**: Background shift + ring — focused elements get both a slight background warmth shift AND a subtle warm glow ring. Double cue for clarity
- **Checkboxes/toggles**: Custom warm style — rounded checkboxes, warm fill color on check, smooth check animation. Consistent with the warm visual language, not standard Material shapes

### Density & Breathing Room

- **List density**: Density toggle in settings with two modes:
  - **Comfortable (default)**: 14-16px vertical padding, ~12-14 tasks visible in a typical window. Warm and breathable
  - **Compact**: 8-10px vertical padding, ~18-20 tasks visible. Same font size, tighter spacing
- **List item separation**: Very subtle alternating row backgrounds (~2-3% opacity difference) — structure is subconscious, not visual noise
- **Sidebar density**: Generous — 10-12px vertical padding on sidebar items, clear hover backgrounds. Easy to target
- **Detail panel density**: Slightly denser than lists — still on the 4px grid but favoring tighter increments (8px, 12px gaps instead of 16px, 24px) since detail panels are content-heavy forms/editors

## Deferred Ideas

- None identified during discussion (all ideas stayed within phase scope)

## Agent's Discretion

- Exact hex/HSL values for the warm palette (barely-warm off-white, warm charcoal dark, orange/amber accent, warmed functional colors)
- Specific flex_color_scheme configuration and FlexSubThemesData parameters
- ThemeExtension token naming and structure for warmth tokens
- Shadow exact blur radius, spread, and offset values within the "soft spread" direction
- Hover transition duration and easing curves
- Focus ring exact color, width, and spread values
- Alternating row background implementation approach (decoration vs theme)
- Density toggle storage mechanism and how it propagates through the widget tree
- Migration strategy for the 490+ hardcoded color references
- Commit ordering and golden test baseline capture approach
- gap package integration specifics
- Which specific Material components need NoSplash/NoRipple overrides
