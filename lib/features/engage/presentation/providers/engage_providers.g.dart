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

/// Provides a reactive stream of all next-action tasks.
///
/// Returns all tasks with status='next_action', not completed, not deleted,
/// not deferred. Sorted by Eisenhower quadrant ASC then due date ASC.

@ProviderFor(nextActionTasks)
final nextActionTasksProvider = NextActionTasksProvider._();

/// Provides a reactive stream of all next-action tasks.
///
/// Returns all tasks with status='next_action', not completed, not deleted,
/// not deferred. Sorted by Eisenhower quadrant ASC then due date ASC.

final class NextActionTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a reactive stream of all next-action tasks.
  ///
  /// Returns all tasks with status='next_action', not completed, not deleted,
  /// not deferred. Sorted by Eisenhower quadrant ASC then due date ASC.
  NextActionTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nextActionTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nextActionTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    return nextActionTasks(ref);
  }
}

String _$nextActionTasksHash() => r'620bdd6f9bb38187f198bdb01f2a6654d2a6f095';

/// Provides a filtered stream of next-action tasks by context IDs.
///
/// Watches the repository's next-action stream and filters to only tasks
/// whose contextId is in the provided [contextIds] set. If contextIds is
/// empty, returns all tasks (no filtering). Powers the multi-context
/// filter with OR logic.

@ProviderFor(filteredNextActionTasks)
final filteredNextActionTasksProvider = FilteredNextActionTasksFamily._();

/// Provides a filtered stream of next-action tasks by context IDs.
///
/// Watches the repository's next-action stream and filters to only tasks
/// whose contextId is in the provided [contextIds] set. If contextIds is
/// empty, returns all tasks (no filtering). Powers the multi-context
/// filter with OR logic.

final class FilteredNextActionTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a filtered stream of next-action tasks by context IDs.
  ///
  /// Watches the repository's next-action stream and filters to only tasks
  /// whose contextId is in the provided [contextIds] set. If contextIds is
  /// empty, returns all tasks (no filtering). Powers the multi-context
  /// filter with OR logic.
  FilteredNextActionTasksProvider._({
    required FilteredNextActionTasksFamily super.from,
    required Set<String> super.argument,
  }) : super(
         retry: null,
         name: r'filteredNextActionTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filteredNextActionTasksHash();

  @override
  String toString() {
    return r'filteredNextActionTasksProvider'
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
    final argument = this.argument as Set<String>;
    return filteredNextActionTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FilteredNextActionTasksProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filteredNextActionTasksHash() =>
    r'8860693839909702418029b3fe4cca3226fc13f4';

/// Provides a filtered stream of next-action tasks by context IDs.
///
/// Watches the repository's next-action stream and filters to only tasks
/// whose contextId is in the provided [contextIds] set. If contextIds is
/// empty, returns all tasks (no filtering). Powers the multi-context
/// filter with OR logic.

final class FilteredNextActionTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, Set<String>> {
  FilteredNextActionTasksFamily._()
    : super(
        retry: null,
        name: r'filteredNextActionTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a filtered stream of next-action tasks by context IDs.
  ///
  /// Watches the repository's next-action stream and filters to only tasks
  /// whose contextId is in the provided [contextIds] set. If contextIds is
  /// empty, returns all tasks (no filtering). Powers the multi-context
  /// filter with OR logic.

  FilteredNextActionTasksProvider call(Set<String> contextIds) =>
      FilteredNextActionTasksProvider._(argument: contextIds, from: this);

  @override
  String toString() => r'filteredNextActionTasksProvider';
}

/// Provides a reactive stream of newly available tasks.
///
/// Returns tasks whose defer date arrived within the last 24 hours —
/// the "Became available today" set.

@ProviderFor(newlyAvailableTasks)
final newlyAvailableTasksProvider = NewlyAvailableTasksProvider._();

/// Provides a reactive stream of newly available tasks.
///
/// Returns tasks whose defer date arrived within the last 24 hours —
/// the "Became available today" set.

final class NewlyAvailableTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a reactive stream of newly available tasks.
  ///
  /// Returns tasks whose defer date arrived within the last 24 hours —
  /// the "Became available today" set.
  NewlyAvailableTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'newlyAvailableTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$newlyAvailableTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    return newlyAvailableTasks(ref);
  }
}

String _$newlyAvailableTasksHash() =>
    r'743b2a051cb9551248e6a9b6acca98550cd001a8';

/// State notifier holding the selected context IDs for the
/// multi-context filter on the Next Actions view.
///
/// Default state: empty set (show all contexts / no filter active).
/// Uses OR logic: shows tasks matching ANY selected context.

@ProviderFor(SelectedContextFilter)
final selectedContextFilterProvider = SelectedContextFilterProvider._();

/// State notifier holding the selected context IDs for the
/// multi-context filter on the Next Actions view.
///
/// Default state: empty set (show all contexts / no filter active).
/// Uses OR logic: shows tasks matching ANY selected context.
final class SelectedContextFilterProvider
    extends $NotifierProvider<SelectedContextFilter, Set<String>> {
  /// State notifier holding the selected context IDs for the
  /// multi-context filter on the Next Actions view.
  ///
  /// Default state: empty set (show all contexts / no filter active).
  /// Uses OR logic: shows tasks matching ANY selected context.
  SelectedContextFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedContextFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedContextFilterHash();

  @$internal
  @override
  SelectedContextFilter create() => SelectedContextFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$selectedContextFilterHash() =>
    r'8911af673675fe0a6209300e8be99f526b6f5b92';

/// State notifier holding the selected context IDs for the
/// multi-context filter on the Next Actions view.
///
/// Default state: empty set (show all contexts / no filter active).
/// Uses OR logic: shows tasks matching ANY selected context.

abstract class _$SelectedContextFilter extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
