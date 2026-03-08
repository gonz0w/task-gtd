import 'package:flutter/material.dart';

/// The 5 GTD Reflect steps for a weekly review session.
///
/// Each step has a display title, description, and icon.
/// The built-in `Enum.index` (0-4) serves as the step index.
/// The review wizard walks through these sequentially.
enum ReviewStep {
  emptyInbox(
    'Empty Inbox',
    'Process all inbox items to zero',
    Icons.inbox_rounded,
  ),
  reviewNextActions(
    'Review Next Actions',
    'Check each next action is still relevant',
    Icons.playlist_play_rounded,
  ),
  reviewProjects(
    'Review Projects',
    'Ensure every project has a next action',
    Icons.folder_rounded,
  ),
  reviewWaitingFor(
    'Review Waiting For',
    'Follow up on delegated items',
    Icons.hourglass_empty_rounded,
  ),
  reviewSomedayMaybe(
    'Review Someday/Maybe',
    'Promote or remove stale items',
    Icons.lightbulb_outline_rounded,
  );

  const ReviewStep(this.title, this.description, this.icon);

  /// Human-readable step title.
  final String title;

  /// Brief description of what to do in this step.
  final String description;

  /// Icon for display in the wizard UI.
  final IconData icon;

  /// Resolves a step from its integer index, clamped to valid range.
  static ReviewStep fromIndex(int i) =>
      ReviewStep.values[i.clamp(0, 4)];
}
