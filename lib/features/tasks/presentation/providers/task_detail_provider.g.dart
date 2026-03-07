// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_detail_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of a single task by its [taskId].
///
/// Used by the detail panel to watch the currently selected task
/// and update the UI when any field changes.

@ProviderFor(taskDetail)
final taskDetailProvider = TaskDetailFamily._();

/// Provides a reactive stream of a single task by its [taskId].
///
/// Used by the detail panel to watch the currently selected task
/// and update the UI when any field changes.

final class TaskDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<TaskModel?>,
          TaskModel?,
          Stream<TaskModel?>
        >
    with $FutureModifier<TaskModel?>, $StreamProvider<TaskModel?> {
  /// Provides a reactive stream of a single task by its [taskId].
  ///
  /// Used by the detail panel to watch the currently selected task
  /// and update the UI when any field changes.
  TaskDetailProvider._({
    required TaskDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskDetailHash();

  @override
  String toString() {
    return r'taskDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<TaskModel?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<TaskModel?> create(Ref ref) {
    final argument = this.argument as String;
    return taskDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskDetailHash() => r'4a2d78ba83d15938993c9d784ceececd83bb6035';

/// Provides a reactive stream of a single task by its [taskId].
///
/// Used by the detail panel to watch the currently selected task
/// and update the UI when any field changes.

final class TaskDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<TaskModel?>, String> {
  TaskDetailFamily._()
    : super(
        retry: null,
        name: r'taskDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of a single task by its [taskId].
  ///
  /// Used by the detail panel to watch the currently selected task
  /// and update the UI when any field changes.

  TaskDetailProvider call(String taskId) =>
      TaskDetailProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskDetailProvider';
}

/// Notifier for task detail mutations (update fields, delete).
///
/// Provides methods for modifying a specific task while [taskDetail]
/// handles reactive reads.

@ProviderFor(TaskDetailNotifier)
final taskDetailProvider = TaskDetailNotifierFamily._();

/// Notifier for task detail mutations (update fields, delete).
///
/// Provides methods for modifying a specific task while [taskDetail]
/// handles reactive reads.
final class TaskDetailNotifierProvider
    extends $AsyncNotifierProvider<TaskDetailNotifier, void> {
  /// Notifier for task detail mutations (update fields, delete).
  ///
  /// Provides methods for modifying a specific task while [taskDetail]
  /// handles reactive reads.
  TaskDetailNotifierProvider._({
    required TaskDetailNotifierFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskDetailNotifierHash();

  @override
  String toString() {
    return r'taskDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TaskDetailNotifier create() => TaskDetailNotifier();

  @override
  bool operator ==(Object other) {
    return other is TaskDetailNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskDetailNotifierHash() =>
    r'90d907dd5ef7b7e43eb1aba067b2b86b1b632c22';

/// Notifier for task detail mutations (update fields, delete).
///
/// Provides methods for modifying a specific task while [taskDetail]
/// handles reactive reads.

final class TaskDetailNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          TaskDetailNotifier,
          AsyncValue<void>,
          void,
          FutureOr<void>,
          String
        > {
  TaskDetailNotifierFamily._()
    : super(
        retry: null,
        name: r'taskDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Notifier for task detail mutations (update fields, delete).
  ///
  /// Provides methods for modifying a specific task while [taskDetail]
  /// handles reactive reads.

  TaskDetailNotifierProvider call(String taskId) =>
      TaskDetailNotifierProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskDetailProvider';
}

/// Notifier for task detail mutations (update fields, delete).
///
/// Provides methods for modifying a specific task while [taskDetail]
/// handles reactive reads.

abstract class _$TaskDetailNotifier extends $AsyncNotifier<void> {
  late final _$args = ref.$arg as String;
  String get taskId => _$args;

  FutureOr<void> build(String taskId);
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
    element.handleCreate(ref, () => build(_$args));
  }
}
