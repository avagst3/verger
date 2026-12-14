import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:verger/data/api/token_store.dart';

/// Error answered by the API: `{ "error": "<code>", "message": "..." }`.
class ApiException implements Exception {
  final int statusCode;

  /// Stable code, e.g. `email_taken`, `invalid_credentials`.
  final String code;
  final String message;

  const ApiException(this.statusCode, this.code, this.message);

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

/// The server could not be reached (offline, timeout, DNS…).
class NetworkException implements Exception {
  final Object cause;

  const NetworkException(this.cause);

  @override
  String toString() => 'NetworkException: $cause';
}

/// No server session, or the refresh token was refused: log in again.
class SessionExpiredException implements Exception {
  const SessionExpiredException();
}

/// Account as returned by the server.
class RemoteAccount {
  final String id;
  final String email;
  final String username;
  final List<String> providers;

  const RemoteAccount({
    required this.id,
    required this.email,
    required this.username,
    required this.providers,
  });

  factory RemoteAccount.fromJson(Map<String, dynamic> json) => RemoteAccount(
    id: json['id'] as String,
    email: json['email'] as String,
    username: json['username'] as String,
    providers: [
      for (final p in json['providers'] as List<dynamic>? ?? const []) '$p',
    ],
  );
}

class AuthResult {
  final RemoteAccount account;
  final ServerSession session;
  final bool isNewUser;

  const AuthResult(this.account, this.session, this.isNewUser);
}

/// Downloaded image: `null` bytes when the server does not have it yet (404).
class DownloadedImage {
  final Uint8List bytes;
  final String contentType;

  const DownloadedImage(this.bytes, this.contentType);
}

/// HTTP client of the Verger API (`verger_back`). Stores and refreshes the
/// server session in [tokens] by itself.
class VergerApi {
  final Uri baseUrl;
  final Duration timeout;
  final TokenStore tokens;
  final http.Client _http;

  /// Shared by concurrent requests: a refresh token is single use.
  Future<ServerSession>? _refreshing;

  VergerApi({
    required this.baseUrl,
    required this.tokens,
    this.timeout = const Duration(seconds: 20),
    http.Client? client,
  }) : _http = client ?? http.Client();

  Uri _uri(String path, [Map<String, String>? query]) =>
      baseUrl.replace(path: '${baseUrl.path}$path', queryParameters: query);

  // --- Public routes ---

  Future<bool> isReachable() async {
    try {
      final response = await _send('GET', '/health');
      return response.statusCode == 200;
    } on NetworkException {
      return false;
    }
  }

  /// [id]: the user created offline, so its rows keep the same owner.
  Future<AuthResult> register({
    required String id,
    required String username,
    required String email,
    required String password,
  }) => _auth('/auth/register', {
    'id': id,
    'username': username,
    'email': email,
    'password': password,
  });

  /// [identifier]: email or username.
  Future<AuthResult> login(String identifier, String password) =>
      _auth('/auth/login', {'identifier': identifier, 'password': password});

  /// Signs in with a Google ID token; the server registers the account on
  /// first use (`isNewUser`).
  Future<AuthResult> googleSignIn(String idToken) =>
      _auth('/auth/google', {'idToken': idToken});

  /// Revokes the refresh token (best effort) and forgets the session.
  Future<void> logout() async {
    final session = await tokens.read();
    await tokens.clear();
    if (session == null) return;
    try {
      await _send(
        'POST',
        '/auth/logout',
        json: {'refreshToken': session.refreshToken},
      );
    } on NetworkException {
      // The token expires by itself; nothing else to do offline.
    }
  }

  Future<bool> get hasSession async => await tokens.read() != null;

  // --- Authenticated routes ---

  Future<RemoteAccount> account() async =>
      RemoteAccount.fromJson(await _authedJson('GET', '/account'));

  /// Lets the current account also sign in with this Google account.
  Future<RemoteAccount> linkGoogle(String idToken) async =>
      RemoteAccount.fromJson(
        await _authedJson(
          'POST',
          '/account/google',
          json: {'idToken': idToken},
        ),
      );

  Future<RemoteAccount> updateAccount({String? username, String? email}) async =>
      RemoteAccount.fromJson(
        await _authedJson(
          'PATCH',
          '/account',
          json: {
            'username': ?username,
            'email': ?email,
          },
        ),
      );

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final response = await _authed(
      'PUT',
      '/account/password',
      json: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
    _ensureOk(response);
  }

  Future<void> deleteAccount() async {
    final response = await _authed('DELETE', '/account');
    _ensureOk(response);
    await tokens.clear();
  }

  /// Downloads a full ZIP backup (account data + images).
  Future<Uint8List> downloadBackup() async {
    final response = await _authed('GET', '/account/backup');
    _ensureOk(response);
    return response.bodyBytes;
  }

