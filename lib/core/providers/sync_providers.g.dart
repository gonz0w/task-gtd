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
