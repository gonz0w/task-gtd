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
///
/// Uses [keepAlive] with a short timer to prevent disposal during
/// loading state when the detail panel is quickly opened and closed
/// (e.g., during AnimatedSize transitions).

@ProviderFor(taskDetail)
final taskDetailProvider = TaskDetailFamily._();

/// Provides a reactive stream of a single task by its [taskId].
///
/// Used by the detail panel to watch the currently selected task
/// and update the UI when any field changes.
///
/// Uses [keepAlive] with a short timer to prevent disposal during
/// loading state when the detail panel is quickly opened and closed
/// (e.g., during AnimatedSize transitions).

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
  ///
  /// Uses [keepAlive] with a short timer to prevent disposal during
  /// loading state when the detail panel is quickly opened and closed
  /// (e.g., during AnimatedSize transitions).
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

String _$taskDetailHash() => r'4a9cfbee936941514c3d2abbcc846ec9d86ccc31';

/// Provides a reactive stream of a single task by its [taskId].
///
/// Used by the detail panel to watch the currently selected task
/// and update the UI when any field changes.
///
/// Uses [keepAlive] with a short timer to prevent disposal during
/// loading state when the detail panel is quickly opened and closed
/// (e.g., during AnimatedSize transitions).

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
  ///
  /// Uses [keepAlive] with a short timer to prevent disposal during
  /// loading state when the detail panel is quickly opened and closed
  /// (e.g., during AnimatedSize transitions).

  TaskDetailProvider call(String taskId) =>
      TaskDetailProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskDetailProvider';
}

/// Notifier for task detail mutations (update fields, delete).
///
/// Named [TaskDetailMutations] to avoid Riverpod codegen name collision
/// with the [taskDetail] stream provider (both would generate
/// `taskDetailProvider`).

@ProviderFor(TaskDetailMutations)
final taskDetailMutationsProvider = TaskDetailMutationsFamily._();

/// Notifier for task detail mutations (update fields, delete).
///
/// Named [TaskDetailMutations] to avoid Riverpod codegen name collision
/// with the [taskDetail] stream provider (both would generate
/// `taskDetailProvider`).
final class TaskDetailMutationsProvider
    extends $AsyncNotifierProvider<TaskDetailMutations, void> {
  /// Notifier for task detail mutations (update fields, delete).
  ///
  /// Named [TaskDetailMutations] to avoid Riverpod codegen name collision
  /// with the [taskDetail] stream provider (both would generate
  /// `taskDetailProvider`).
  TaskDetailMutationsProvider._({
    required TaskDetailMutationsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskDetailMutationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskDetailMutationsHash();

  @override
  String toString() {
    return r'taskDetailMutationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TaskDetailMutations create() => TaskDetailMutations();

  @override
  bool operator ==(Object other) {
    return other is TaskDetailMutationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskDetailMutationsHash() =>
    r'e3465663a4b076aea401c1c8d244398ef89c1c8c';

/// Notifier for task detail mutations (update fields, delete).
///
/// Named [TaskDetailMutations] to avoid Riverpod codegen name collision
/// with the [taskDetail] stream provider (both would generate
/// `taskDetailProvider`).

final class TaskDetailMutationsFamily extends $Family
    with
        $ClassFamilyOverride<
          TaskDetailMutations,
          AsyncValue<void>,
          void,
          FutureOr<void>,
          String
        > {
  TaskDetailMutationsFamily._()
    : super(
        retry: null,
        name: r'taskDetailMutationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Notifier for task detail mutations (update fields, delete).
  ///
  /// Named [TaskDetailMutations] to avoid Riverpod codegen name collision
  /// with the [taskDetail] stream provider (both would generate
  /// `taskDetailProvider`).

  TaskDetailMutationsProvider call(String taskId) =>
      TaskDetailMutationsProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskDetailMutationsProvider';
}

/// Notifier for task detail mutations (update fields, delete).
///
/// Named [TaskDetailMutations] to avoid Riverpod codegen name collision
/// with the [taskDetail] stream provider (both would generate
/// `taskDetailProvider`).

abstract class _$TaskDetailMutations extends $AsyncNotifier<void> {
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
