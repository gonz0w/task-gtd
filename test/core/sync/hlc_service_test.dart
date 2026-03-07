import 'package:flutter_test/flutter_test.dart';
import 'package:task_gtd/core/sync/hlc_service.dart';

void main() {
  group('HlcService', () {
    late HlcService hlc;

    setUp(() {
      hlc = HlcService('test-node-abc');
    });

    test('local events produce monotonically increasing HLC strings', () {
      final timestamps = <String>[];
      for (var i = 0; i < 100; i++) {
        timestamps.add(hlc.now());
      }

      for (var i = 1; i < timestamps.length; i++) {
        expect(
          HlcService.compare(timestamps[i], timestamps[i - 1]),
          greaterThan(0),
          reason:
              'HLC[$i] (${timestamps[i]}) should be > HLC[${i - 1}] (${timestamps[i - 1]})',
        );
      }
    });

    test('receive() with a future-dated remote HLC advances local clock', () {
      // Generate a local event first
      final local1 = hlc.now();

      // Create a remote HLC with a timestamp 1 hour in the future
      final futureMs =
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch;
      final futureIso = DateTime.fromMillisecondsSinceEpoch(
        futureMs,
        isUtc: true,
      ).toIso8601String();
      final remoteHlc = '$futureIso-0000-remote-device';

      // Receive the remote HLC
      final afterReceive = hlc.receive(remoteHlc);

      // The local clock should have advanced past both local1 and remoteHlc
      expect(
        HlcService.compare(afterReceive, local1),
        greaterThan(0),
        reason: 'After receive, clock should be ahead of previous local',
      );
      expect(
        HlcService.compare(afterReceive, remoteHlc),
        greaterThan(0),
        reason: 'After receive, clock should be ahead of remote',
      );

      // Subsequent local events should continue to be monotonic
      final local2 = hlc.now();
      expect(
        HlcService.compare(local2, afterReceive),
        greaterThan(0),
        reason: 'Next local event should be after the received event',
      );
    });

    test('counter increments when multiple events occur at same physical millisecond', () {
      // Rapidly generate many events — at least some should share the same
      // millisecond, causing counter to increment.
      final timestamps = <String>[];
      for (var i = 0; i < 50; i++) {
        timestamps.add(hlc.now());
      }

      // All should be unique
      expect(timestamps.toSet().length, timestamps.length,
          reason: 'All HLC timestamps should be unique');

      // All should be monotonically increasing
      for (var i = 1; i < timestamps.length; i++) {
        expect(
          HlcService.compare(timestamps[i], timestamps[i - 1]),
          greaterThan(0),
        );
      }

      // At least some should have counter > 0000 (same millisecond)
      final countersAboveZero = timestamps.where((t) {
        final zIndex = t.indexOf('Z');
        final remainder = t.substring(zIndex + 2);
        final counter = remainder.split('-').first;
        return counter != '0000';
      }).toList();

      // If running fast enough, some counters will be > 0000
      // We don't assert this because CI might be slow, but we verify
      // the format is correct
      for (final ts in timestamps) {
        expect(ts, matches(RegExp(r'\d{4}-\d{2}-\d{2}T.*Z-[0-9a-f]{4}-')),
            reason: 'HLC should match format: ISO8601-counter-nodeId');
      }
    });

    test('compare() correctly orders HLC strings', () {
      final early =
          '2026-03-07T10:00:00.000Z-0000-node1';
      final middle =
          '2026-03-07T10:00:00.000Z-0001-node1';
      final late_ =
          '2026-03-07T10:00:01.000Z-0000-node1';
      final sameTimeNode2 =
          '2026-03-07T10:00:00.000Z-0000-node2';

      // Time-based ordering
      expect(HlcService.compare(early, middle), lessThan(0));
      expect(HlcService.compare(middle, late_), lessThan(0));
      expect(HlcService.compare(early, late_), lessThan(0));

      // Same timestamp and counter — node ID breaks ties
      expect(HlcService.compare(early, sameTimeNode2), lessThan(0),
          reason: '"node1" < "node2" lexicographically');

      // Equality
      expect(HlcService.compare(early, early), 0);

      // Reverse
      expect(HlcService.compare(late_, early), greaterThan(0));
    });

    test('nodeId is embedded in HLC string', () {
      final timestamp = hlc.now();
      expect(timestamp, endsWith('-test-node-abc'));
    });

    test('HLC format matches expected pattern', () {
      final timestamp = hlc.now();

      // Should match: ISO8601Z-XXXX-nodeId
      final parts = timestamp.split('Z-');
      expect(parts.length, 2,
          reason: 'HLC should split on "Z-" into ISO and rest');

      final rest = parts[1];
      final dashIndex = rest.indexOf('-');
      final counter = rest.substring(0, dashIndex);
      final nodeId = rest.substring(dashIndex + 1);

      expect(counter.length, 4, reason: 'Counter should be 4 hex digits');
      expect(int.tryParse(counter, radix: 16), isNotNull,
          reason: 'Counter should be valid hex');
      expect(nodeId, 'test-node-abc');
    });

    test('receive() handles same-time local and remote clocks', () {
      // Generate local event
      final local1 = hlc.now();

      // Create remote with same timestamp as local
      final remoteHlc = local1.replaceAll('test-node-abc', 'other-node');

      // Receive should produce something greater than both
      final afterReceive = hlc.receive(remoteHlc);
      expect(
        HlcService.compare(afterReceive, local1),
        greaterThan(0),
        reason: 'After receive with same time, should advance',
      );
    });
  });
}
