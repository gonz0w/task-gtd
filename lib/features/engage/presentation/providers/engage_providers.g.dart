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

/// Provides a filtered stream of next-action tasks by context, energy, and time.
///
/// Watches the repository's next-action stream and applies three filter layers:
/// 1. Context: if [contextIds] is non-empty, filter to matching contexts (OR logic)
/// 2. Energy: if energy filter is active, filter by energy level
/// 3. Time: if time filter is active, filter by estimated minutes
/// Filters 2 + 3 use AND logic. Null task values pass through when include-unset is ON.

@ProviderFor(filteredNextActionTasks)
final filteredNextActionTasksProvider = FilteredNextActionTasksFamily._();

/// Provides a filtered stream of next-action tasks by context, energy, and time.
///
/// Watches the repository's next-action stream and applies three filter layers:
/// 1. Context: if [contextIds] is non-empty, filter to matching contexts (OR logic)
/// 2. Energy: if energy filter is active, filter by energy level
/// 3. Time: if time filter is active, filter by estimated minutes
/// Filters 2 + 3 use AND logic. Null task values pass through when include-unset is ON.

final class FilteredNextActionTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a filtered stream of next-action tasks by context, energy, and time.
  ///
  /// Watches the repository's next-action stream and applies three filter layers:
  /// 1. Context: if [contextIds] is non-empty, filter to matching contexts (OR logic)
  /// 2. Energy: if energy filter is active, filter by energy level
  /// 3. Time: if time filter is active, filter by estimated minutes
  /// Filters 2 + 3 use AND logic. Null task values pass through when include-unset is ON.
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
    r'4e709a3dd776b6a6efcd2356433c948e850e6d58';

/// Provides a filtered stream of next-action tasks by context, energy, and time.
///
/// Watches the repository's next-action stream and applies three filter layers:
/// 1. Context: if [contextIds] is non-empty, filter to matching contexts (OR logic)
/// 2. Energy: if energy filter is active, filter by energy level
/// 3. Time: if time filter is active, filter by estimated minutes
/// Filters 2 + 3 use AND logic. Null task values pass through when include-unset is ON.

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

  /// Provides a filtered stream of next-action tasks by context, energy, and time.
  ///
  /// Watches the repository's next-action stream and applies three filter layers:
  /// 1. Context: if [contextIds] is non-empty, filter to matching contexts (OR logic)
  /// 2. Energy: if energy filter is active, filter by energy level
  /// 3. Time: if time filter is active, filter by estimated minutes
  /// Filters 2 + 3 use AND logic. Null task values pass through when include-unset is ON.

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

/// State notifier holding the selected energy level filter.
///
/// Default: `null` (no energy filter — show all energy levels).
/// Values: 'high', 'medium', 'low', or null.
/// Persists to device-local settings via EnergyFilterMutations.

@ProviderFor(SelectedEnergyFilter)
final selectedEnergyFilterProvider = SelectedEnergyFilterProvider._();

