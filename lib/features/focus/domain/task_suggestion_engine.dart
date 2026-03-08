import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_gtd/features/engage/domain/eisenhower.dart';
import 'package:task_gtd/features/engage/presentation/providers/engage_providers.dart';
import 'package:task_gtd/features/tasks/domain/task_model.dart';

part 'task_suggestion_engine.freezed.dart';

/// A task suggestion with reason tags explaining why it was suggested.
@freezed
abstract class SuggestedTask with _$SuggestedTask {
  const factory SuggestedTask({
    required TaskModel task,
    required List<String> reasons,
  }) = _SuggestedTask;
}

/// Suggests tasks for a focus session, sorted by Eisenhower priority.
///
/// Step 1: Filter by energy level and remaining time via [applyEngageFilters].
/// Step 2: Sort by Eisenhower priority (Q1 = Do First, first).
/// Step 3: Attach reason tags explaining each suggestion.
///
/// If no tasks match the filters, falls back to all tasks sorted by
/// Eisenhower priority with a "no filter match" reason tag.
List<SuggestedTask> suggestTasks({
  required List<TaskModel> allNextActions,
  required String? energyLevel,
  required Duration remainingTime,
}) {
  // Step 1: Energy + time filtering (reuses Phase 11 logic).
  // When energyLevel is null (energy-aware off), no energy filtering applied.
  final filtered = applyEngageFilters(
    tasks: allNextActions,
    energyFilter: energyLevel,
    timeFilter: remainingTime.inMinutes,
  );

  // Step 2+3: Sort by Eisenhower priority and map to SuggestedTask.
  if (filtered.isNotEmpty) {
    filtered.sort((a, b) {
      final aQ = Eisenhower.fromString(a.eisenhowerQuadrant).sortPriority;
      final bQ = Eisenhower.fromString(b.eisenhowerQuadrant).sortPriority;
      return aQ.compareTo(bQ);
    });

    return filtered
        .map((task) => SuggestedTask(
              task: task,
              reasons: _buildReasons(task, energyLevel, remainingTime),
            ))
        .toList();
  }

  // Fallback: no matches — return all tasks sorted by Eisenhower,
  // with a "no filter match" reason tag.
  final fallback = List<TaskModel>.of(allNextActions)
    ..sort((a, b) {
      final aQ = Eisenhower.fromString(a.eisenhowerQuadrant).sortPriority;
      final bQ = Eisenhower.fromString(b.eisenhowerQuadrant).sortPriority;
      return aQ.compareTo(bQ);
    });
  return fallback
      .map((task) => SuggestedTask(
            task: task,
            reasons: const ['no filter match — showing all tasks'],
          ))
      .toList();
}

/// Builds human-readable reason tags for why a task was suggested.
List<String> _buildReasons(
  TaskModel task,
  String? energy,
  Duration remaining,
) {
  final reasons = <String>[];
  if (energy != null && task.energyLevel == energy) {
    reasons.add('matches energy');
  }
  if (task.estimatedMinutes != null &&
      task.estimatedMinutes! <= remaining.inMinutes) {
    reasons.add('fits remaining time');
  }
  if (task.dueDate != null) {
    final daysUntilDue = task.dueDate!.difference(DateTime.now()).inDays;
    if (daysUntilDue <= 1) reasons.add('due soon');
  }
  final q = Eisenhower.fromString(task.eisenhowerQuadrant);
  if (q == Eisenhower.doFirst) reasons.add('high priority');
  return reasons;
}

/// Returns a smart default energy level based on time of day.
///
/// - Morning (6–11): 'high' — most people peak in the morning
/// - Midday (12–16): 'medium' — post-lunch dip
/// - Evening/Night: 'low' — winding down
String defaultEnergyForTimeOfDay() {
  final hour = DateTime.now().hour;
  if (hour >= 6 && hour < 12) return 'high';
  if (hour >= 12 && hour < 17) return 'medium';
  return 'low';
}
