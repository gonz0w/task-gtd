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
