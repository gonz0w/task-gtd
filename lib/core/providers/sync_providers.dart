import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';
import 'package:task_gtd/core/sync/node_identity.dart';

part 'sync_providers.g.dart';

/// Provides the [HlcService] singleton for generating HLC timestamps.
///
/// Uses [NodeIdentity.cachedNodeId] which must be resolved during
/// app bootstrap (before ProviderScope is created).
@riverpod
HlcService hlcService(Ref ref) {
  return HlcService(NodeIdentity.cachedNodeId);
}
