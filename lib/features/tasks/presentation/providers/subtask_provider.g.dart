// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subtask_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of subtasks for a given [taskId].
///
/// Watches the subtask repository stream and automatically updates
/// the UI when subtasks change in the database.

@ProviderFor(subtaskList)
final subtaskListProvider = SubtaskListFamily._();

/// Provides a reactive stream of subtasks for a given [taskId].
///
/// Watches the subtask repository stream and automatically updates
/// the UI when subtasks change in the database.

final class SubtaskListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SubtaskModel>>,
          List<SubtaskModel>,
          Stream<List<SubtaskModel>>
        >
    with
        $FutureModifier<List<SubtaskModel>>,
        $StreamProvider<List<SubtaskModel>> {
  /// Provides a reactive stream of subtasks for a given [taskId].
  ///
  /// Watches the subtask repository stream and automatically updates
  /// the UI when subtasks change in the database.
  SubtaskListProvider._({
    required SubtaskListFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'subtaskListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subtaskListHash();

  @override
  String toString() {
    return r'subtaskListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<SubtaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<SubtaskModel>> create(Ref ref) {
    final argument = this.argument as String;
    return subtaskList(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SubtaskListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subtaskListHash() => r'525ed466e0b2ae83ced373062f8c79624dc5059c';

/// Provides a reactive stream of subtasks for a given [taskId].
///
/// Watches the subtask repository stream and automatically updates
/// the UI when subtasks change in the database.

final class SubtaskListFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<SubtaskModel>>, String> {
  SubtaskListFamily._()
    : super(
        retry: null,
        name: r'subtaskListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of subtasks for a given [taskId].
  ///
  /// Watches the subtask repository stream and automatically updates
  /// the UI when subtasks change in the database.

  SubtaskListProvider call(String taskId) =>
      SubtaskListProvider._(argument: taskId, from: this);

  @override
  String toString() => r'subtaskListProvider';
}

/// Notifier for subtask mutations (add, complete, delete, reorder).
///
/// Named [SubtaskMutations] to generate `subtaskMutationsProvider`
/// (distinct from [subtaskListProvider]).

@ProviderFor(SubtaskMutations)
final subtaskMutationsProvider = SubtaskMutationsFamily._();

/// Notifier for subtask mutations (add, complete, delete, reorder).
///
/// Named [SubtaskMutations] to generate `subtaskMutationsProvider`
/// (distinct from [subtaskListProvider]).
final class SubtaskMutationsProvider
    extends $AsyncNotifierProvider<SubtaskMutations, void> {
  /// Notifier for subtask mutations (add, complete, delete, reorder).
  ///
  /// Named [SubtaskMutations] to generate `subtaskMutationsProvider`
  /// (distinct from [subtaskListProvider]).
  SubtaskMutationsProvider._({
    required SubtaskMutationsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'subtaskMutationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$subtaskMutationsHash();

  @override
  String toString() {
    return r'subtaskMutationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  SubtaskMutations create() => SubtaskMutations();

  @override
  bool operator ==(Object other) {
    return other is SubtaskMutationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$subtaskMutationsHash() => r'89c2bd3f75ea040fe4e372c7d1d10f6544b4d31c';

/// Notifier for subtask mutations (add, complete, delete, reorder).
///
/// Named [SubtaskMutations] to generate `subtaskMutationsProvider`
/// (distinct from [subtaskListProvider]).

final class SubtaskMutationsFamily extends $Family
    with
        $ClassFamilyOverride<
          SubtaskMutations,
          AsyncValue<void>,
          void,
          FutureOr<void>,
          String
        > {
  SubtaskMutationsFamily._()
    : super(
        retry: null,
        name: r'subtaskMutationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Notifier for subtask mutations (add, complete, delete, reorder).
  ///
  /// Named [SubtaskMutations] to generate `subtaskMutationsProvider`
  /// (distinct from [subtaskListProvider]).

  SubtaskMutationsProvider call(String taskId) =>
      SubtaskMutationsProvider._(argument: taskId, from: this);

  @override
  String toString() => r'subtaskMutationsProvider';
}

/// Notifier for subtask mutations (add, complete, delete, reorder).
///
/// Named [SubtaskMutations] to generate `subtaskMutationsProvider`
/// (distinct from [subtaskListProvider]).

abstract class _$SubtaskMutations extends $AsyncNotifier<void> {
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
