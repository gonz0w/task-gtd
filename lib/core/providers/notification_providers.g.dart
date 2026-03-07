// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [NotificationService] singleton.
///
/// Kept alive across the app lifecycle to maintain notification scheduling.

@ProviderFor(notificationService)
final notificationServiceProvider = NotificationServiceProvider._();

/// Provides the [NotificationService] singleton.
///
/// Kept alive across the app lifecycle to maintain notification scheduling.

final class NotificationServiceProvider
    extends
        $FunctionalProvider<
          NotificationService,
          NotificationService,
          NotificationService
        >
    with $Provider<NotificationService> {
  /// Provides the [NotificationService] singleton.
  ///
  /// Kept alive across the app lifecycle to maintain notification scheduling.
  NotificationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationServiceHash();

  @$internal
  @override
  $ProviderElement<NotificationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationService create(Ref ref) {
    return notificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationService>(value),
    );
  }
}

String _$notificationServiceHash() =>
    r'58da87941dbfa08925105dcc4d74091ee38c8593';

/// Watches tasks with due dates and the reminder offset setting,
/// rescheduling all notifications when either changes.
///
/// Kept alive to ensure notifications are always up-to-date.

@ProviderFor(NotificationScheduler)
final notificationSchedulerProvider = NotificationSchedulerProvider._();

/// Watches tasks with due dates and the reminder offset setting,
/// rescheduling all notifications when either changes.
///
/// Kept alive to ensure notifications are always up-to-date.
final class NotificationSchedulerProvider
    extends $AsyncNotifierProvider<NotificationScheduler, void> {
  /// Watches tasks with due dates and the reminder offset setting,
  /// rescheduling all notifications when either changes.
  ///
  /// Kept alive to ensure notifications are always up-to-date.
  NotificationSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationSchedulerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationSchedulerHash();

  @$internal
  @override
  NotificationScheduler create() => NotificationScheduler();
}

String _$notificationSchedulerHash() =>
    r'8512062551042d47a417f214f916ffe4bb259b99';

/// Watches tasks with due dates and the reminder offset setting,
/// rescheduling all notifications when either changes.
///
/// Kept alive to ensure notifications are always up-to-date.

abstract class _$NotificationScheduler extends $AsyncNotifier<void> {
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

/// Internal stream provider for task list changes.

@ProviderFor(_taskStream)
final _taskStreamProvider = _TaskStreamProvider._();

/// Internal stream provider for task list changes.

final class _TaskStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Internal stream provider for task list changes.
  _TaskStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_taskStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_taskStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    return _taskStream(ref);
  }
}

String _$_taskStreamHash() => r'f280139376c726a4acaace8f1e1dca242a5ea3a9';

/// Internal stream provider for reminder offset changes.

@ProviderFor(_reminderOffsetStream)
final _reminderOffsetStreamProvider = _ReminderOffsetStreamProvider._();

/// Internal stream provider for reminder offset changes.

final class _ReminderOffsetStreamProvider
    extends
        $FunctionalProvider<AsyncValue<Duration>, Duration, Stream<Duration>>
    with $FutureModifier<Duration>, $StreamProvider<Duration> {
  /// Internal stream provider for reminder offset changes.
  _ReminderOffsetStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'_reminderOffsetStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$_reminderOffsetStreamHash();

  @$internal
  @override
  $StreamProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Duration> create(Ref ref) {
    return _reminderOffsetStream(ref);
  }
}

String _$_reminderOffsetStreamHash() =>
    r'fbc3d1a1c5efc30169f07ce0d7a087131899cad4';
