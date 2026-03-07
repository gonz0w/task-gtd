import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/core/sync/node_identity.dart';
import 'package:task_gtd/core/sync/sync_directory.dart';
import 'package:task_gtd/core/sync/sync_state.dart';
import 'package:task_gtd/core/sync/file_transport.dart';

part 'sync_providers.g.dart';

/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).
@riverpod
HlcService hlcService(Ref ref) {
  return HlcService(NodeIdentity.cachedNodeId);
}

/// Provides the [SyncDirectory] for platform-specific sync folder management.
@riverpod
SyncDirectory syncDirectory(Ref ref) {
  return SyncDirectory();
}

/// Provides the [FileTransport] for reading/writing changeset files.
@riverpod
FileTransport fileTransport(Ref ref) {
  final syncDir = ref.watch(syncDirectoryProvider);
  return FileTransport(syncDir);
}

/// Provides the [SyncState] for tracking per-remote-node sync progress.
@riverpod
SyncState syncState(Ref ref) {
  return SyncState(NodeIdentity.cachedNodeId);
}
