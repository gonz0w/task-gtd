// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).

@ProviderFor(hlcService)
final hlcServiceProvider = HlcServiceProvider._();

/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).

final class HlcServiceProvider
    extends $FunctionalProvider<HlcService, HlcService, HlcService>
    with $Provider<HlcService> {
  /// Provides the [HlcService] singleton for generating HLC timestamps.
  ///
  /// Uses [NodeIdentity.cachedNodeId] which must be resolved during
  /// app bootstrap (before ProviderScope is created).
  HlcServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hlcServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hlcServiceHash();

  @$internal
  @override
  $ProviderElement<HlcService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HlcService create(Ref ref) {
    return hlcService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HlcService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HlcService>(value),
    );
  }
}

String _$hlcServiceHash() => r'b11cfa09829e12aa5275f795d614229dfc9f5a9d';

/// Provides the [SyncDirectory] for platform-specific sync folder management.

@ProviderFor(syncDirectory)
final syncDirectoryProvider = SyncDirectoryProvider._();

/// Provides the [SyncDirectory] for platform-specific sync folder management.

final class SyncDirectoryProvider
    extends $FunctionalProvider<SyncDirectory, SyncDirectory, SyncDirectory>
    with $Provider<SyncDirectory> {
  /// Provides the [SyncDirectory] for platform-specific sync folder management.
  SyncDirectoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncDirectoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncDirectoryHash();

  @$internal
  @override
  $ProviderElement<SyncDirectory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncDirectory create(Ref ref) {
    return syncDirectory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncDirectory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncDirectory>(value),
    );
  }
}

String _$syncDirectoryHash() => r'90963a4d2aa3648c6a10cafeea44a1602ff8c501';

/// Provides the [FileTransport] for reading/writing changeset files.

@ProviderFor(fileTransport)
final fileTransportProvider = FileTransportProvider._();

/// Provides the [FileTransport] for reading/writing changeset files.

final class FileTransportProvider
    extends $FunctionalProvider<FileTransport, FileTransport, FileTransport>
    with $Provider<FileTransport> {
  /// Provides the [FileTransport] for reading/writing changeset files.
  FileTransportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileTransportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileTransportHash();

  @$internal
  @override
  $ProviderElement<FileTransport> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FileTransport create(Ref ref) {
    return fileTransport(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileTransport value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileTransport>(value),
    );
  }
}

String _$fileTransportHash() => r'a77bfb6f21e6c4d9797455be9ca2872fba5ee3c7';

/// Provides the [SyncState] for tracking per-remote-node sync progress.

@ProviderFor(syncState)
final syncStateProvider = SyncStateProvider._();

/// Provides the [SyncState] for tracking per-remote-node sync progress.

final class SyncStateProvider
    extends $FunctionalProvider<SyncState, SyncState, SyncState>
    with $Provider<SyncState> {
  /// Provides the [SyncState] for tracking per-remote-node sync progress.
  SyncStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStateHash();

  @$internal
  @override
  $ProviderElement<SyncState> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncState create(Ref ref) {
    return syncState(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncState>(value),
    );
  }
}

String _$syncStateHash() => r'877562741d4d54f0a77a158943756d26ccf63f5b';

/// Provides the [ChangesetEngine] for CRDT changeset export/merge.

@ProviderFor(changesetEngine)
final changesetEngineProvider = ChangesetEngineProvider._();

/// Provides the [ChangesetEngine] for CRDT changeset export/merge.

final class ChangesetEngineProvider
    extends
        $FunctionalProvider<ChangesetEngine, ChangesetEngine, ChangesetEngine>
    with $Provider<ChangesetEngine> {
  /// Provides the [ChangesetEngine] for CRDT changeset export/merge.
  ChangesetEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changesetEngineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changesetEngineHash();

  @$internal
  @override
  $ProviderElement<ChangesetEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChangesetEngine create(Ref ref) {
    return changesetEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChangesetEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChangesetEngine>(value),
    );
  }
}

String _$changesetEngineHash() => r'd8c5fe1068d6bbd6ac2e68f8c9a30aca4d5172d2';

/// Provides the [SyncOrchestrator] singleton for coordinating sync.
///
/// Lifecycle managed by Riverpod — disposed when no longer watched.

@ProviderFor(syncOrchestrator)
final syncOrchestratorProvider = SyncOrchestratorProvider._();

/// Provides the [SyncOrchestrator] singleton for coordinating sync.
///
/// Lifecycle managed by Riverpod — disposed when no longer watched.

final class SyncOrchestratorProvider
    extends
        $FunctionalProvider<
          SyncOrchestrator,
          SyncOrchestrator,
          SyncOrchestrator
        >
    with $Provider<SyncOrchestrator> {
  /// Provides the [SyncOrchestrator] singleton for coordinating sync.
  ///
  /// Lifecycle managed by Riverpod — disposed when no longer watched.
  SyncOrchestratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncOrchestratorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncOrchestratorHash();

  @$internal
  @override
  $ProviderElement<SyncOrchestrator> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncOrchestrator create(Ref ref) {
    return syncOrchestrator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncOrchestrator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncOrchestrator>(value),
    );
  }
}

