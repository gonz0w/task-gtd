import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages the sync folder location and directory structure.
///
/// Follows the Tonsky file-per-device pattern:
/// ```
/// sync_dir/
/// ├── <nodeId-A>/
/// │   ├── changeset_001.json
/// │   └── ...
/// ├── <nodeId-B>/
/// │   ├── changeset_001.json
/// │   └── ...
/// └── sync_meta.json  (optional — shared metadata)
/// ```
///
/// Platform detection:
/// - macOS: `~/Library/Mobile Documents/com~apple~CloudDocs/TaskGTD/`
///   (iCloud Drive). Falls back to app support if iCloud unavailable.
/// - Linux: `~/.local/share/task-gtd/sync/`
class SyncDirectory {
  SyncDirectory();

  Directory? _cachedSyncDir;

  /// User-configured override path from settings.
  ///
  /// When non-null and non-empty, this overrides platform auto-detection.
  String? _overridePath;

  /// Sets a user-selected directory path, overriding platform detection.
  ///
  /// Pass `null` or empty string to revert to auto-detection.
  /// Resets the cache so the next [getSyncDir] call resolves the new path.
  void setOverridePath(String? path) {
    _overridePath = path;
    resetCache(); // Force re-resolution
  }

  /// Returns the sync directory path.
  ///
  /// Resolution order:
  /// 1. User override (if [setOverridePath] was called with non-empty path)
  /// 2. Platform auto-detection (macOS iCloud Drive / Linux XDG)
  ///
  /// Does NOT create the directory — call [ensureSyncDir] for that.
  /// The directory may not exist; callers should check [exists] first.
  Future<Directory> getSyncDir() async {
    if (_cachedSyncDir != null) return _cachedSyncDir!;

    Directory syncDir;

    if (_overridePath != null && _overridePath!.isNotEmpty) {
      syncDir = Directory(_overridePath!);
    } else if (Platform.isMacOS) {
      syncDir = await _getMacOSSyncDir();
    } else {
      // Linux and other platforms
      syncDir = await _getLinuxSyncDir();
    }

    _cachedSyncDir = syncDir;
    return syncDir;
  }

  /// Whether the sync directory exists on disk.
  Future<bool> exists() async {
    final dir = await getSyncDir();
    return dir.existsSync();
  }

  /// Creates the sync directory if it doesn't exist.
  ///
  /// Call this only when sync is explicitly enabled by the user
  /// or when exporting changesets for the first time.
  Future<Directory> ensureSyncDir() async {
    final dir = await getSyncDir();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Returns the device-specific subdirectory `syncDir/<nodeId>/`,
  /// creating it if needed.
  ///
  /// Uses [ensureSyncDir] so the parent sync directory is also created.
  Future<Directory> getDeviceDir(String nodeId) async {
    final syncDir = await ensureSyncDir();
    final deviceDir = Directory(p.join(syncDir.path, nodeId));
    if (!await deviceDir.exists()) {
      await deviceDir.create(recursive: true);
    }
    return deviceDir;
  }

  /// Lists subdirectory names that aren't the local node (i.e., remote devices).
  Future<List<String>> listRemoteNodeIds(String localNodeId) async {
    final syncDir = await getSyncDir();
    if (!await syncDir.exists()) return [];

    final entities = await syncDir.list().toList();
    final remoteIds = <String>[];

    for (final entity in entities) {
      if (entity is Directory) {
        final name = p.basename(entity.path);
        if (name != localNodeId) {
          remoteIds.add(name);
        }
      }
    }

    return remoteIds;
  }

  /// Resets the cached sync dir (for testing or settings changes).
  void resetCache() {
    _cachedSyncDir = null;
  }

  /// Sets the sync directory path directly (for testing).
  void setForTesting(Directory dir) {
    _cachedSyncDir = dir;
  }

  // ─── Private platform helpers ───

  /// macOS: Use iCloud Drive path if available, else app support.
  Future<Directory> _getMacOSSyncDir() async {
    final home = Platform.environment['HOME'];
    if (home != null) {
      final iCloudDir = Directory(
        p.join(home, 'Library', 'Mobile Documents',
            'com~apple~CloudDocs', 'TaskGTD'),
      );
      // Check if iCloud Drive base directory exists
      final iCloudBase = Directory(
        p.join(home, 'Library', 'Mobile Documents',
            'com~apple~CloudDocs'),
      );
      if (await iCloudBase.exists()) {
        return iCloudDir;
      }
    }

    // Fallback to app support directory
    final appSupport = await getApplicationSupportDirectory();
    return Directory(p.join(appSupport.path, 'sync'));
  }

  /// Linux: Use XDG data directory.
  Future<Directory> _getLinuxSyncDir() async {
    final home = Platform.environment['HOME'];
    if (home != null) {
      return Directory(p.join(home, '.local', 'share', 'task-gtd', 'sync'));
    }

    // Fallback to app support directory
    final appSupport = await getApplicationSupportDirectory();
    return Directory(p.join(appSupport.path, 'sync'));
  }
}
