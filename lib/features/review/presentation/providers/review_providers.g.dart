// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches the active (incomplete) review session.
///
/// Uses `ref.keepAlive()` so review state survives navigation
/// between sidebar sections — the user can leave mid-review
/// and return without losing progress.

@ProviderFor(activeReview)
final activeReviewProvider = ActiveReviewProvider._();

/// Watches the active (incomplete) review session.
///
/// Uses `ref.keepAlive()` so review state survives navigation
/// between sidebar sections — the user can leave mid-review
/// and return without losing progress.

final class ActiveReviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<ReviewSessionModel?>,
          ReviewSessionModel?,
          Stream<ReviewSessionModel?>
        >
    with
        $FutureModifier<ReviewSessionModel?>,
        $StreamProvider<ReviewSessionModel?> {
  /// Watches the active (incomplete) review session.
  ///
  /// Uses `ref.keepAlive()` so review state survives navigation
  /// between sidebar sections — the user can leave mid-review
  /// and return without losing progress.
  ActiveReviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeReviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeReviewHash();

  @$internal
  @override
  $StreamProviderElement<ReviewSessionModel?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<ReviewSessionModel?> create(Ref ref) {
    return activeReview(ref);
  }
}

String _$activeReviewHash() => r'c978be77837711ff947b0eed1576fa0465407433';

/// Notifier providing review session lifecycle actions.
///
/// Drives the review wizard: start, navigate steps, complete steps,
/// record actions, and finish the review.

@ProviderFor(ReviewSession)
final reviewSessionProvider = ReviewSessionProvider._();

/// Notifier providing review session lifecycle actions.
///
/// Drives the review wizard: start, navigate steps, complete steps,
/// record actions, and finish the review.
final class ReviewSessionProvider
    extends $AsyncNotifierProvider<ReviewSession, void> {
  /// Notifier providing review session lifecycle actions.
  ///
  /// Drives the review wizard: start, navigate steps, complete steps,
  /// record actions, and finish the review.
  ReviewSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewSessionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewSessionHash();

  @$internal
  @override
  ReviewSession create() => ReviewSession();
}

String _$reviewSessionHash() => r'03c8a69bda0695c49f8379bb7af2e14538b16df4';

/// Notifier providing review session lifecycle actions.
///
/// Drives the review wizard: start, navigate steps, complete steps,
/// record actions, and finish the review.

abstract class _$ReviewSession extends $AsyncNotifier<void> {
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

/// Returns whether a weekly review is currently due.
///
/// Combines the user's preferred review day from settings with
/// the last completed session date. Re-evaluates when the active
/// review session or review day setting changes.

@ProviderFor(isReviewDue)
final isReviewDueProvider = IsReviewDueProvider._();

/// Returns whether a weekly review is currently due.
///
/// Combines the user's preferred review day from settings with
/// the last completed session date. Re-evaluates when the active
/// review session or review day setting changes.

final class IsReviewDueProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Returns whether a weekly review is currently due.
  ///
  /// Combines the user's preferred review day from settings with
  /// the last completed session date. Re-evaluates when the active
  /// review session or review day setting changes.
  IsReviewDueProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isReviewDueProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isReviewDueHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return isReviewDue(ref);
  }
}

String _$isReviewDueHash() => r'632e0a7e71564a6f76fe559fa5a6dea9a6c2e76d';

/// Watches the user's preferred review day from settings.

@ProviderFor(reviewDay)
final reviewDayProvider = ReviewDayProvider._();

/// Watches the user's preferred review day from settings.

final class ReviewDayProvider
    extends $FunctionalProvider<AsyncValue<String>, String, Stream<String>>
    with $FutureModifier<String>, $StreamProvider<String> {
  /// Watches the user's preferred review day from settings.
  ReviewDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewDayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewDayHash();

  @$internal
  @override
  $StreamProviderElement<String> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String> create(Ref ref) {
    return reviewDay(ref);
  }
}

String _$reviewDayHash() => r'a11ba4950185e3631b6749c97bb54b6de5b1b700';

/// Provides the current and best review streak.
///
/// Watches the review repository for completed session changes.
/// Returns a record with `current` and `best` streak counts.

@ProviderFor(reviewStreak)
final reviewStreakProvider = ReviewStreakProvider._();

/// Provides the current and best review streak.
///
/// Watches the review repository for completed session changes.
/// Returns a record with `current` and `best` streak counts.

final class ReviewStreakProvider
    extends
        $FunctionalProvider<
          AsyncValue<({int best, int current})>,
          ({int best, int current}),
          FutureOr<({int best, int current})>
        >
    with
        $FutureModifier<({int best, int current})>,
        $FutureProvider<({int best, int current})> {
  /// Provides the current and best review streak.
  ///
  /// Watches the review repository for completed session changes.
  /// Returns a record with `current` and `best` streak counts.
  ReviewStreakProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewStreakProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewStreakHash();

  @$internal
  @override
  $FutureProviderElement<({int best, int current})> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<({int best, int current})> create(Ref ref) {
    return reviewStreak(ref);
  }
}

String _$reviewStreakHash() => r'418e063356c75fbcb66c05dffe81084c5e3a969d';

/// Provides the most recently completed review session.
///
/// Used by the dashboard to display the post-review summary card
/// with items processed, tasks created, projects reviewed, tasks moved,
/// and duration.

@ProviderFor(lastCompletedReview)
final lastCompletedReviewProvider = LastCompletedReviewProvider._();

/// Provides the most recently completed review session.
///
/// Used by the dashboard to display the post-review summary card
/// with items processed, tasks created, projects reviewed, tasks moved,
/// and duration.

final class LastCompletedReviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<ReviewSessionModel?>,
          ReviewSessionModel?,
          FutureOr<ReviewSessionModel?>
        >
    with
        $FutureModifier<ReviewSessionModel?>,
        $FutureProvider<ReviewSessionModel?> {
  /// Provides the most recently completed review session.
  ///
  /// Used by the dashboard to display the post-review summary card
  /// with items processed, tasks created, projects reviewed, tasks moved,
  /// and duration.
  LastCompletedReviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastCompletedReviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastCompletedReviewHash();

  @$internal
  @override
  $FutureProviderElement<ReviewSessionModel?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ReviewSessionModel?> create(Ref ref) {
    return lastCompletedReview(ref);
  }
}

String _$lastCompletedReviewHash() =>
    r'1283500083c5ed66f3b788fb2ffd4dc76f8c38af';