String _$syncOrchestratorHash() => r'a01e349302f8ad7d8c2f0e410c9c80e73989a479';

/// Exposes [SyncStatus] as a stream provider for UI binding.

@ProviderFor(syncStatus)
final syncStatusProvider = SyncStatusProvider._();

/// Exposes [SyncStatus] as a stream provider for UI binding.

final class SyncStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<SyncStatus>,
          SyncStatus,
          Stream<SyncStatus>
        >
    with $FutureModifier<SyncStatus>, $StreamProvider<SyncStatus> {
  /// Exposes [SyncStatus] as a stream provider for UI binding.
  SyncStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStatusHash();

  @$internal
  @override
  $StreamProviderElement<SyncStatus> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SyncStatus> create(Ref ref) {
    return syncStatus(ref);
  }
}

String _$syncStatusHash() => r'50c70babbfaa86514225c5ffefa9615b14ae53b7';

/// Whether sync is enabled (sync directory exists and is accessible).
///
/// Returns false if sync is not configured (e.g., no iCloud Drive on
/// macOS, no sync folder on Linux).

@ProviderFor(syncEnabled)
final syncEnabledProvider = SyncEnabledProvider._();

/// Whether sync is enabled (sync directory exists and is accessible).
///
/// Returns false if sync is not configured (e.g., no iCloud Drive on
/// macOS, no sync folder on Linux).

final class SyncEnabledProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether sync is enabled (sync directory exists and is accessible).
  ///
  /// Returns false if sync is not configured (e.g., no iCloud Drive on
  /// macOS, no sync folder on Linux).
  SyncEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncEnabledHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return syncEnabled(ref);
  }
}

String _$syncEnabledHash() => r'1f0ed63f1dce8f7117e18575a71ba833141b4925';

/// Provides the [SyncLifecycle] singleton.
///
/// Manages sync initialization, debounced exports on database writes,
/// and app lifecycle integration (import on resume, export on pause).

@ProviderFor(syncLifecycle)
final syncLifecycleProvider = SyncLifecycleProvider._();

/// Provides the [SyncLifecycle] singleton.
///
/// Manages sync initialization, debounced exports on database writes,
/// and app lifecycle integration (import on resume, export on pause).

final class SyncLifecycleProvider
    extends $FunctionalProvider<SyncLifecycle, SyncLifecycle, SyncLifecycle>
    with $Provider<SyncLifecycle> {
  /// Provides the [SyncLifecycle] singleton.
  ///
  /// Manages sync initialization, debounced exports on database writes,
  /// and app lifecycle integration (import on resume, export on pause).
  SyncLifecycleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncLifecycleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncLifecycleHash();

  @$internal
  @override
  $ProviderElement<SyncLifecycle> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncLifecycle create(Ref ref) {
    return syncLifecycle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncLifecycle value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncLifecycle>(value),
    );
  }
}

String _$syncLifecycleHash() => r'064e41b449cda9a399d8237e1ba82b768ed89f77';

/// Returns a callback that repositories call after mutations.
///
/// This avoids tight coupling — repositories don't import sync code
/// directly, they call a hook function provided via Riverpod.
///
/// Usage in repository providers:
/// ```dart
/// final hook = ref.watch(syncHookProvider);
/// // After a successful write:
/// hook();
/// ```

@ProviderFor(syncHook)
final syncHookProvider = SyncHookProvider._();

/// Returns a callback that repositories call after mutations.
///
/// This avoids tight coupling — repositories don't import sync code
/// directly, they call a hook function provided via Riverpod.
///
/// Usage in repository providers:
/// ```dart
/// final hook = ref.watch(syncHookProvider);
/// // After a successful write:
/// hook();
/// ```

final class SyncHookProvider
    extends $FunctionalProvider<VoidCallback, VoidCallback, VoidCallback>
    with $Provider<VoidCallback> {
  /// Returns a callback that repositories call after mutations.
  ///
  /// This avoids tight coupling — repositories don't import sync code
  /// directly, they call a hook function provided via Riverpod.
  ///
  /// Usage in repository providers:
  /// ```dart
  /// final hook = ref.watch(syncHookProvider);
  /// // After a successful write:
  /// hook();
  /// ```
  SyncHookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncHookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncHookHash();

  @$internal
  @override
  $ProviderElement<VoidCallback> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VoidCallback create(Ref ref) {
    return syncHook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoidCallback value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoidCallback>(value),
    );
  }
}

String _$syncHookHash() => r'ac8e7a420afb056161107ff50c7123d82a4dc811';
