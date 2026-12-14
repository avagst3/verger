import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// In-memory stand-in for `verger_back`, following its README rules:
/// token refresh, last write wins on `updatedAt`, final deletions,
/// cursor based pull, images by id.
class FakeVergerServer {
  final users = <String, Map<String, String>>{}; // id → user
  final _access = <String, String>{}; // token → user id
  final _refresh = <String, String>{};
  final rows = <String, Map<String, Map<String, dynamic>>>{
    for (final t in tables) t: {},
  };
  final _seq = <String, int>{}; // "table/id" → seq
  final _owner = <String, String>{}; // "table/id" → user id
  final images = <String, Uint8List>{};

  /// Google account id (`sub`) → user id.
  final googleLinks = <String, String>{};

  /// `false`: like a server without GOOGLE_CLIENT_IDS (503).
  bool googleEnabled = true;
  var _counter = 0;
  var _nextSeq = 0;

  /// Every request path, e.g. "POST /sync/push".
  final calls = <String>[];

  static const tables = [
    'fruits',
    'orchards',
    'lines',
    'trees',
    'comments',
    'notes',
  ];

  late final http.Client client = MockClient(_handle);

  /// What [FakeGoogleAuth] hands out instead of a Google-signed JWT.
  static String googleToken(String sub, String email, String name) =>
      'google|$sub|$email|$name';

  /// Makes every current access token invalid (as if expired).
  void expireAccessTokens() => _access.clear();

  void addUser(String id, String username, String email, String password) =>
      users[id] = {
        'id': id,
        'username': username,
        'email': email,
        'password': password,
      };

  Future<http.Response> _handle(http.Request request) async {
    final path = request.url.path;
    calls.add('${request.method} $path');
    try {
      return switch ((request.method, path)) {
        ('GET', '/health') => _json(200, {'status': 'ok'}),
        ('POST', '/auth/register') => _register(_body(request)),
        ('POST', '/auth/login') => _login(_body(request)),
        ('POST', '/auth/refresh') => _doRefresh(_body(request)),
        ('POST', '/auth/logout') => http.Response('', 204),
        ('POST', '/auth/google') => _google(_body(request)),
        _ => _authed(request),
      };
    } on _Error catch (e) {
      return _json(e.status, {'error': e.code, 'message': e.code});
    }
  }

  Map<String, dynamic> _body(http.Request r) =>
      jsonDecode(r.body) as Map<String, dynamic>;

