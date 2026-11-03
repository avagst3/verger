import 'package:shared_preferences/shared_preferences.dart';

/// Persists the id of the logged-in user between app launches.
abstract class SessionStore {
  Future<String?> readUserId();
  Future<void> writeUserId(String userId);
  Future<void> clear();
}

class PrefsSessionStore implements SessionStore {
  static const _key = 'session.userId';
  final SharedPreferencesAsync _prefs;

  PrefsSessionStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  @override
  Future<String?> readUserId() => _prefs.getString(_key);

  @override
  Future<void> writeUserId(String userId) => _prefs.setString(_key, userId);

  @override
  Future<void> clear() => _prefs.remove(_key);
}

class MemorySessionStore implements SessionStore {
  String? _userId;

  @override
  Future<String?> readUserId() async => _userId;

  @override
  Future<void> writeUserId(String userId) async => _userId = userId;

  @override
  Future<void> clear() async => _userId = null;
}
