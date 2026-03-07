import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';

part 'capture_providers.g.dart';

/// Notifier for quick-capture task mutations.
///
/// Wraps [TaskRepository.createTask] with capture-specific defaults:
/// all captured tasks land in Inbox with status='inbox'.
@riverpod
class CaptureMutations extends _$CaptureMutations {
  @override
  FutureOr<void> build() {
    // No state — mutations are fire-and-forget.
    // The taskList stream provider handles reactive updates.
  }

  /// Captures a task into the Inbox.
  ///
  /// [title] is the task title (with date text already removed if applicable).
  /// [dueDate] is the NLP-parsed due date, if detected.
  /// [deferDate] is an optional defer/start date.
  /// [notes] is optional notes content.
  Future<String> captureTask(
    String title, {
    DateTime? dueDate,
    DateTime? deferDate,
    String? notes,
  }) async {
    final repo = ref.read(taskRepositoryProvider);
    return repo.createTask(
      title: title,
      dueDate: dueDate,
      deferDate: deferDate,
      notes: notes,
    );
  }
}
