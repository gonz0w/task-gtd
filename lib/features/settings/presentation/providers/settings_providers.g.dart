// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [SettingsRepository] singleton.

@ProviderFor(settingsRepository)
final settingsRepositoryProvider = SettingsRepositoryProvider._();

/// Provides the [SettingsRepository] singleton.

final class SettingsRepositoryProvider
    extends
        $FunctionalProvider<
          SettingsRepository,
          SettingsRepository,
          SettingsRepository
        >
    with $Provider<SettingsRepository> {
  /// Provides the [SettingsRepository] singleton.
  SettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<SettingsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SettingsRepository create(Ref ref) {
    return settingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsRepository>(value),
    );
  }
}

String _$settingsRepositoryHash() =>
    r'8125867b539964310c2361bf2194e76420239cc4';

/// Watches the persisted theme mode preference.
///
/// Returns [ThemeMode.system] as default until a preference is stored.
/// Used by the App widget to drive `MaterialApp.themeMode`.

@ProviderFor(themeMode)
final themeModeProvider = ThemeModeProvider._();

/// Watches the persisted theme mode preference.
///
/// Returns [ThemeMode.system] as default until a preference is stored.
/// Used by the App widget to drive `MaterialApp.themeMode`.

final class ThemeModeProvider
    extends
        $FunctionalProvider<AsyncValue<ThemeMode>, ThemeMode, Stream<ThemeMode>>
    with $FutureModifier<ThemeMode>, $StreamProvider<ThemeMode> {
  /// Watches the persisted theme mode preference.
  ///
  /// Returns [ThemeMode.system] as default until a preference is stored.
  /// Used by the App widget to drive `MaterialApp.themeMode`.
  ThemeModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeHash();

  @$internal
  @override
  $StreamProviderElement<ThemeMode> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<ThemeMode> create(Ref ref) {
    return themeMode(ref);
  }
}

String _$themeModeHash() => r'b8a3aaf597a6504e759a533dae7ea7bff92233b0';

/// Notifier for theme mode mutations.
///
/// Provides [setThemeMode] to persist the user's choice.

@ProviderFor(ThemeModeMutations)
final themeModeMutationsProvider = ThemeModeMutationsProvider._();

/// Notifier for theme mode mutations.
///
/// Provides [setThemeMode] to persist the user's choice.
final class ThemeModeMutationsProvider
    extends $AsyncNotifierProvider<ThemeModeMutations, void> {
  /// Notifier for theme mode mutations.
  ///
  /// Provides [setThemeMode] to persist the user's choice.
  ThemeModeMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeModeMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeModeMutationsHash();

  @$internal
  @override
  ThemeModeMutations create() => ThemeModeMutations();
}

String _$themeModeMutationsHash() =>
    r'f2080ccaf4622026f81254d5c5ed7908095e2e15';

/// Notifier for theme mode mutations.
///
/// Provides [setThemeMode] to persist the user's choice.

