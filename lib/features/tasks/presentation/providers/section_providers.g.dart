// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches completed tasks for the Logbook view.
///
/// Returns tasks ordered by completedAt DESC (most recent first).

@ProviderFor(completedTasks)
final completedTasksProvider = CompletedTasksProvider._();

/// Watches completed tasks for the Logbook view.
///
/// Returns tasks ordered by completedAt DESC (most recent first).

final class CompletedTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Watches completed tasks for the Logbook view.
  ///
  /// Returns tasks ordered by completedAt DESC (most recent first).
  CompletedTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'completedTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$completedTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    return completedTasks(ref);
  }
}

String _$completedTasksHash() => r'b48304f43e60d83ed76b531f2613abf51cf880ac';

/// Watches someday/maybe tasks.

@ProviderFor(somedayTasks)
final somedayTasksProvider = SomedayTasksProvider._();

/// Watches someday/maybe tasks.

final class SomedayTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Watches someday/maybe tasks.
  SomedayTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'somedayTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$somedayTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    return somedayTasks(ref);
  }
}

String _$somedayTasksHash() => r'8a91d30fb2efeec1bf1cc8c23e603ff378b26a2a';

/// Watches waiting-for (delegated) tasks.

@ProviderFor(waitingForTasks)
final waitingForTasksProvider = WaitingForTasksProvider._();

/// Watches waiting-for (delegated) tasks.

final class WaitingForTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Watches waiting-for (delegated) tasks.
  WaitingForTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'waitingForTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$waitingForTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    return waitingForTasks(ref);
  }
}

String _$waitingForTasksHash() => r'4d6b9eb1b1b6c88e5b83e77b39f36a24fd842c92';

/// Count provider for someday tasks — used for sidebar badge.

@ProviderFor(somedayCount)
final somedayCountProvider = SomedayCountProvider._();

/// Count provider for someday tasks — used for sidebar badge.

final class SomedayCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Count provider for someday tasks — used for sidebar badge.
  SomedayCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'somedayCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$somedayCountHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return somedayCount(ref);
  }
}

String _$somedayCountHash() => r'bac175b62ecf0a329c0608377c9524302cbdcad8';

/// Count provider for waiting-for tasks — used for sidebar badge.

@ProviderFor(waitingForCount)
final waitingForCountProvider = WaitingForCountProvider._();

/// Count provider for waiting-for tasks — used for sidebar badge.

final class WaitingForCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Count provider for waiting-for tasks — used for sidebar badge.
  WaitingForCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'waitingForCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$waitingForCountHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return waitingForCount(ref);
  }
}

String _$waitingForCountHash() => r'7d3997929152392b30a4ca5b91fdfcee40b35590';
