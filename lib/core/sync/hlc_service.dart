/// Hybrid Logical Clock (HLC) service for CRDT conflict resolution.
///
/// Implements the Kulkarni et al. HLC algorithm that combines physical
/// wall-clock time with a logical counter and node ID to produce
/// monotonically increasing, lexicographically sortable timestamps.
///
/// HLC format: `{ISO8601}-{counter:04x}-{nodeId}`
/// Example: `2026-03-07T10:45:58.249Z-0000-abc123`
///
/// This format sorts lexicographically — later timestamps always compare
/// greater, enabling last-write-wins conflict resolution by simple string
/// comparison.
class HlcService {
  HlcService(this._nodeId);

  final String _nodeId;

  /// Last physical time seen (milliseconds since epoch).
  int _lastTime = 0;

  /// Logical counter for sub-millisecond ordering.
  int _counter = 0;

  /// The node ID embedded in all HLC timestamps from this device.
  String get nodeId => _nodeId;

  /// Generates an HLC timestamp for a local event.
  ///
  /// Takes max(physical_time, last_hlc_time). If same time, increments
  /// counter; otherwise resets counter to 0.
  String now() {
    final physicalTime = DateTime.now().millisecondsSinceEpoch;
    if (physicalTime > _lastTime) {
      _lastTime = physicalTime;
      _counter = 0;
    } else {
      _counter++;
    }
    return _formatHlc(_lastTime, _counter, _nodeId);
  }

  /// Updates local clock on receiving a remote HLC timestamp.
  ///
  /// Takes max(physical_time, local_hlc, remote_hlc) and adjusts
  /// counter per the HLC algorithm.
  String receive(String remoteHlc) {
    final parsed = _parseHlc(remoteHlc);
    final physicalTime = DateTime.now().millisecondsSinceEpoch;

    if (physicalTime > _lastTime && physicalTime > parsed.time) {
      // Physical clock is ahead — use it, reset counter
      _lastTime = physicalTime;
      _counter = 0;
    } else if (_lastTime == parsed.time) {
      // Local and remote time are equal — take max counter + 1
      _counter = (_counter > parsed.counter ? _counter : parsed.counter) + 1;
      // _lastTime stays the same
    } else if (_lastTime > parsed.time) {
      // Local is ahead of remote — increment local counter
      _counter++;
    } else {
      // Remote is ahead of local — adopt remote time, increment its counter
      _lastTime = parsed.time;
      _counter = parsed.counter + 1;
    }

    return _formatHlc(_lastTime, _counter, _nodeId);
  }

  /// Compares two HLC strings lexicographically.
  ///
  /// Returns negative if [hlcA] < [hlcB], positive if [hlcA] > [hlcB],
  /// zero if equal. Because the format is `{ISO8601}-{counter:04x}-{nodeId}`,
  /// simple string comparison yields correct temporal ordering.
  static int compare(String hlcA, String hlcB) {
    return hlcA.compareTo(hlcB);
  }

  /// Formats an HLC timestamp string.
  static String _formatHlc(int timeMs, int counter, String nodeId) {
    final dt = DateTime.fromMillisecondsSinceEpoch(timeMs, isUtc: true);
    final iso = dt.toIso8601String();
    final counterHex = counter.toRadixString(16).padLeft(4, '0');
    return '$iso-$counterHex-$nodeId';
  }

  /// Parses an HLC timestamp string into its components.
  static _HlcParts _parseHlc(String hlc) {
    // Format: {ISO8601}-{counter:04x}-{nodeId}
    // ISO8601 ends at the 'Z', then we have -counter-nodeId
    final zIndex = hlc.indexOf('Z');
    if (zIndex == -1) {
      throw FormatException('Invalid HLC format (no Z): $hlc');
    }

    final isoStr = hlc.substring(0, zIndex + 1);
    final remainder = hlc.substring(zIndex + 2); // skip 'Z-'
    final dashIndex = remainder.indexOf('-');
    if (dashIndex == -1) {
      throw FormatException('Invalid HLC format (no counter/nodeId): $hlc');
    }

    final counterStr = remainder.substring(0, dashIndex);
    final nodeId = remainder.substring(dashIndex + 1);

    final time = DateTime.parse(isoStr).millisecondsSinceEpoch;
    final counter = int.parse(counterStr, radix: 16);

    return _HlcParts(time: time, counter: counter, nodeId: nodeId);
  }
}

/// Internal representation of parsed HLC components.
class _HlcParts {
  const _HlcParts({
    required this.time,
    required this.counter,
    required this.nodeId,
  });

  final int time;
  final int counter;
  final String nodeId;
}
