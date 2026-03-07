// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'engage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides a reactive stream of tasks filtered by context ID.
///
/// Tasks come pre-sorted by Eisenhower quadrant (Do First -> Schedule ->
/// Delegate -> Drop) then by sortOrder within each quadrant, as defined
/// by the DAO's `watchTasksByContext` query.

@ProviderFor(contextTasks)
final contextTasksProvider = ContextTasksFamily._();

/// Provides a reactive stream of tasks filtered by context ID.
///
/// Tasks come pre-sorted by Eisenhower quadrant (Do First -> Schedule ->
/// Delegate -> Drop) then by sortOrder within each quadrant, as defined
/// by the DAO's `watchTasksByContext` query.

final class ContextTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a reactive stream of tasks filtered by context ID.
  ///
  /// Tasks come pre-sorted by Eisenhower quadrant (Do First -> Schedule ->
  /// Delegate -> Drop) then by sortOrder within each quadrant, as defined
  /// by the DAO's `watchTasksByContext` query.
  ContextTasksProvider._({
    required ContextTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'contextTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$contextTasksHash();

  @override
  String toString() {
    return r'contextTasksProvider'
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
    return contextTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ContextTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$contextTasksHash() => r'987ee0f54aab8cddb0f9786950d7831f6a9ed8bf';

/// Provides a reactive stream of tasks filtered by context ID.
///
/// Tasks come pre-sorted by Eisenhower quadrant (Do First -> Schedule ->
/// Delegate -> Drop) then by sortOrder within each quadrant, as defined
/// by the DAO's `watchTasksByContext` query.

final class ContextTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  ContextTasksFamily._()
    : super(
        retry: null,
        name: r'contextTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive stream of tasks filtered by context ID.
  ///
  /// Tasks come pre-sorted by Eisenhower quadrant (Do First -> Schedule ->
  /// Delegate -> Drop) then by sortOrder within each quadrant, as defined
  /// by the DAO's `watchTasksByContext` query.

  ContextTasksProvider call(String contextId) =>
      ContextTasksProvider._(argument: contextId, from: this);

  @override
  String toString() => r'contextTasksProvider';
}

/// Provides a reactive count of active tasks in a given context.
///
/// Used for sidebar count badges (e.g., "@computer (12)").
/// Watches the same underlying stream as contextTasks and maps to length.

@ProviderFor(contextTaskCount)
final contextTaskCountProvider = ContextTaskCountFamily._();

/// Provides a reactive count of active tasks in a given context.
///
/// Used for sidebar count badges (e.g., "@computer (12)").
/// Watches the same underlying stream as contextTasks and maps to length.

final class ContextTaskCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Provides a reactive count of active tasks in a given context.
  ///
  /// Used for sidebar count badges (e.g., "@computer (12)").
  /// Watches the same underlying stream as contextTasks and maps to length.
  ContextTaskCountProvider._({
    required ContextTaskCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'contextTaskCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$contextTaskCountHash();

  @override
  String toString() {
    return r'contextTaskCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    final argument = this.argument as String;
    return contextTaskCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ContextTaskCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$contextTaskCountHash() => r'e1acc0a9f6485ba9f1cbf48113211e842581873a';

/// Provides a reactive count of active tasks in a given context.
///
/// Used for sidebar count badges (e.g., "@computer (12)").
/// Watches the same underlying stream as contextTasks and maps to length.

final class ContextTaskCountFamily extends $Family
    with $FunctionalFamilyOverride<Stream<int>, String> {
  ContextTaskCountFamily._()
    : super(
        retry: null,
        name: r'contextTaskCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a reactive count of active tasks in a given context.
  ///
  /// Used for sidebar count badges (e.g., "@computer (12)").
  /// Watches the same underlying stream as contextTasks and maps to length.

  ContextTaskCountProvider call(String contextId) =>
      ContextTaskCountProvider._(argument: contextId, from: this);

  @override
  String toString() => r'contextTaskCountProvider';
}
