import 'package:shared_preferences/shared_preferences.dart';

/// Small persistent state of the sync: pull cursor per user, and image ids
/// to delete on the server once online.
abstract class SyncStore {
  Future<int> readCursor(String userId);
  Future<void> writeCursor(String userId, int cursor);
  Future<DateTime?> readLastSync(String userId);
  Future<void> writeLastSync(String userId, DateTime at);

  Future<List<String>> pendingImageDeletions();
  Future<void> addImageDeletion(String imageId);
  Future<void> removeImageDeletion(String imageId);
}

class PrefsSyncStore implements SyncStore {
  static const _deletionsKey = 'sync.imageDeletions';
  final SharedPreferencesAsync _prefs;

  PrefsSyncStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  @override
  Future<int> readCursor(String userId) async =>
      await _prefs.getInt('sync.cursor.$userId') ?? 0;

  @override
  Future<void> writeCursor(String userId, int cursor) =>
      _prefs.setInt('sync.cursor.$userId', cursor);

  @override
  Future<DateTime?> readLastSync(String userId) async {
    final raw = await _prefs.getString('sync.lastSync.$userId');
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> writeLastSync(String userId, DateTime at) =>
      _prefs.setString('sync.lastSync.$userId', at.toIso8601String());

  @override
  Future<List<String>> pendingImageDeletions() async =>
      await _prefs.getStringList(_deletionsKey) ?? const [];

  @override
  Future<void> addImageDeletion(String imageId) async {
    final ids = {...await pendingImageDeletions(), imageId};
    await _prefs.setStringList(_deletionsKey, ids.toList());
  }

  @override
  Future<void> removeImageDeletion(String imageId) async {
    final ids = [...await pendingImageDeletions()]..remove(imageId);
    await _prefs.setStringList(_deletionsKey, ids);
  }
}

class MemorySyncStore implements SyncStore {
  final cursors = <String, int>{};
  final lastSyncs = <String, DateTime>{};
  final deletions = <String>{};

  @override
  Future<int> readCursor(String userId) async => cursors[userId] ?? 0;

  @override
  Future<void> writeCursor(String userId, int cursor) async =>
      cursors[userId] = cursor;

  @override
  Future<DateTime?> readLastSync(String userId) async => lastSyncs[userId];

  @override
  Future<void> writeLastSync(String userId, DateTime at) async =>
      lastSyncs[userId] = at;

  @override
  Future<List<String>> pendingImageDeletions() async => deletions.toList();

  @override
  Future<void> addImageDeletion(String imageId) async => deletions.add(imageId);

  @override
  Future<void> removeImageDeletion(String imageId) async =>
      deletions.remove(imageId);
}
