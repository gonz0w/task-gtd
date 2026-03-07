import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_gtd/features/capture/presentation/widgets/inline_token_detector.dart';
import 'package:task_gtd/features/contexts/presentation/providers/context_providers.dart';
import 'package:task_gtd/features/tags/presentation/providers/tag_providers.dart';
import 'package:task_gtd/features/tasks/data/task_repository.dart';

/// Applies detected inline tokens (#tags, @contexts) to a created task.
///
/// After a task is created, this function:
/// 1. Creates any new tags and associates them with the task
/// 2. Associates existing tags with the task
/// 3. Creates a new context if needed and sets it on the task
/// 4. Sets an existing context on the task
Future<void> applyTokensToTask(
  WidgetRef ref, {
  required String taskId,
  required TokenParseResult tokens,
}) async {
  if (!tokens.hasTokens) return;

  final tagMutations = ref.read(tagMutationsProvider.notifier);
  final contextMutations = ref.read(contextMutationsProvider.notifier);
  final taskRepo = ref.read(taskRepositoryProvider);

  // 1. Associate existing tags
  for (final tagId in tokens.tagIds) {
    await tagMutations.addToTask(taskId: taskId, tagId: tagId);
  }

  // 2. Create new tags and associate them
  for (final tagName in tokens.newTagNames) {
    await tagMutations.addTag(tagName);
    // Find the newly created tag by name
    final tags = await ref.read(tagListProvider.future);
    final newTag = tags.where((t) => t.name == tagName).firstOrNull;
    if (newTag != null) {
      await tagMutations.addToTask(taskId: taskId, tagId: newTag.id);
    }
  }

  // 3. Set existing context on task
  if (tokens.contextId != null) {
    await taskRepo.updateTaskContext(taskId, tokens.contextId!);
  }

  // 4. Create new context and set on task
  if (tokens.newContextName != null) {
    await contextMutations.addContext(tokens.newContextName!);
    // Find the newly created context
    final contexts = await ref.read(contextListProvider.future);
    final newCtx = contexts
        .where((c) => c.name == tokens.newContextName)
        .firstOrNull;
    if (newCtx != null) {
      await taskRepo.updateTaskContext(taskId, newCtx.id);
    }
  }
}
