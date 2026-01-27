import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:verger/data/models/entities/user.dart';

class AuthenticationRepository {
  final _storage = const FlutterSecureStorage();
  static const _kUserKey = 'UserStorageKey';

  /// Sign in with login or email
  Future<User> signIn({required String login, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock login - create a user session
    // In a real app we would use the backend response.
    final user = User(
      id: const Uuid().v4(),
      email: login.contains('@') ? login : 'John@Doe.com', // Placeholder
      password: password,
      login: login.contains('@') ? 'John' : login,
      token: 'mock_token_${const Uuid().v4()}',
    );

    // Persist user to secure storage
    await _storage.write(key: _kUserKey, value: jsonEncode(user.toJson()));
    return user;
  }

  Future<User> signUp({
    required String email,
    required String password,
    required String login,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final user = User(
      id: const Uuid().v4(),
      email: email,
      password: password,
      login: login,
      token: 'mock_token_${const Uuid().v4()}',
    );

    // Persist user to secure storage
    await _storage.write(key: _kUserKey, value: jsonEncode(user.toJson()));
    return user;
  }

  Future<void> signOut() async {
    await _storage.delete(key: _kUserKey);
  }

  Future<User?> check() async {
    try {
      final jsonString = await _storage.read(key: _kUserKey);
      if (jsonString != null) {
        return User.fromJson(jsonDecode(jsonString));
      }
    } catch (e) {
      await signOut();
    }
    return null;
  }
}
