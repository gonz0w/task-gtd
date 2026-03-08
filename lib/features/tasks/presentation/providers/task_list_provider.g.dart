// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of tasks for a given [section].
///
/// Watches the task repository stream and automatically updates
/// the UI when tasks change in the database.

@ProviderFor(taskList)
final taskListProvider = TaskListFamily._();

/// Provides a reactive stream of tasks for a given [section].
///
/// Watches the task repository stream and automatically updates
/// the UI when tasks change in the database.

final class TaskListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a reactive stream of tasks for a given [section].
  ///
  /// Watches the task repository stream and automatically updates
  /// the UI when tasks change in the database.
  TaskListProvider._({
    required TaskListFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskListHash();

  @override
  String toString() {
    return r'taskListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    final argument = this.argument as String;
    return taskList(ref, section: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskListHash() => r'eb4beb2269f5e23597e6419ae6b85e6ff7089485';

/// Provides a reactive stream of tasks for a given [section].
///
/// Watches the task repository stream and automatically updates
/// the UI when tasks change in the database.

final class TaskListFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  TaskListFamily._()
    : super(
        retry: null,
        name: r'taskListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of tasks for a given [section].
  ///
  /// Watches the task repository stream and automatically updates
  /// the UI when tasks change in the database.

  TaskListProvider call({String section = 'inbox'}) =>
      TaskListProvider._(argument: section, from: this);

  @override
  String toString() => r'taskListProvider';
}

/// Provides a reactive stream of the task count for sidebar badges.

@ProviderFor(taskCount)
final taskCountProvider = TaskCountProvider._();

/// Provides a reactive stream of the task count for sidebar badges.

final class TaskCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Provides a reactive stream of the task count for sidebar badges.
  TaskCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskCountHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return taskCount(ref);
  }
}

String _$taskCountHash() => r'539dfa62657dc3e72556a52a28cd5c63ea253c7e';

/// Watches the count of inbox tasks only — for sidebar Inbox badge.
///
/// Unlike [taskCount] which counts all active tasks, this only counts
/// tasks with status='inbox'.

@ProviderFor(inboxCount)
final inboxCountProvider = InboxCountProvider._();

/// Watches the count of inbox tasks only — for sidebar Inbox badge.
///
/// Unlike [taskCount] which counts all active tasks, this only counts
/// tasks with status='inbox'.

final class InboxCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Watches the count of inbox tasks only — for sidebar Inbox badge.
  ///
  /// Unlike [taskCount] which counts all active tasks, this only counts
  /// tasks with status='inbox'.
  InboxCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxCountHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return inboxCount(ref);
  }
}

String _$inboxCountHash() => r'b7ca6bca42d83586bb4161f1b9c99d62222e2597';

/// Notifier for task mutations (add, complete, delete).
///
/// Provides methods for modifying tasks while the [taskList] provider
/// handles reactive reads. Destructive actions record undo actions
/// and show snackbar notifications.

@ProviderFor(TaskMutations)
final taskMutationsProvider = TaskMutationsProvider._();

/// Notifier for task mutations (add, complete, delete).
///
/// Provides methods for modifying tasks while the [taskList] provider
/// handles reactive reads. Destructive actions record undo actions
/// and show snackbar notifications.
final class TaskMutationsProvider
    extends $AsyncNotifierProvider<TaskMutations, void> {
  /// Notifier for task mutations (add, complete, delete).
  ///
  /// Provides methods for modifying tasks while the [taskList] provider
  /// handles reactive reads. Destructive actions record undo actions
  /// and show snackbar notifications.
  TaskMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskMutationsHash();

  @$internal
  @override
  TaskMutations create() => TaskMutations();
}

String _$taskMutationsHash() => r'fe1ed9ab18004f22b0e92e586a1862869b227fcb';

/// Notifier for task mutations (add, complete, delete).
///
/// Provides methods for modifying tasks while the [taskList] provider
/// handles reactive reads. Destructive actions record undo actions
/// and show snackbar notifications.

abstract class _$TaskMutations extends $AsyncNotifier<void> {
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
