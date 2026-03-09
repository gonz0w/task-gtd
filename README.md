# TaskGTD

A cross-platform desktop GTD task manager with Context + Eisenhower hybrid views, CRDT sync, habit tracking, and focus mode.

---

## Features

- **Full GTD pipeline** -- Capture, Clarify, Organize, Engage. Every task flows through a real workflow so nothing falls through the cracks.
- **Context x Energy x Time x Eisenhower filtering** -- Contexts filter what's available, Eisenhower ranks what matters, energy and time estimates refine further. See exactly the tasks that fit your current moment.
- **Habit tracking with compassionate streaks** -- Daily habits with grace periods, heatmap visualization, and a habit-task bridge that auto-completes habits when linked tasks are done.
- **Time-boxed focus mode** -- Pick a duration, get energy-aware task suggestions, work in single-task view with a countdown timer, pause/resume, and session summaries.
- **Weekly review guided wizard** -- 5-step GTD Reflect stage (empty inbox, review next actions, review projects, review waiting for, review someday/maybe) with a dashboard and streak tracking.
- **File-level CRDT sync** -- Sync via iCloud (macOS) or Syncthing (Linux) with automatic conflict resolution. No server, no account, no cloud dependency.
- **Local-first, privacy-preserving** -- All data stays on your device. Your tasks are yours.
- **Warm, Wunderlist-inspired design** -- Friendly aesthetic with dark and light themes, adjustable display density, and polished animations.
- **Keyboard-first** -- Comprehensive shortcuts for power users. Quick capture, navigation, task actions, and batch operations all from the keyboard.
- **Batch operations** -- Multi-select tasks with Ctrl+Click, Shift+Click, or Ctrl+A. Batch complete, delete, move, set priority, or set energy with single-step undo.
- **Natural language capture** -- Type `#tags`, `@contexts`, `!priority`, `~time` tokens inline. Date phrases like "tomorrow" or "next Friday" are parsed automatically.
- **Search** -- Global keyword search across all tasks and views.

## Platforms

- **Linux** (primary)
- **macOS** (primary)

Built with Flutter desktop. No web or mobile versions.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.11
- Dart (included with Flutter)
- Linux: GTK development headers (`sudo apt install libgtk-3-dev`)
- macOS: Xcode command line tools

### Install & Run

```bash
git clone https://github.com/your-username/task-gtd.git
cd task-gtd
flutter pub get
flutter run -d linux    # Linux
flutter run -d macos    # macOS
```

## Build

```bash
flutter build linux     # Linux release build
flutter build macos     # macOS release build
```

## Documentation

- **[User Guide](docs/USER_GUIDE.md)** -- Comprehensive guide to all features, workflows, and tips
- **[Keyboard Shortcuts](docs/KEYBOARD_SHORTCUTS.md)** -- Complete shortcut reference grouped by category

## Tech Stack

| Component | Technology |
|-----------|------------|
| Framework | [Flutter](https://flutter.dev) (desktop) |
| Database | [Drift](https://drift.simonbinder.eu/) (SQLite) |
| Sync | [CRDT](https://en.wikipedia.org/wiki/Conflict-free_replicated_data_type) via drift_crdt |
| State Management | [Riverpod](https://riverpod.dev/) |
| Code Generation | [Freezed](https://pub.dev/packages/freezed) |
| Routing | [go_router](https://pub.dev/packages/go_router) |
| Theming | [flex_color_scheme](https://pub.dev/packages/flex_color_scheme) |

## License

TBD
