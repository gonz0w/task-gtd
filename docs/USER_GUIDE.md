# TaskGTD User Guide

Welcome to TaskGTD, a cross-platform desktop task manager built on the Getting Things Done (GTD) methodology. TaskGTD is designed for Linux and macOS, runs entirely on your device, and syncs via simple file-level mechanisms like iCloud or Syncthing -- no cloud accounts or servers needed.

This guide covers every major feature of the app. For a quick reference of all keyboard shortcuts, see [Keyboard Shortcuts](KEYBOARD_SHORTCUTS.md).

---

## Table of Contents

1. [Overview](#overview)
2. [The GTD Pipeline](#the-gtd-pipeline)
3. [Engage: Context + Eisenhower](#engage-context--eisenhower)
4. [Energy & Time Filtering](#energy--time-filtering)
5. [Habit Tracking](#habit-tracking)
6. [Focus Mode](#focus-mode)
7. [Weekly Review](#weekly-review)
8. [Sync](#sync)
9. [Settings](#settings)
10. [Search](#search)
11. [Batch Operations](#batch-operations)

---

## Overview

TaskGTD implements the full GTD workflow: **Capture, Clarify, Organize, Engage**. Every task flows through this pipeline so nothing falls through the cracks and you always know what to do next in your current context.

**Key highlights:**

- **Local-first** -- all your data stays on your device
- **File-level sync** via iCloud (macOS) or Syncthing (Linux/cross-platform)
- **GTD + Eisenhower hybrid** -- contexts filter what's available, Eisenhower ranks what matters
- **Warm, approachable design** inspired by Wunderlist
- **Keyboard-first** with comprehensive shortcuts for power users
- **Dark and light themes** with adjustable display density

---

## The GTD Pipeline

TaskGTD's core workflow follows the four stages of GTD:

### Capture

Get tasks out of your head and into the system as fast as possible.

- **Quick Capture** (`Ctrl+Shift+N` / `Cmd+Shift+N`): Opens a quick-add dialog from anywhere in the app. Type your task and press Enter.
- **Natural language dates**: Type phrases like "tomorrow", "next Friday", or "in 3 days" and TaskGTD parses them into due dates automatically.
- **Natural language tokens**: Use inline tokens for quick property assignment:
  - `#tag` to add tags
  - `@context` to set a context
  - `!high`, `!med`, `!low` for Eisenhower priority
  - `~5m`, `~15m`, `~30m`, `~1h`, `~2h` for time estimates
- **Inbox**: All newly captured tasks land in your Inbox for processing.

### Clarify

Process your Inbox to decide what each task means and what to do with it.

- Open the **Inbox** view (`Ctrl+1` / `Cmd+1`) to see unprocessed tasks.
- For each task, apply the GTD decision tree:
  - **Is it actionable?** If not, delete it or move to Someday/Maybe.
  - **Is it a multi-step outcome?** Create a Project.
  - **Can you do it in under 2 minutes?** Do it now, then mark complete.
  - **Are you the right person?** If not, delegate (Waiting For).
  - **Does it have a specific date?** Schedule it.
  - **Otherwise?** It's a Next Action -- assign a context and move it.

### Organize

Structure your tasks into the right buckets:

- **Projects**: Group related tasks into projects. Projects can have subtasks and dependencies.
- **Areas**: Long-running areas of responsibility (e.g., "Health", "Finance").
- **Contexts**: Where or how you can do the task (e.g., "@computer", "@errands", "@phone").
- **Tags**: Flexible labels for cross-cutting categorization.
- **Views**: Inbox, Today, Upcoming, Next Actions, Someday/Maybe, Waiting For, Logbook.

---

## Engage: Context + Eisenhower

This is TaskGTD's core innovation and what sets it apart from other task managers.

### The Problem

Most GTD apps ignore priority. Most priority apps ignore context. You end up with a ranked list of tasks you can't actually do right now, or a context-filtered list with no sense of what matters most.

### The Solution

TaskGTD combines both approaches:

1. **Contexts filter what's available** -- what CAN you do right now? If you're at your computer, you only see @computer tasks. If you're running errands, you see @errands tasks.
2. **Eisenhower ranks what you should do** -- within those filtered tasks, the Eisenhower matrix (Do First, Schedule, Delegate, Eliminate) helps you pick the most important one.

### Next Actions View

The **Next Actions** view (`Ctrl+4` / `Cmd+4`) is where you engage with your tasks:

- Select one or more contexts to filter by your current situation
- Tasks are organized by Eisenhower quadrant within each context
- **Deferred tasks** automatically appear when their defer date arrives
- Switch between contexts as your situation changes throughout the day

### Eisenhower Quadrants

- **Do First** (Urgent + Important): Handle these immediately
- **Schedule** (Not Urgent + Important): Plan time for these
- **Delegate** (Urgent + Not Important): Hand off if possible
- **Eliminate** (Not Urgent + Not Important): Consider dropping these

---

## Energy & Time Filtering

Beyond context and priority, TaskGTD lets you filter by your current energy level and available time.

### Energy Levels

Assign an energy level to each task:
- **High**: Requires deep focus and mental effort
- **Medium**: Moderate concentration needed
- **Low**: Can be done on autopilot

### Time Estimates

Assign a time estimate to each task: 5 min, 15 min, 30 min, 1 hour, or 2 hours.

### Triple Filter

In the Next Actions view, combine all three filters:

- **Context** -- where you are / what tools you have
- **Energy** -- how much mental energy you have right now
- **Time** -- how much time you have available

This triple filter (Context x Energy x Time) surfaces exactly the tasks that fit your current moment. If a task has no energy or time value set, it passes through filters by default -- you won't miss tasks just because you haven't fully categorized them.

Use the **"Show All" reset** to clear filters and see everything again.

### Smart Suggestions

When filters result in few tasks, TaskGTD suggests filter adjustments that would reveal additional tasks, sorted by impact (most additional tasks first).

---

## Habit Tracking

TaskGTD includes built-in habit tracking that integrates with your task workflow.

### Creating Habits

- Navigate to the **Habits** section in the sidebar
- Create a new habit with a name, optional emoji icon, and optional description
- Habits can be linked to recurring tasks for automatic tracking

### Daily Completions

- Mark habits complete each day from the habits view
- Completions are tracked per calendar day
- Duplicate completions on the same day are prevented automatically

### Compassionate Streaks

TaskGTD uses a "compassionate streak" model with configurable grace periods:

- A streak continues even if you miss a day, as long as it falls within your grace period
- The default grace period is configurable in Settings
- This approach reduces the anxiety of "breaking a streak" while still encouraging consistency

### Heatmap Visualization

- View your habit history as a color-coded heatmap grid
- Quickly see patterns and consistency at a glance

### Habit-Task Bridge

- Link a habit to a recurring task
- When you complete the recurring task, the habit is automatically marked complete for that day
- Works in both directions: completing the habit from the habits view also works independently

### Backfill

- Forgot to log a habit? You can backfill previous days
- Backfill only applies to habit completions (does not retroactively create tasks)

---

## Focus Mode

Focus Mode helps you work on a single task at a time with a countdown timer.

### Starting a Session

1. Navigate to the **Focus** section in the sidebar
2. Choose a duration from the presets (or set a custom duration)
3. TaskGTD suggests tasks that fit your available time and current energy level
4. Select a task (or let the energy-aware suggestion engine pick one)
5. Start the session

### During a Session

- **Single-task view**: The selected task fills the screen with its details and subtasks
- **Countdown timer**: A visual timer ring shows remaining time
- **Pause/Resume**: Pause the timer if you need a break
- **Subtask tracking**: Check off subtasks as you work through them
- **Wakelock**: Your screen stays awake during an active session

### Session Summary

When the timer ends or you finish early:
- See a summary of what you accomplished
- Tasks completed during the session are highlighted
- Celebration effects for completed tasks

### Sidebar Integration

- The sidebar automatically collapses when a focus session starts to minimize distractions
- Session status is visible even with the sidebar collapsed

---

## Weekly Review

The Weekly Review is the "Reflect" stage of GTD -- a regular check-in to keep your system trustworthy.

### Guided Wizard

TaskGTD provides a 5-step guided wizard for your weekly review:

1. **Empty Inbox**: Process all remaining inbox items to zero
2. **Review Next Actions**: Go through each next action -- is it still relevant? Still the right context/priority?
3. **Review Projects**: Check each active project -- what's the next action? Any stalled projects?
4. **Review Waiting For**: Follow up on delegated items -- any responses? Need to ping anyone?
5. **Review Someday/Maybe**: Scan your someday list -- anything ready to activate? Anything to delete?

### Navigation

- Use **PgDown / Right Arrow** to advance to the next step
- Use **PgUp / Left Arrow** to go back
- Press **Enter** to mark the current step complete
- Press **Escape** to exit the review

### Dashboard

- Review completion streak tracking
- Project health overview
- Quick stats on your GTD system's state

### Review Day

Configure which day of the week you do your review in **Settings > Workflow**.

---

## Sync

TaskGTD syncs your data between devices using file-level synchronization -- no server or account required.

### How It Works

- Your task database is stored as a local file
- Sync works by sharing that file through a file sync service
- CRDT (Conflict-free Replicated Data Type) technology handles merge conflicts automatically
- Changes made on different devices are merged without data loss

### Supported Sync Methods

- **iCloud Drive** (macOS): Point TaskGTD to an iCloud Drive folder
- **Syncthing** (Linux / cross-platform): Set up a shared Syncthing folder

### Setup

1. Go to **Settings > Sync** (`Ctrl+,` / `Cmd+,`)
2. Enable sync
3. Choose your sync directory
4. That's it -- TaskGTD handles the rest

### Conflict Resolution

- Conflicts are resolved automatically using CRDT merge strategies
- No manual conflict resolution is needed
- The sync engine gracefully handles unknown columns from newer app versions

---

## Settings

Access Settings with `Ctrl+,` (`Cmd+,` on macOS) or from the sidebar.

### Appearance

- **Theme**: Switch between dark and light mode
- **Display Density**: Adjust spacing (comfortable, compact)

### Workflow

- **Default values**: Set defaults for new tasks (priority, energy, etc.)
- **Review day**: Choose which day of the week to do your weekly review
- **Habit grace period**: Configure the compassionate streak grace period

### Sync

- **Enable/Disable**: Toggle file-level sync on or off
- **Sync directory**: Choose the folder for sync data
- **Sync history**: View recent sync operations

### About

- App version and build information

---

## Search

Search across all your tasks with **Ctrl+K** or **Ctrl+F** (`Cmd+K` / `Cmd+F` on macOS).

- **Global keyword search**: Finds matching tasks across all views and statuses
- Results update as you type
- Navigate results with **Arrow keys** and select with **Enter**
- Press **Escape** to close search

---

## Batch Operations

TaskGTD supports selecting and acting on multiple tasks at once.

### Selecting Tasks

- **Ctrl+Click** (`Cmd+Click`): Toggle individual task selection
- **Shift+Click**: Select a range of tasks between the last-clicked and current task
- **Ctrl+A** (`Cmd+A`): Select all visible tasks
- **Escape**: Clear the current selection

### Batch Actions

When multiple tasks are selected, a batch action bar appears at the bottom of the screen:

- **Complete**: Mark all selected tasks as done
- **Delete**: Remove all selected tasks
- **Set Priority**: Apply an Eisenhower quadrant to all selected tasks
- **Set Energy**: Apply an energy level to all selected tasks
- **Move**: Move all selected tasks to a destination (Next Actions, Someday, Waiting For, or a specific project)

### Right-Click Menu

Right-click on a selected task to see a batch-aware context menu showing the count of affected tasks.

### Undo

Each batch operation creates a single undo action. Press **Ctrl+Z** (`Cmd+Z`) to undo the entire batch in one step.

---

## Tips & Tricks

- **Keyboard-first**: Almost everything can be done from the keyboard. Press `?` to see all shortcuts or check the [Keyboard Shortcuts](KEYBOARD_SHORTCUTS.md) reference.
- **Process Inbox to zero**: The most important GTD habit. Try to empty your inbox at least once a day.
- **Use contexts**: They're the key to seeing only what you can actually do right now.
- **Weekly review**: Set a recurring calendar reminder. Consistency matters more than perfection.
- **Natural language capture**: Type fast, categorize later. Use `#tags`, `@contexts`, `!priority`, and `~time` tokens to speed up capture.
- **Focus sessions**: When you're struggling to start, pick a short focus session (15 or 25 minutes). The timer creates helpful urgency.

---

*For the complete keyboard shortcut reference, see [Keyboard Shortcuts](KEYBOARD_SHORTCUTS.md).*
