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
