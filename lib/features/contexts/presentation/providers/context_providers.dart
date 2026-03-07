import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/features/contexts/data/context_repository.dart';
import 'package:task_gtd/features/contexts/domain/context_model.dart';

part 'context_providers.g.dart';

/// Provides a reactive stream of all GTD contexts.
///
/// Watches the context repository stream and automatically updates
/// the UI when contexts change in the database.
@riverpod
Stream<List<ContextModel>> contextList(Ref ref) {
  final repo = ref.watch(contextRepositoryProvider);
  return repo.watchAll();
}

/// Notifier for context mutations (create, update, delete).
///
/// Named [ContextMutations] to avoid Riverpod codegen name collision
/// with the [contextList] stream provider.
@riverpod
class ContextMutations extends _$ContextMutations {
  @override
  FutureOr<void> build() {
    // No state to maintain — mutations are fire-and-forget.
    // The contextList stream provider handles reactive updates.
  }

  /// Creates a new context with the given [name] and optional [icon].
  Future<void> addContext(String name, {String? icon}) async {
    final repo = ref.read(contextRepositoryProvider);
    await repo.create(name: name, icon: icon);
  }

  /// Updates a context from a [ContextModel].
  Future<void> updateContext(ContextModel context) async {
    final repo = ref.read(contextRepositoryProvider);
    await repo.update(context);
  }

  /// Soft-deletes a context.
  Future<void> deleteContext(String id) async {
    final repo = ref.read(contextRepositoryProvider);
    await repo.delete(id);
  }
}