abstract class _$ThemeModeMutations extends $AsyncNotifier<void> {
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

/// Watches the persisted reminder offset preference.
///
/// Returns [Duration(minutes: 15)] as default until a preference is stored.
/// Used by the notification scheduler to determine when to fire reminders.

@ProviderFor(reminderOffset)
final reminderOffsetProvider = ReminderOffsetProvider._();

/// Watches the persisted reminder offset preference.
///
/// Returns [Duration(minutes: 15)] as default until a preference is stored.
/// Used by the notification scheduler to determine when to fire reminders.

final class ReminderOffsetProvider
    extends
        $FunctionalProvider<AsyncValue<Duration>, Duration, Stream<Duration>>
    with $FutureModifier<Duration>, $StreamProvider<Duration> {
  /// Watches the persisted reminder offset preference.
  ///
  /// Returns [Duration(minutes: 15)] as default until a preference is stored.
  /// Used by the notification scheduler to determine when to fire reminders.
  ReminderOffsetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderOffsetProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderOffsetHash();

  @$internal
  @override
  $StreamProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Duration> create(Ref ref) {
    return reminderOffset(ref);
  }
}

String _$reminderOffsetHash() => r'7a3ac5cdd9280b74bb5bd65a0d05ac2550a4c14c';

/// Notifier for reminder offset mutations.
///
/// Provides [setReminderOffset] to persist the user's choice.

@ProviderFor(ReminderOffsetMutations)
final reminderOffsetMutationsProvider = ReminderOffsetMutationsProvider._();

/// Notifier for reminder offset mutations.
///
/// Provides [setReminderOffset] to persist the user's choice.
final class ReminderOffsetMutationsProvider
    extends $AsyncNotifierProvider<ReminderOffsetMutations, void> {
  /// Notifier for reminder offset mutations.
  ///
  /// Provides [setReminderOffset] to persist the user's choice.
  ReminderOffsetMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderOffsetMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderOffsetMutationsHash();

  @$internal
  @override
  ReminderOffsetMutations create() => ReminderOffsetMutations();
}

String _$reminderOffsetMutationsHash() =>
    r'291ed6ab0b707a752a2ab489e80a274b8243616c';

/// Notifier for reminder offset mutations.
///
/// Provides [setReminderOffset] to persist the user's choice.

abstract class _$ReminderOffsetMutations extends $AsyncNotifier<void> {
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

/// Watches the persisted density mode preference.
///
/// Returns `'comfortable'` as default until a preference is stored.
/// Used by WarmthTheme to drive density tokens (list padding, gaps).

@ProviderFor(densityMode)
final densityModeProvider = DensityModeProvider._();

/// Watches the persisted density mode preference.
///
/// Returns `'comfortable'` as default until a preference is stored.
/// Used by WarmthTheme to drive density tokens (list padding, gaps).

final class DensityModeProvider
    extends $FunctionalProvider<AsyncValue<String>, String, Stream<String>>
    with $FutureModifier<String>, $StreamProvider<String> {
  /// Watches the persisted density mode preference.
  ///
  /// Returns `'comfortable'` as default until a preference is stored.
  /// Used by WarmthTheme to drive density tokens (list padding, gaps).
  DensityModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'densityModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$densityModeHash();

  @$internal
  @override
  $StreamProviderElement<String> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String> create(Ref ref) {
    return densityMode(ref);
  }
}

String _$densityModeHash() => r'4ba845dfb264d4f02117ace6aa078488376e4189';

/// Notifier for density mode mutations.
///
/// Provides [setDensityMode] to persist the user's choice.

@ProviderFor(DensityModeMutations)
final densityModeMutationsProvider = DensityModeMutationsProvider._();

/// Notifier for density mode mutations.
///
/// Provides [setDensityMode] to persist the user's choice.
final class DensityModeMutationsProvider
    extends $AsyncNotifierProvider<DensityModeMutations, void> {
  /// Notifier for density mode mutations.
  ///
  /// Provides [setDensityMode] to persist the user's choice.
  DensityModeMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'densityModeMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$densityModeMutationsHash();

  @$internal
  @override
  DensityModeMutations create() => DensityModeMutations();
}

String _$densityModeMutationsHash() =>
    r'c6d1eb1e4845f9173be2c35b1f5779349d0bba69';

/// Notifier for density mode mutations.
///
/// Provides [setDensityMode] to persist the user's choice.

abstract class _$DensityModeMutations extends $AsyncNotifier<void> {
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

/// Watches the persisted review day preference.
///
/// Returns `'sunday'` as default until a preference is stored.
/// Used by the Settings page to show/edit the review day.

@ProviderFor(settingsReviewDay)
final settingsReviewDayProvider = SettingsReviewDayProvider._();

/// Watches the persisted review day preference.
///
/// Returns `'sunday'` as default until a preference is stored.
/// Used by the Settings page to show/edit the review day.

final class SettingsReviewDayProvider
    extends $FunctionalProvider<AsyncValue<String>, String, Stream<String>>
    with $FutureModifier<String>, $StreamProvider<String> {
  /// Watches the persisted review day preference.
  ///
  /// Returns `'sunday'` as default until a preference is stored.
  /// Used by the Settings page to show/edit the review day.
  SettingsReviewDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsReviewDayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsReviewDayHash();

  @$internal
  @override
  $StreamProviderElement<String> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String> create(Ref ref) {
    return settingsReviewDay(ref);
  }
}

String _$settingsReviewDayHash() => r'29809d119eb697a5bca425c695ca658d38e5e19d';

/// Notifier for review day mutations.
///
/// Provides [setReviewDay] to persist the user's choice.

@ProviderFor(ReviewDayMutations)
final reviewDayMutationsProvider = ReviewDayMutationsProvider._();

/// Notifier for review day mutations.
///
/// Provides [setReviewDay] to persist the user's choice.
final class ReviewDayMutationsProvider
    extends $AsyncNotifierProvider<ReviewDayMutations, void> {
  /// Notifier for review day mutations.
  ///
  /// Provides [setReviewDay] to persist the user's choice.
  ReviewDayMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reviewDayMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reviewDayMutationsHash();

  @$internal
  @override
  ReviewDayMutations create() => ReviewDayMutations();
}

String _$reviewDayMutationsHash() =>
    r'e5b8d47831d65f38868b521b16f0bb467d98c01a';

/// Notifier for review day mutations.
///
/// Provides [setReviewDay] to persist the user's choice.

abstract class _$ReviewDayMutations extends $AsyncNotifier<void> {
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

/// Watches the persisted energy filter preference.
///
/// Returns `null` (no filter active) as default until a preference is stored.
/// Used by engage providers to determine active energy filtering.

@ProviderFor(energyFilter)
final energyFilterProvider = EnergyFilterProvider._();

/// Watches the persisted energy filter preference.
///
/// Returns `null` (no filter active) as default until a preference is stored.
/// Used by engage providers to determine active energy filtering.

final class EnergyFilterProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, Stream<String?>>
    with $FutureModifier<String?>, $StreamProvider<String?> {
  /// Watches the persisted energy filter preference.
  ///
  /// Returns `null` (no filter active) as default until a preference is stored.
  /// Used by engage providers to determine active energy filtering.
  EnergyFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'energyFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$energyFilterHash();

  @$internal
  @override
  $StreamProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String?> create(Ref ref) {
    return energyFilter(ref);
  }
}

String _$energyFilterHash() => r'eb764a18fc93857425d16d069a288f747fe9c6fd';

/// Notifier for energy filter mutations.
///
/// Provides [setEnergyFilter] to persist the user's selection.

@ProviderFor(EnergyFilterMutations)
final energyFilterMutationsProvider = EnergyFilterMutationsProvider._();

/// Notifier for energy filter mutations.
///
/// Provides [setEnergyFilter] to persist the user's selection.
final class EnergyFilterMutationsProvider
    extends $AsyncNotifierProvider<EnergyFilterMutations, void> {
  /// Notifier for energy filter mutations.
  ///
  /// Provides [setEnergyFilter] to persist the user's selection.
  EnergyFilterMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'energyFilterMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$energyFilterMutationsHash();

  @$internal
  @override
  EnergyFilterMutations create() => EnergyFilterMutations();
}

String _$energyFilterMutationsHash() =>
    r'141717f42b71205580ec76d259f7305e541f2f99';

/// Notifier for energy filter mutations.
///
/// Provides [setEnergyFilter] to persist the user's selection.

abstract class _$EnergyFilterMutations extends $AsyncNotifier<void> {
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

/// Watches the persisted time filter threshold in minutes.
///
/// Returns `null` (no filter / "Any") as default until a preference is stored.
/// Used by engage providers to determine active time filtering.

@ProviderFor(timeFilterMinutes)
final timeFilterMinutesProvider = TimeFilterMinutesProvider._();

/// Watches the persisted time filter threshold in minutes.
///
/// Returns `null` (no filter / "Any") as default until a preference is stored.
/// Used by engage providers to determine active time filtering.

final class TimeFilterMinutesProvider
    extends $FunctionalProvider<AsyncValue<int?>, int?, Stream<int?>>
    with $FutureModifier<int?>, $StreamProvider<int?> {
  /// Watches the persisted time filter threshold in minutes.
  ///
  /// Returns `null` (no filter / "Any") as default until a preference is stored.
  /// Used by engage providers to determine active time filtering.
  TimeFilterMinutesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timeFilterMinutesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timeFilterMinutesHash();

  @$internal
  @override
  $StreamProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int?> create(Ref ref) {
    return timeFilterMinutes(ref);
  }
}

String _$timeFilterMinutesHash() => r'519d3366ba27db53c655727a4e424253c44b5459';

/// Notifier for time filter mutations.
///
/// Provides [setTimeFilterMinutes] to persist the user's selection.

@ProviderFor(TimeFilterMutations)
final timeFilterMutationsProvider = TimeFilterMutationsProvider._();

/// Notifier for time filter mutations.
///
/// Provides [setTimeFilterMinutes] to persist the user's selection.
final class TimeFilterMutationsProvider
    extends $AsyncNotifierProvider<TimeFilterMutations, void> {
  /// Notifier for time filter mutations.
  ///
  /// Provides [setTimeFilterMinutes] to persist the user's selection.
  TimeFilterMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timeFilterMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timeFilterMutationsHash();

  @$internal
  @override
  TimeFilterMutations create() => TimeFilterMutations();
}

String _$timeFilterMutationsHash() =>
    r'04f44decaf6e049c17a919ea12ff35a9034c6bb1';

/// Notifier for time filter mutations.
///
/// Provides [setTimeFilterMinutes] to persist the user's selection.

abstract class _$TimeFilterMutations extends $AsyncNotifier<void> {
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

/// Watches whether null-energy tasks pass through the energy filter.
///
/// Returns `true` (include) as default — tasks without energy always show.

@ProviderFor(includeNoEnergy)
final includeNoEnergyProvider = IncludeNoEnergyProvider._();

/// Watches whether null-energy tasks pass through the energy filter.
///
/// Returns `true` (include) as default — tasks without energy always show.

final class IncludeNoEnergyProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Watches whether null-energy tasks pass through the energy filter.
  ///
  /// Returns `true` (include) as default — tasks without energy always show.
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
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return includeNoEnergy(ref);
  }
}

String _$includeNoEnergyHash() => r'53bb341aa018e29b8c5b531127ba4457c49d7560';

/// Notifier for include-no-energy toggle mutations.

@ProviderFor(IncludeNoEnergyMutations)
final includeNoEnergyMutationsProvider = IncludeNoEnergyMutationsProvider._();

/// Notifier for include-no-energy toggle mutations.
final class IncludeNoEnergyMutationsProvider
    extends $AsyncNotifierProvider<IncludeNoEnergyMutations, void> {
  /// Notifier for include-no-energy toggle mutations.
  IncludeNoEnergyMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'includeNoEnergyMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$includeNoEnergyMutationsHash();

  @$internal
  @override
  IncludeNoEnergyMutations create() => IncludeNoEnergyMutations();
}

String _$includeNoEnergyMutationsHash() =>
    r'6048d0d7ae7a5c544f69e7e5ae999fa5d4820d7d';

/// Notifier for include-no-energy toggle mutations.

abstract class _$IncludeNoEnergyMutations extends $AsyncNotifier<void> {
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

/// Watches whether unestimated tasks pass through the time filter.
///
/// Returns `true` (include) as default — tasks without estimates always show.

@ProviderFor(includeUnestimated)
final includeUnestimatedProvider = IncludeUnestimatedProvider._();

/// Watches whether unestimated tasks pass through the time filter.
///
/// Returns `true` (include) as default — tasks without estimates always show.

final class IncludeUnestimatedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Watches whether unestimated tasks pass through the time filter.
  ///
  /// Returns `true` (include) as default — tasks without estimates always show.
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
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return includeUnestimated(ref);
  }
}

String _$includeUnestimatedHash() =>
    r'321604f3898f6706012c062706bf887a3b650f8b';

/// Notifier for include-unestimated toggle mutations.

@ProviderFor(IncludeUnestimatedMutations)
final includeUnestimatedMutationsProvider =
    IncludeUnestimatedMutationsProvider._();

/// Notifier for include-unestimated toggle mutations.
final class IncludeUnestimatedMutationsProvider
    extends $AsyncNotifierProvider<IncludeUnestimatedMutations, void> {
  /// Notifier for include-unestimated toggle mutations.
  IncludeUnestimatedMutationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'includeUnestimatedMutationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$includeUnestimatedMutationsHash();

  @$internal
  @override
  IncludeUnestimatedMutations create() => IncludeUnestimatedMutations();
}

String _$includeUnestimatedMutationsHash() =>
    r'7725b8b79aafdfb09a3f208459bdd917d06be8de';

/// Notifier for include-unestimated toggle mutations.

abstract class _$IncludeUnestimatedMutations extends $AsyncNotifier<void> {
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
