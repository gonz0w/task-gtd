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
/// keepAlive: true — used by changeset engine and sync orchestrator.

@ProviderFor(hlcService)
final hlcServiceProvider = HlcServiceProvider._();

/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).
/// keepAlive: true — used by changeset engine and sync orchestrator.

final class HlcServiceProvider
    extends $FunctionalProvider<HlcService, HlcService, HlcService>
    with $Provider<HlcService> {
  /// Provides the [HlcService] singleton for generating HLC timestamps.
  ///
  /// Uses [NodeIdentity.cachedNodeId] which must be resolved during
  /// app bootstrap (before ProviderScope is created).
  /// keepAlive: true — used by changeset engine and sync orchestrator.
  HlcServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hlcServiceProvider',
        isAutoDispose: false,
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

String _$hlcServiceHash() => r'b8db1672bfe51605295288c16bc219c4d4f9361e';

/// Provides the [SyncDirectory] for platform-specific sync folder management.
/// keepAlive: true — used by file transport and sync orchestrator.

@ProviderFor(syncDirectory)
final syncDirectoryProvider = SyncDirectoryProvider._();

/// Provides the [SyncDirectory] for platform-specific sync folder management.
/// keepAlive: true — used by file transport and sync orchestrator.

final class SyncDirectoryProvider
    extends $FunctionalProvider<SyncDirectory, SyncDirectory, SyncDirectory>
    with $Provider<SyncDirectory> {
  /// Provides the [SyncDirectory] for platform-specific sync folder management.
  /// keepAlive: true — used by file transport and sync orchestrator.
  SyncDirectoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncDirectoryProvider',
        isAutoDispose: false,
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

String _$syncDirectoryHash() => r'7ee4ee352dd302211c7d455650828be10aedddef';

/// Provides the [FileTransport] for reading/writing changeset files.
/// keepAlive: true — used by sync orchestrator.

@ProviderFor(fileTransport)
final fileTransportProvider = FileTransportProvider._();

/// Provides the [FileTransport] for reading/writing changeset files.
/// keepAlive: true — used by sync orchestrator.

final class FileTransportProvider
    extends $FunctionalProvider<FileTransport, FileTransport, FileTransport>
    with $Provider<FileTransport> {
  /// Provides the [FileTransport] for reading/writing changeset files.
  /// keepAlive: true — used by sync orchestrator.
  FileTransportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileTransportProvider',
        isAutoDispose: false,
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

String _$fileTransportHash() => r'6ba6b004424eb9e6f317980edf5e4918b1121f29';

/// Provides the [SyncState] for tracking per-remote-node sync progress.
/// keepAlive: true — used by sync orchestrator.

@ProviderFor(syncState)
final syncStateProvider = SyncStateProvider._();

/// Provides the [SyncState] for tracking per-remote-node sync progress.
/// keepAlive: true — used by sync orchestrator.

final class SyncStateProvider
    extends $FunctionalProvider<SyncState, SyncState, SyncState>
    with $Provider<SyncState> {
  /// Provides the [SyncState] for tracking per-remote-node sync progress.
  /// keepAlive: true — used by sync orchestrator.
  SyncStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStateProvider',
        isAutoDispose: false,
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

String _$syncStateHash() => r'3597ae51d3537bbc97af83bc6b1c3dbf85a04ab0';

/// Provides the [ChangesetEngine] for CRDT changeset export/merge.
/// keepAlive: true — used by sync orchestrator.

@ProviderFor(changesetEngine)
final changesetEngineProvider = ChangesetEngineProvider._();

/// Provides the [ChangesetEngine] for CRDT changeset export/merge.
/// keepAlive: true — used by sync orchestrator.

final class ChangesetEngineProvider
    extends
        $FunctionalProvider<ChangesetEngine, ChangesetEngine, ChangesetEngine>
    with $Provider<ChangesetEngine> {
  /// Provides the [ChangesetEngine] for CRDT changeset export/merge.
  /// keepAlive: true — used by sync orchestrator.
  ChangesetEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changesetEngineProvider',
        isAutoDispose: false,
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

String _$changesetEngineHash() => r'5d65b947a037a5c32b99209d1505c0e4519a62af';

/// Provides the [SyncOrchestrator] singleton for coordinating sync.
///
/// keepAlive: true — the orchestrator owns a ValueNotifier and timers
/// that must survive for the app lifetime alongside [SyncLifecycle].

@ProviderFor(syncOrchestrator)
final syncOrchestratorProvider = SyncOrchestratorProvider._();

/// Provides the [SyncOrchestrator] singleton for coordinating sync.
///
/// keepAlive: true — the orchestrator owns a ValueNotifier and timers
/// that must survive for the app lifetime alongside [SyncLifecycle].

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
  /// keepAlive: true — the orchestrator owns a ValueNotifier and timers
  /// that must survive for the app lifetime alongside [SyncLifecycle].
  SyncOrchestratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncOrchestratorProvider',
        isAutoDispose: false,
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

String _$syncOrchestratorHash() => r'6b0e7739d3945f2e03adf508903cac699d68dff0';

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

/// Whether sync is enabled.
///
/// Uses the settings store as single source of truth. If settings say
/// enabled, also verifies the sync directory still exists. Returns false
/// if sync is not configured or directory is inaccessible.

@ProviderFor(syncEnabled)
final syncEnabledProvider = SyncEnabledProvider._();

/// Whether sync is enabled.
///
/// Uses the settings store as single source of truth. If settings say
/// enabled, also verifies the sync directory still exists. Returns false
/// if sync is not configured or directory is inaccessible.

final class SyncEnabledProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether sync is enabled.
  ///
  /// Uses the settings store as single source of truth. If settings say
  /// enabled, also verifies the sync directory still exists. Returns false
  /// if sync is not configured or directory is inaccessible.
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

String _$syncEnabledHash() => r'19ad3ddbbf59732085ab8b50356f5eddf10601d9';

/// Provides the [SyncLifecycle] singleton.
///
/// Manages sync initialization, debounced exports on database writes,
/// and app lifecycle integration (import on resume, export on pause).
///
/// keepAlive: true — this is a long-lived singleton that must survive
/// across the app lifetime; auto-dispose would kill the Ref before
/// async initialization completes.

@ProviderFor(syncLifecycle)
final syncLifecycleProvider = SyncLifecycleProvider._();

/// Provides the [SyncLifecycle] singleton.
///
/// Manages sync initialization, debounced exports on database writes,
/// and app lifecycle integration (import on resume, export on pause).
///
/// keepAlive: true — this is a long-lived singleton that must survive
/// across the app lifetime; auto-dispose would kill the Ref before
/// async initialization completes.

final class SyncLifecycleProvider
    extends $FunctionalProvider<SyncLifecycle, SyncLifecycle, SyncLifecycle>
    with $Provider<SyncLifecycle> {
  /// Provides the [SyncLifecycle] singleton.
  ///
  /// Manages sync initialization, debounced exports on database writes,
  /// and app lifecycle integration (import on resume, export on pause).
  ///
  /// keepAlive: true — this is a long-lived singleton that must survive
  /// across the app lifetime; auto-dispose would kill the Ref before
  /// async initialization completes.
  SyncLifecycleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncLifecycleProvider',
        isAutoDispose: false,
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

String _$syncLifecycleHash() => r'ed54678cf77f0dea59fbc3e32330bb758039ac44';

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
