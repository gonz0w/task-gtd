import 'dart:convert';

/// Handles JSON serialization/deserialization of CRDT changesets.
///
/// A changeset is a `Map<String, List<Map<String, dynamic>>>` where
/// keys are table names and values are lists of row maps. The JSON
/// envelope includes version, nodeId, and exportedAt metadata.
class ChangesetSerializer {
  /// Encodes a changeset to a JSON string with metadata envelope.
  static String toJson(
    Map<String, List<Map<String, dynamic>>> changeset, {
    required String nodeId,
  }) {
    final envelope = {
      'version': 1,
      'nodeId': nodeId,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': changeset,
    };
    return jsonEncode(envelope);
  }

  /// Decodes a JSON string into a changeset map.
  ///
  /// Returns only the `tables` portion of the envelope.
  /// Throws [FormatException] if the JSON is invalid or missing required fields.
  static Map<String, List<Map<String, dynamic>>> fromJson(String json) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;

    if (!decoded.containsKey('version') || !decoded.containsKey('tables')) {
      throw const FormatException(
        'Invalid changeset JSON: missing "version" or "tables"',
      );
    }

    final tablesRaw = decoded['tables'] as Map<String, dynamic>;
    final result = <String, List<Map<String, dynamic>>>{};

    for (final entry in tablesRaw.entries) {
      final rows = (entry.value as List)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();
      result[entry.key] = rows;
    }

    return result;
  }

  /// Extracts the nodeId from a changeset JSON envelope.
  static String? extractNodeId(String json) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    return decoded['nodeId'] as String?;
  }

  /// Extracts the version from a changeset JSON envelope.
  static int? extractVersion(String json) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    return decoded['version'] as int?;
  }
}
