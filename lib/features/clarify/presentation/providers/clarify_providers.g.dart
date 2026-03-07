// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clarify_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of inbox tasks for the clarify workflow.
///
/// Watches [TaskRepository.watchInboxTasks] which returns tasks with
/// status='inbox', sorted by sortOrder. The clarify page displays the
/// first item for triage.

@ProviderFor(inboxTasks)
final inboxTasksProvider = InboxTasksProvider._();

/// Provides a reactive stream of inbox tasks for the clarify workflow.
///
/// Watches [TaskRepository.watchInboxTasks] which returns tasks with
/// status='inbox', sorted by sortOrder. The clarify page displays the
/// first item for triage.

final class InboxTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a reactive stream of inbox tasks for the clarify workflow.
  ///
  /// Watches [TaskRepository.watchInboxTasks] which returns tasks with
  /// status='inbox', sorted by sortOrder. The clarify page displays the
  /// first item for triage.
  InboxTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    return inboxTasks(ref);
  }
}

String _$inboxTasksHash() => r'a1f99d6c83ec53ed17a5ef4a9d4fc3e586a984f1';

/// Notifier for clarify workflow mutations (routing tasks to GTD destinations).
///
/// Each method records a [ClarifyRouteUndo] before routing, then shows
/// an undo snackbar. The reactive [inboxTasks] stream automatically
/// removes the routed task and surfaces the next item for triage.

@ProviderFor(ClarifyMutations)
final clarifyMutationsProvider = ClarifyMutationsProvider._();

/// Notifier for clarify workflow mutations (routing tasks to GTD destinations).
///
/// Each method records a [ClarifyRouteUndo] before routing, then shows
/// an undo snackbar. The reactive [inboxTasks] stream automatically
/// removes the routed task and surfaces the next item for triage.
final class ClarifyMutationsProvider
    extends $AsyncNotifierProvider<ClarifyMutations, void> {
  /// Notifier for clarify workflow mutations (routing tasks to GTD destinations).
  ///
  /// Each method records a [ClarifyRouteUndo] before routing, then shows
  /// an undo snackbar. The reactive [inboxTasks] stream automatically
  /// removes the routed task and surfaces the next item for triage.
  ClarifyMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clarifyMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clarifyMutationsHash();

  @$internal
  @override
  ClarifyMutations create() => ClarifyMutations();
}

String _$clarifyMutationsHash() => r'f8189e2395c4d59d548eddd947373c96152882b7';

/// Notifier for clarify workflow mutations (routing tasks to GTD destinations).
///
/// Each method records a [ClarifyRouteUndo] before routing, then shows
/// an undo snackbar. The reactive [inboxTasks] stream automatically
/// removes the routed task and surfaces the next item for triage.

abstract class _$ClarifyMutations extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
