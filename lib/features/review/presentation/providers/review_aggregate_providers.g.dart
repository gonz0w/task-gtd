// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_aggregate_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides system-wide review health metrics.
///
/// Watches inbox count, overdue tasks, project health, and waiting-for
/// tasks to compute aggregate health data. Uses `keepAlive: true` so
/// review data persists across navigation.

@ProviderFor(ReviewAggregates)
final reviewAggregatesProvider = ReviewAggregatesProvider._();

/// Provides system-wide review health metrics.
///
/// Watches inbox count, overdue tasks, project health, and waiting-for
/// tasks to compute aggregate health data. Uses `keepAlive: true` so
/// review data persists across navigation.
final class ReviewAggregatesProvider
    extends $AsyncNotifierProvider<ReviewAggregates, ReviewAggregateData> {
  /// Provides system-wide review health metrics.
  ///
  /// Watches inbox count, overdue tasks, project health, and waiting-for
  /// tasks to compute aggregate health data. Uses `keepAlive: true` so
  /// review data persists across navigation.
  ReviewAggregatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewAggregatesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewAggregatesHash();

  @$internal
  @override
  ReviewAggregates create() => ReviewAggregates();
}

String _$reviewAggregatesHash() => r'0c8bc0d777d47cde3ba0bcfd69c723ea2972c91b';

/// Provides system-wide review health metrics.
///
/// Watches inbox count, overdue tasks, project health, and waiting-for
/// tasks to compute aggregate health data. Uses `keepAlive: true` so
/// review data persists across navigation.

abstract class _$ReviewAggregates extends $AsyncNotifier<ReviewAggregateData> {
  FutureOr<ReviewAggregateData> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ReviewAggregateData>, ReviewAggregateData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ReviewAggregateData>, ReviewAggregateData>,
              AsyncValue<ReviewAggregateData>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