/// State notifier holding the selected energy level filter.
///
/// Default: `null` (no energy filter — show all energy levels).
/// Values: 'high', 'medium', 'low', or null.
/// Persists to device-local settings via EnergyFilterMutations.
final class SelectedEnergyFilterProvider
    extends $NotifierProvider<SelectedEnergyFilter, String?> {
  /// State notifier holding the selected energy level filter.
  ///
  /// Default: `null` (no energy filter — show all energy levels).
  /// Values: 'high', 'medium', 'low', or null.
  /// Persists to device-local settings via EnergyFilterMutations.
  SelectedEnergyFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedEnergyFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedEnergyFilterHash();

  @$internal
  @override
  SelectedEnergyFilter create() => SelectedEnergyFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedEnergyFilterHash() =>
    r'159fb2c15fbf9ffa1d33e69232c2bd4bf3faae1b';

/// State notifier holding the selected energy level filter.
///
/// Default: `null` (no energy filter — show all energy levels).
/// Values: 'high', 'medium', 'low', or null.
/// Persists to device-local settings via EnergyFilterMutations.

abstract class _$SelectedEnergyFilter extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// State notifier holding the selected time filter threshold in minutes.
///
/// Default: `null` (no time filter — "Any", show all durations).
/// Values: 5, 15, 30, 60, 120, or null.
/// Persists to device-local settings via TimeFilterMutations.

@ProviderFor(SelectedTimeFilter)
final selectedTimeFilterProvider = SelectedTimeFilterProvider._();

/// State notifier holding the selected time filter threshold in minutes.
///
/// Default: `null` (no time filter — "Any", show all durations).
/// Values: 5, 15, 30, 60, 120, or null.
/// Persists to device-local settings via TimeFilterMutations.
final class SelectedTimeFilterProvider
    extends $NotifierProvider<SelectedTimeFilter, int?> {
  /// State notifier holding the selected time filter threshold in minutes.
  ///
  /// Default: `null` (no time filter — "Any", show all durations).
  /// Values: 5, 15, 30, 60, 120, or null.
  /// Persists to device-local settings via TimeFilterMutations.
  SelectedTimeFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedTimeFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedTimeFilterHash();

  @$internal
  @override
  SelectedTimeFilter create() => SelectedTimeFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$selectedTimeFilterHash() =>
    r'49b6539e0213ba5d83070ce0c9b86e8922fd2171';

/// State notifier holding the selected time filter threshold in minutes.
///
/// Default: `null` (no time filter — "Any", show all durations).
/// Values: 5, 15, 30, 60, 120, or null.
/// Persists to device-local settings via TimeFilterMutations.

abstract class _$SelectedTimeFilter extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// State notifier for the "include tasks with no energy level" toggle.
///
/// Default: `true` — null-energy tasks pass through the energy filter.
/// Persists to device-local settings.

@ProviderFor(IncludeNoEnergy)
final includeNoEnergyProvider = IncludeNoEnergyProvider._();

/// State notifier for the "include tasks with no energy level" toggle.
///
/// Default: `true` — null-energy tasks pass through the energy filter.
/// Persists to device-local settings.
final class IncludeNoEnergyProvider
    extends $NotifierProvider<IncludeNoEnergy, bool> {
  /// State notifier for the "include tasks with no energy level" toggle.
  ///
  /// Default: `true` — null-energy tasks pass through the energy filter.
  /// Persists to device-local settings.
  IncludeNoEnergyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'includeNoEnergyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$includeNoEnergyHash();

  @$internal
  @override
  IncludeNoEnergy create() => IncludeNoEnergy();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$includeNoEnergyHash() => r'c5a718fe5b90d7e8ffd9ef569c8562e50faab59c';

/// State notifier for the "include tasks with no energy level" toggle.
///
/// Default: `true` — null-energy tasks pass through the energy filter.
/// Persists to device-local settings.

abstract class _$IncludeNoEnergy extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// State notifier for the "include tasks with no time estimate" toggle.
///
/// Default: `true` — unestimated tasks pass through the time filter.
/// Persists to device-local settings.

@ProviderFor(IncludeUnestimated)
final includeUnestimatedProvider = IncludeUnestimatedProvider._();

/// State notifier for the "include tasks with no time estimate" toggle.
///
/// Default: `true` — unestimated tasks pass through the time filter.
/// Persists to device-local settings.
final class IncludeUnestimatedProvider
    extends $NotifierProvider<IncludeUnestimated, bool> {
  /// State notifier for the "include tasks with no time estimate" toggle.
  ///
  /// Default: `true` — unestimated tasks pass through the time filter.
  /// Persists to device-local settings.
  IncludeUnestimatedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'includeUnestimatedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$includeUnestimatedHash();

  @$internal
  @override
  IncludeUnestimated create() => IncludeUnestimated();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$includeUnestimatedHash() =>
    r'73410f1524c582b1f6e4d361f419843f3ba12f84';

/// State notifier for the "include tasks with no time estimate" toggle.
///
/// Default: `true` — unestimated tasks pass through the time filter.
/// Persists to device-local settings.

abstract class _$IncludeUnestimated extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Whether any energy/time engage filter is currently active.
///
/// Used by UI to show/hide "X of Y shown" counter and "Show all" button.

@ProviderFor(hasActiveEngageFilters)
final hasActiveEngageFiltersProvider = HasActiveEngageFiltersProvider._();

/// Whether any energy/time engage filter is currently active.
///
/// Used by UI to show/hide "X of Y shown" counter and "Show all" button.

final class HasActiveEngageFiltersProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether any energy/time engage filter is currently active.
  ///
  /// Used by UI to show/hide "X of Y shown" counter and "Show all" button.
  HasActiveEngageFiltersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasActiveEngageFiltersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasActiveEngageFiltersHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasActiveEngageFilters(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasActiveEngageFiltersHash() =>
    r'5bbbeb48ea494eeb942d0959f9837dfb9e21fd2e';

/// Provides a filtered stream of tasks for a specific context,
/// with energy + time filtering applied client-side.
///
/// Watches `contextTasks(contextId)` and applies the active engage filters.
/// Context is already determined by [contextId] — only energy + time applied.

@ProviderFor(filteredContextTasks)
final filteredContextTasksProvider = FilteredContextTasksFamily._();

/// Provides a filtered stream of tasks for a specific context,
/// with energy + time filtering applied client-side.
///
/// Watches `contextTasks(contextId)` and applies the active engage filters.
/// Context is already determined by [contextId] — only energy + time applied.

final class FilteredContextTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Provides a filtered stream of tasks for a specific context,
  /// with energy + time filtering applied client-side.
  ///
  /// Watches `contextTasks(contextId)` and applies the active engage filters.
  /// Context is already determined by [contextId] — only energy + time applied.
  FilteredContextTasksProvider._({
    required FilteredContextTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'filteredContextTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filteredContextTasksHash();

  @override
  String toString() {
    return r'filteredContextTasksProvider'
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
    return filteredContextTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FilteredContextTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filteredContextTasksHash() =>
    r'7409fb7b84ba04bb2b64e3664840773815611d1a';

/// Provides a filtered stream of tasks for a specific context,
/// with energy + time filtering applied client-side.
///
/// Watches `contextTasks(contextId)` and applies the active engage filters.
/// Context is already determined by [contextId] — only energy + time applied.

final class FilteredContextTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  FilteredContextTasksFamily._()
    : super(
        retry: null,
        name: r'filteredContextTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides a filtered stream of tasks for a specific context,
  /// with energy + time filtering applied client-side.
  ///
  /// Watches `contextTasks(contextId)` and applies the active engage filters.
  /// Context is already determined by [contextId] — only energy + time applied.

  FilteredContextTasksProvider call(String contextId) =>
      FilteredContextTasksProvider._(argument: contextId, from: this);

  @override
  String toString() => r'filteredContextTasksProvider';
}

/// Provides the unfiltered count of tasks in a context.
///
/// Used alongside `filteredContextTasks` to display "X of Y shown".
/// This watches the raw (unfiltered) context task stream.

@ProviderFor(unfilteredContextTaskCount)
final unfilteredContextTaskCountProvider = UnfilteredContextTaskCountFamily._();

/// Provides the unfiltered count of tasks in a context.
///
/// Used alongside `filteredContextTasks` to display "X of Y shown".
/// This watches the raw (unfiltered) context task stream.

final class UnfilteredContextTaskCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Provides the unfiltered count of tasks in a context.
  ///
  /// Used alongside `filteredContextTasks` to display "X of Y shown".
  /// This watches the raw (unfiltered) context task stream.
  UnfilteredContextTaskCountProvider._({
    required UnfilteredContextTaskCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'unfilteredContextTaskCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unfilteredContextTaskCountHash();

  @override
  String toString() {
    return r'unfilteredContextTaskCountProvider'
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
    return unfilteredContextTaskCount(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UnfilteredContextTaskCountProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unfilteredContextTaskCountHash() =>
    r'e1e4e9f9fad5a798d5822a0f4e52b1ed371cc978';

/// Provides the unfiltered count of tasks in a context.
///
/// Used alongside `filteredContextTasks` to display "X of Y shown".
/// This watches the raw (unfiltered) context task stream.

final class UnfilteredContextTaskCountFamily extends $Family
    with $FunctionalFamilyOverride<Stream<int>, String> {
  UnfilteredContextTaskCountFamily._()
    : super(
        retry: null,
        name: r'unfilteredContextTaskCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provides the unfiltered count of tasks in a context.
  ///
  /// Used alongside `filteredContextTasks` to display "X of Y shown".
  /// This watches the raw (unfiltered) context task stream.

  UnfilteredContextTaskCountProvider call(String contextId) =>
      UnfilteredContextTaskCountProvider._(argument: contextId, from: this);

  @override
  String toString() => r'unfilteredContextTaskCountProvider';
}

/// Provides the unfiltered count of all next-action tasks.
///
/// Used alongside `filteredNextActionTasks` to display "X of Y shown".

@ProviderFor(unfilteredNextActionTaskCount)
final unfilteredNextActionTaskCountProvider =
    UnfilteredNextActionTaskCountProvider._();

/// Provides the unfiltered count of all next-action tasks.
///
/// Used alongside `filteredNextActionTasks` to display "X of Y shown".

final class UnfilteredNextActionTaskCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  /// Provides the unfiltered count of all next-action tasks.
  ///
  /// Used alongside `filteredNextActionTasks` to display "X of Y shown".
  UnfilteredNextActionTaskCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unfilteredNextActionTaskCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unfilteredNextActionTaskCountHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return unfilteredNextActionTaskCount(ref);
  }
}

String _$unfilteredNextActionTaskCountHash() =>
    r'94031c368162bcd467e69c8d49940b47685240d9';