  http.Response _json(int status, Object body) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );

  Map<String, dynamic> _tokens(String userId) {
    final access = 'a-${_counter++}';
    final refresh = 'r-${_counter++}';
    _access[access] = userId;
    _refresh[refresh] = userId;
    return {'accessToken': access, 'refreshToken': refresh, 'expiresIn': 3600};
  }

  Map<String, dynamic> _account(String id) => {
    'id': id,
    'email': users[id]!['email'],
    'username': users[id]!['username'],
    'providers': [
      if (users[id]!['password']!.isNotEmpty) 'password',
      if (googleLinks.containsValue(id)) 'google',
    ],
    'createdAt': DateTime.now().toUtc().toIso8601String(),
  };

  http.Response _register(Map<String, dynamic> body) {
    final email = (body['email'] as String).toLowerCase();
    if (users.values.any((u) => u['email'] == email)) {
      throw const _Error(409, 'email_taken');
    }
    if (users.values.any((u) => u['username'] == body['username'])) {
      throw const _Error(409, 'username_taken');
    }
    final id = body['id'] as String? ?? 'server-${_counter++}';
    addUser(id, body['username'] as String, email, body['password'] as String);
    return _json(201, {
      'user': _account(id),
      ..._tokens(id),
      'isNewUser': true,
    });
  }

  http.Response _login(Map<String, dynamic> body) {
    final identifier = (body['identifier'] as String).toLowerCase();
    final user = users.values.where(
      (u) =>
          (u['email'] == identifier ||
              u['username']!.toLowerCase() == identifier) &&
          u['password'] == body['password'],
    );
    if (user.isEmpty) throw const _Error(401, 'invalid_credentials');
    final id = user.first['id']!;
    return _json(200, {
      'user': _account(id),
      ..._tokens(id),
      'isNewUser': false,
    });
  }

  /// Parsed [googleToken]: (sub, email, name).
  (String, String, String) _googleIdentity(Map<String, dynamic> body) {
    if (!googleEnabled) throw const _Error(503, 'google_auth_disabled');
    final parts = (body['idToken'] as String).split('|');
    if (parts.length != 4 || parts[0] != 'google') {
      throw const _Error(401, 'invalid_google_token');
    }
    return (parts[1], parts[2].toLowerCase(), parts[3]);
  }

  /// Same rules as verger_back: sign in, or register on first use, but
  /// never silently join a password account using the same email.
  http.Response _google(Map<String, dynamic> body) {
    final (sub, email, name) = _googleIdentity(body);
    var id = googleLinks[sub];
    final isNew = id == null;
    if (id == null) {
      if (users.values.any((u) => u['email'] == email)) {
        throw const _Error(409, 'google_link_required');
      }
      id = 'server-${_counter++}';
      addUser(id, name.replaceAll(' ', '.'), email, '');
      googleLinks[sub] = id;
    }
    return _json(200, {
      'user': _account(id),
      ..._tokens(id),
      'isNewUser': isNew,
    });
  }

  http.Response _linkGoogle(String userId, Map<String, dynamic> body) {
    final (sub, _, _) = _googleIdentity(body);
    final owner = googleLinks[sub];
    if (owner != null && owner != userId) {
      throw const _Error(409, 'google_already_linked');
    }
    if (owner == null && googleLinks.containsValue(userId)) {
      throw const _Error(409, 'already_exists');
    }
    googleLinks[sub] = userId;
    return _json(200, _account(userId));
  }

  http.Response _doRefresh(Map<String, dynamic> body) {
    final userId = _refresh.remove(body['refreshToken']);
    if (userId == null) throw const _Error(401, 'invalid_refresh_token');
    return _json(200, _tokens(userId));
  }

  http.Response _authed(http.Request request) {
    final auth = request.headers['Authorization'] ?? '';
    final userId = _access[auth.replaceFirst('Bearer ', '')];
    if (userId == null) throw const _Error(401, 'invalid_token');
    final path = request.url.path;

    if (path == '/sync/push') return _push(userId, _body(request));
    if (path == '/sync/pull') {
      return _pull(userId, int.parse(request.url.queryParameters['cursor']!));
    }
    if (path == '/account') {
      if (request.method == 'GET') return _json(200, _account(userId));
      if (request.method == 'DELETE') {
        users.remove(userId);
        return http.Response('', 204);
      }
    }
    if (path == '/account/password' && request.method == 'PUT') {
      final body = _body(request);
      final user = users[userId];
      if (user == null) throw const _Error(404, 'not_found');
      if (user['password']!.isNotEmpty &&
          user['password'] != body['currentPassword']) {
        throw const _Error(401, 'invalid_credentials');
      }
      user['password'] = body['newPassword'] as String;
      return http.Response('', 204);
    }
    if (path == '/account/google') return _linkGoogle(userId, _body(request));
    if (path == '/images/missing') {
      final ids = _body(request)['ids'] as List<dynamic>;
      return _json(200, {
        'missing': [
          for (final id in ids)
            if (!images.containsKey(id)) id,
        ],
      });
    }
    if (path.startsWith('/images/')) {
      final id = path.substring('/images/'.length);
      switch (request.method) {
        case 'PUT':
          images[id] = request.bodyBytes;
          return _json(201, {'id': id});
        case 'GET':
          final bytes = images[id];
          if (bytes == null) throw const _Error(404, 'not_found');
          return http.Response.bytes(
            bytes,
            200,
            headers: {'content-type': 'image/png'},
          );
        case 'DELETE':
          images.remove(id);
          return http.Response('', 204);
      }
    }
    throw const _Error(404, 'not_found');
  }

  http.Response _push(String userId, Map<String, dynamic> body) {
    final accepted = <String>[];
    final rejected = <Map<String, dynamic>>[];
    for (final table in tables) {
      for (final raw in body[table] as List<dynamic>? ?? const []) {
        final record = Map<String, dynamic>.of(raw as Map<String, dynamic>);
        final id = record['id'] as String;
        final current = rows[table]![id];
        if (current != null) {
          final deleted = current['deletedAt'] != null;
          final newer = DateTime.parse(
            current['updatedAt'] as String,
          ).isAfter(DateTime.parse(record['updatedAt'] as String));
          if (deleted || newer) {
            rejected.add({
              'table': table,
              'id': id,
              'reason': 'stale',
              'serverRecord': current,
            });
            continue;
          }
        }
        // Like the real server: one line code per orchard, checked per row.
        if (table == 'lines' &&
            rows['lines']!.values.any(
              (l) =>
                  l['id'] != id &&
                  l['deletedAt'] == null &&
                  l['orchardId'] == record['orchardId'] &&
                  l['code'] == record['code'],
            )) {
          rejected.add({
            'table': table,
            'id': id,
            'reason': 'conflict',
            'message': 'Value already used (lines_orchard_id_code_key)',
          });
          continue;
        }
        put(table, record, userId);
        accepted.add(id);
      }
    }
    return _json(200, {'accepted': accepted, 'rejected': rejected});
  }

  /// Stores a row as if another device had pushed it.
  void put(String table, Map<String, dynamic> record, String userId) {
    final id = record['id'] as String;
    rows[table]![id] = record;
    _seq['$table/$id'] = ++_nextSeq;
    _owner['$table/$id'] = userId;
  }

  http.Response _pull(String userId, int cursor) {
    var max = cursor;
    final changes = <String, List<Map<String, dynamic>>>{};
    for (final table in tables) {
      final entries =
          rows[table]!.entries.where((e) {
            final key = '$table/${e.key}';
            return _owner[key] == userId && _seq[key]! > cursor;
          }).toList()..sort(
            (a, b) =>
                _seq['$table/${a.key}']!.compareTo(_seq['$table/${b.key}']!),
          );
      changes[table] = [for (final e in entries) e.value];
      for (final e in entries) {
        final seq = _seq['$table/${e.key}']!;
        if (seq > max) max = seq;
      }
    }
    return _json(200, {'cursor': max, 'changes': changes});
  }
}

class _Error implements Exception {
  final int status;
  final String code;

  const _Error(this.status, this.code);
}
