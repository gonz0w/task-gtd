// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches all non-archived habits.

@ProviderFor(habitList)
final habitListProvider = HabitListProvider._();

/// Watches all non-archived habits.

final class HabitListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HabitModel>>,
          List<HabitModel>,
          Stream<List<HabitModel>>
        >
    with $FutureModifier<List<HabitModel>>, $StreamProvider<List<HabitModel>> {
  /// Watches all non-archived habits.
  HabitListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'habitListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$habitListHash();

  @$internal
  @override
  $StreamProviderElement<List<HabitModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<HabitModel>> create(Ref ref) {
    return habitList(ref);
  }
}

String _$habitListHash() => r'678b205214703957c9475c32134a4ebf5b393155';

/// Watches a single habit by ID.

@ProviderFor(habitDetail)
final habitDetailProvider = HabitDetailFamily._();

/// Watches a single habit by ID.

final class HabitDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<HabitModel?>,
          HabitModel?,
          Stream<HabitModel?>
        >
    with $FutureModifier<HabitModel?>, $StreamProvider<HabitModel?> {
  /// Watches a single habit by ID.
  HabitDetailProvider._({
    required HabitDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'habitDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$habitDetailHash();

  @override
  String toString() {
    return r'habitDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<HabitModel?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<HabitModel?> create(Ref ref) {
    final argument = this.argument as String;
    return habitDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$habitDetailHash() => r'8fed5267ee9d0e913ad27d502e19c08cebf865aa';

/// Watches a single habit by ID.

final class HabitDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<HabitModel?>, String> {
  HabitDetailFamily._()
    : super(
        retry: null,
        name: r'habitDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches a single habit by ID.

  HabitDetailProvider call(String habitId) =>
      HabitDetailProvider._(argument: habitId, from: this);

  @override
  String toString() => r'habitDetailProvider';
}

/// Watches all completions for a specific habit.

@ProviderFor(habitCompletions)
final habitCompletionsProvider = HabitCompletionsFamily._();

/// Watches all completions for a specific habit.

final class HabitCompletionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HabitCompletionModel>>,
          List<HabitCompletionModel>,
          Stream<List<HabitCompletionModel>>
        >
    with
        $FutureModifier<List<HabitCompletionModel>>,
        $StreamProvider<List<HabitCompletionModel>> {
  /// Watches all completions for a specific habit.
  HabitCompletionsProvider._({
    required HabitCompletionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'habitCompletionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$habitCompletionsHash();

  @override
  String toString() {
    return r'habitCompletionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<HabitCompletionModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<HabitCompletionModel>> create(Ref ref) {
    final argument = this.argument as String;
    return habitCompletions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitCompletionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$habitCompletionsHash() => r'807dd4c3056b6dc63e42573f1173c048f1bc494d';

/// Watches all completions for a specific habit.

final class HabitCompletionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<HabitCompletionModel>>, String> {
  HabitCompletionsFamily._()
    : super(
        retry: null,
        name: r'habitCompletionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches all completions for a specific habit.

  HabitCompletionsProvider call(String habitId) =>
      HabitCompletionsProvider._(argument: habitId, from: this);

  @override
  String toString() => r'habitCompletionsProvider';
}

/// Watches today's completions across all habits.

@ProviderFor(todayHabitCompletions)
final todayHabitCompletionsProvider = TodayHabitCompletionsProvider._();

/// Watches today's completions across all habits.

final class TodayHabitCompletionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HabitCompletionModel>>,
          List<HabitCompletionModel>,
          Stream<List<HabitCompletionModel>>
        >
    with
        $FutureModifier<List<HabitCompletionModel>>,
        $StreamProvider<List<HabitCompletionModel>> {
  /// Watches today's completions across all habits.
  TodayHabitCompletionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayHabitCompletionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayHabitCompletionsHash();

  @$internal
  @override
  $StreamProviderElement<List<HabitCompletionModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<HabitCompletionModel>> create(Ref ref) {
    return todayHabitCompletions(ref);
  }
}

String _$todayHabitCompletionsHash() =>
    r'4fc5e91b31396d181cbe358075913992df4aee3d';

/// Computes current and best streak for a habit from its completions.
///
/// Watches the habit detail (for frequency/grace config) and completions
/// stream, recomputing on every change. Streaks are never stored.

@ProviderFor(habitStreak)
final habitStreakProvider = HabitStreakFamily._();

/// Computes current and best streak for a habit from its completions.
///
/// Watches the habit detail (for frequency/grace config) and completions
/// stream, recomputing on every change. Streaks are never stored.

final class HabitStreakProvider
    extends
        $FunctionalProvider<
          AsyncValue<({int best, int current})>,
          ({int best, int current}),
          FutureOr<({int best, int current})>
        >
    with
        $FutureModifier<({int best, int current})>,
        $FutureProvider<({int best, int current})> {
  /// Computes current and best streak for a habit from its completions.
  ///
  /// Watches the habit detail (for frequency/grace config) and completions
  /// stream, recomputing on every change. Streaks are never stored.
  HabitStreakProvider._({
    required HabitStreakFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'habitStreakProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$habitStreakHash();

  @override
  String toString() {
    return r'habitStreakProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<({int best, int current})> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<({int best, int current})> create(Ref ref) {
    final argument = this.argument as String;
    return habitStreak(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HabitStreakProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$habitStreakHash() => r'3d0d3af10f77af11148762c93ec680e783075f35';

/// Computes current and best streak for a habit from its completions.
///
/// Watches the habit detail (for frequency/grace config) and completions
/// stream, recomputing on every change. Streaks are never stored.

final class HabitStreakFamily extends $Family
    with
        $FunctionalFamilyOverride<FutureOr<({int best, int current})>, String> {
  HabitStreakFamily._()
    : super(
        retry: null,
        name: r'habitStreakProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Computes current and best streak for a habit from its completions.
  ///
  /// Watches the habit detail (for frequency/grace config) and completions
  /// stream, recomputing on every change. Streaks are never stored.

  HabitStreakProvider call(String habitId) =>
      HabitStreakProvider._(argument: habitId, from: this);

  @override
  String toString() => r'habitStreakProvider';
}

/// Notifier for habit mutation operations.
///
/// Each mutation calls the repository and lets stream providers auto-update.
/// Includes bidirectional task-habit completion bridge.

@ProviderFor(HabitMutations)
final habitMutationsProvider = HabitMutationsProvider._();

/// Notifier for habit mutation operations.
///
/// Each mutation calls the repository and lets stream providers auto-update.
/// Includes bidirectional task-habit completion bridge.
final class HabitMutationsProvider
    extends $AsyncNotifierProvider<HabitMutations, void> {
  /// Notifier for habit mutation operations.
  ///
  /// Each mutation calls the repository and lets stream providers auto-update.
  /// Includes bidirectional task-habit completion bridge.
  HabitMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'habitMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$habitMutationsHash();

  @$internal
  @override
  HabitMutations create() => HabitMutations();
}

String _$habitMutationsHash() => r'697f1140ff9db09a5c479a844e9ad436d78dc5d7';

/// Notifier for habit mutation operations.
///
/// Each mutation calls the repository and lets stream providers auto-update.
/// Includes bidirectional task-habit completion bridge.

abstract class _$HabitMutations extends $AsyncNotifier<void> {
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
