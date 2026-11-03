import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Server session: tokens returned by `/auth/login`, `/auth/register` or
/// `/auth/refresh`.
class ServerSession {
  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;

  const ServerSession({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
  });

  factory ServerSession.fromTokens(Map<String, dynamic> json) => ServerSession(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    accessExpiresAt: DateTime.now().add(
      Duration(seconds: (json['expiresIn'] as num?)?.toInt() ?? 3600),
    ),
  );

  /// Refreshes a bit early so a request never leaves with an expired token.
  bool get isAccessExpired => DateTime.now().isAfter(
    accessExpiresAt.subtract(const Duration(seconds: 30)),
  );

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'accessExpiresAt': accessExpiresAt.toIso8601String(),
  };

  factory ServerSession.fromJson(Map<String, dynamic> json) => ServerSession(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    accessExpiresAt: DateTime.parse(json['accessExpiresAt'] as String),
  );
}

/// Persists the [ServerSession] (refresh tokens must stay secret).
abstract class TokenStore {
  Future<ServerSession?> read();
  Future<void> write(ServerSession session);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  static const _key = 'verger.serverSession';
  final FlutterSecureStorage _storage;

  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<ServerSession?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return ServerSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(ServerSession session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class MemoryTokenStore implements TokenStore {
  ServerSession? session;

  MemoryTokenStore([this.session]);

  @override
  Future<ServerSession?> read() async => session;

  @override
  Future<void> write(ServerSession value) async => session = value;

  @override
  Future<void> clear() async => session = null;
}
