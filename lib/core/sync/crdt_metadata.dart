import 'package:task_gtd/core/sync/hlc_service.dart';

/// Helper for stamping CRDT metadata on every database write.
///
/// Replaces the inline pattern of `DateTime.now().toIso8601String()` +
/// `nodeId: 'local'` with proper HLC timestamps from [HlcService].
class CrdtMetadata {
  /// Returns a record with the three CRDT values needed for every write:
  /// - `hlc`: the HLC timestamp string
  /// - `nodeId`: the device's unique node ID
  /// - `modified`: same HLC timestamp (used for change tracking)
  static ({String hlc, String nodeId, String modified}) stamp(
    HlcService hlcService,
  ) {
    final hlc = hlcService.now();
    return (hlc: hlc, nodeId: hlcService.nodeId, modified: hlc);
  }
}