  /// Restores user data + images from a ZIP backup created by [downloadBackup].
  Future<Map<String, dynamic>> restoreBackup(Uint8List zipBytes) async {
    final response = await _authed(
      'POST',
      '/account/backup/restore',
      bytes: zipBytes,
      contentType: 'application/zip',
    );
    _ensureOk(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> push(Map<String, dynamic> changes) =>
      _authedJson('POST', '/sync/push', json: changes);

  Future<Map<String, dynamic>> pull(int cursor) =>
      _authedJson('GET', '/sync/pull', query: {'cursor': '$cursor'});

  Future<List<String>> missingImages(List<String> ids) async {
    final body = await _authedJson(
      'POST',
      '/images/missing',
      json: {'ids': ids},
    );
    return [for (final id in body['missing'] as List<dynamic>) '$id'];
  }

  Future<void> uploadImage(String id, Uint8List bytes) async {
    final response = await _authed(
      'PUT',
      '/images/$id',
      bytes: bytes,
      contentType: 'application/octet-stream',
    );
    _ensureOk(response);
  }

  /// `null` when the server does not have the image yet.
  Future<DownloadedImage?> downloadImage(String id) async {
    final response = await _authed('GET', '/images/$id');
    if (response.statusCode == 404) return null;
    _ensureOk(response);
    return DownloadedImage(
      response.bodyBytes,
      response.headers['content-type'] ?? 'application/octet-stream',
    );
  }

  Future<void> deleteImage(String id) async {
    final response = await _authed('DELETE', '/images/$id');
    if (response.statusCode == 404) return;
    _ensureOk(response);
  }

  // --- Plumbing ---

  Future<AuthResult> _auth(String path, Map<String, dynamic> body) async {
    final response = await _send('POST', path, json: body);
    _ensureOk(response);
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final session = ServerSession.fromTokens(json);
    await tokens.write(session);
    return AuthResult(
      RemoteAccount.fromJson(json['user'] as Map<String, dynamic>),
      session,
      json['isNewUser'] as bool? ?? false,
    );
  }

  Future<Map<String, dynamic>> _authedJson(
    String method,
    String path, {
    Object? json,
    Map<String, String>? query,
  }) async {
    final response = await _authed(method, path, json: json, query: query);
    _ensureOk(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Sends with the access token; on `401` refreshes once and retries.
  Future<http.Response> _authed(
    String method,
    String path, {
    Object? json,
    Map<String, String>? query,
    Uint8List? bytes,
    String? contentType,
  }) async {
    var session = await tokens.read();
    if (session == null) throw const SessionExpiredException();
    if (session.isAccessExpired) session = await _refresh(session);

    Future<http.Response> send(ServerSession s) => _send(
      method,
      path,
      json: json,
      query: query,
      bytes: bytes,
      contentType: contentType,
      bearer: s.accessToken,
    );

    final response = await send(session);
    if (response.statusCode != 401) return response;
    return send(await _refresh(session));
  }

  Future<ServerSession> _refresh(ServerSession current) => _refreshing ??=
      _doRefresh(current).whenComplete(() => _refreshing = null);

  Future<ServerSession> _doRefresh(ServerSession current) async {
    final response = await _send(
      'POST',
      '/auth/refresh',
      json: {'refreshToken': current.refreshToken},
    );
    if (response.statusCode == 401) {
      await tokens.clear();
      throw const SessionExpiredException();
    }
    _ensureOk(response);
    final session = ServerSession.fromTokens(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    await tokens.write(session);
    return session;
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Object? json,
    Map<String, String>? query,
    Uint8List? bytes,
    String? contentType,
    String? bearer,
  }) async {
    final request = http.Request(method, _uri(path, query));
    request.headers['Accept'] = 'application/json';
    if (bearer != null) request.headers['Authorization'] = 'Bearer $bearer';
    if (json != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(json);
    } else if (bytes != null) {
      request.headers['Content-Type'] =
          contentType ?? 'application/octet-stream';
      request.bodyBytes = bytes;
    }
    try {
      final streamed = await _http.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException catch (e) {
      throw NetworkException(e);
    } on TimeoutException catch (e) {
      throw NetworkException(e);
    } on http.ClientException catch (e) {
      throw NetworkException(e);
    } on HandshakeException catch (e) {
      throw NetworkException(e);
    }
  }

  void _ensureOk(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    var code = 'http_${response.statusCode}';
    var message = response.reasonPhrase ?? 'Erreur serveur';
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      code = body['error'] as String? ?? code;
      message = body['message'] as String? ?? message;
    } on Object {
      // Not a JSON error body.
    }
    throw ApiException(response.statusCode, code, message);
  }

  void close() => _http.close();
}
