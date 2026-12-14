import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:verger/core/google_auth.dart';
import 'package:verger/core/password_hasher.dart';
import 'package:verger/data/api/verger_api.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/session_store.dart';

/// Offline-first authentication.
///
/// The local account (password hashed on the device) always works offline.
/// When an [api] is given, every login / registration also links the
/// account to the Verger server, so the data can be synchronised:
/// - known locally: local check, then server login (or registration with
///   the local user id) in the background;
/// - unknown locally (new phone): server login, then the local account is
///   created from the server one.
///
/// Google accounts need the server (it verifies the Google token): the
/// first sign-in creates the local account from the server one, later
/// launches restore the session offline like any account.
class AuthRepository {
  final AppDatabase _db;
  final SessionStore _session;
  final PasswordHasher _hasher;
  final VergerApi? _api;
  final GoogleAuth? _google;

  final _linked = StreamController<User>.broadcast();

  /// Last background link failure, readable (null when linked or unknown).
  String? lastLinkError;

  AuthRepository(
    this._db,
    this._session, {
    PasswordHasher? hasher,
    VergerApi? api,
    GoogleAuth? google,
  }) : _hasher = hasher ?? const PasswordHasher(),
       _api = api,
       _google = google;

  bool get hasServer => _api != null;

  /// Google ids configured at build time and a server to verify the token.
  bool get canUseGoogle => _api != null && (_google?.isAvailable ?? false);

  /// Emits the user each time it gets linked to the server. Its id may have
  /// changed to the server one (see [UsersDao.rekeyUser]).
  Stream<User> get serverLinked => _linked.stream;

  Future<bool> get isLinkedToServer async => await _api?.hasSession ?? false;

  /// Returns the user saved in the session, if it still exists.
  Future<User?> restoreSession() async {
    final userId = await _session.readUserId();
    if (userId == null) return null;
    final user = await _db.usersDao.findById(userId);
    if (user == null) await _session.clear();
    return user;
  }

  Future<User> register(RegisterInput input) async {
    final username = input.username.trim();
    final email = input.email.trim().toLowerCase();

    if (await _db.usersDao.findByEmail(email) != null) {
      throw const EmailAlreadyUsedException();
    }
    if (await _db.usersDao.findByUsername(username) != null) {
      throw const UsernameAlreadyUsedException();
    }

    final hashed = await _hasher.hash(input.password);
    final user = await _db.usersDao.insertUser(
      UsersCompanion.insert(
        username: username,
        email: email,
        authProvider: AuthProvider.password,
        passwordHash: Value(hashed.hash),
        passwordSalt: Value(hashed.salt),
      ),
    );
    await _session.writeUserId(user.id);
    _linkInBackground(user, input.password);
    return user;
  }

  /// [identifier] can be the email or the username.
  Future<User> login(String identifier, String password) async {
    final local = await _db.usersDao.findByIdentifier(identifier.trim());
    if (local != null && await _checkPassword(local, password)) {
      await _session.writeUserId(local.id);
      _linkInBackground(local, password);
      return local;
    }

    // Unknown here, or the password was changed on another phone.
    final api = _api;
    if (api != null) {
      final remote = await _tryServerLogin(api, identifier.trim(), password);
      if (remote != null) {
        final user = await _adopt(remote.account, password);
        await _session.writeUserId(user.id);
        lastLinkError = null;
        _linked.add(user);
        return user;
      }
    }
    throw const InvalidCredentialsException();
  }

  /// Settings "connect to the server": checks the local password, then
  /// links the account. Throws [ServerLinkException] with a readable cause.
  Future<User> connectToServer(String userId, String password) async {
    final user = await _db.usersDao.findById(userId);
    if (user == null || !await _checkPassword(user, password)) {
      throw const InvalidCredentialsException();
    }
    try {
      return await _link(user, password);
    } on NetworkException {
      throw const ServerLinkException(
        'Serveur injoignable, réessayez plus tard',
      );
    }
  }

  /// Only for password accounts: checks [current] before replacing it.
  /// Also updates the server password when a server session is active
  /// (best effort offline: network failures keep the local change).
  Future<void> changePassword(
    String userId,
    String current,
    String newPassword,
  ) async {
    final user = await _db.usersDao.findById(userId);
    if (user == null ||
        user.authProvider != AuthProvider.password ||
        user.passwordHash == null) {
      throw const ValidationException(
        "Ce compte n'utilise pas de mot de passe",
      );
    }
    if (!await _checkPassword(user, current)) {
      throw const ValidationException('Mot de passe actuel incorrect');
    }
    final api = _api;
    if (api != null && await api.hasSession) {
      try {
        await api.changePassword(current, newPassword);
      } on NetworkException {
        // Offline-first: keep working locally even if the server is unreachable.
      } on SessionExpiredException {
        // Session expired: local change still proceeds.
      } on ApiException catch (e) {
        throw ValidationException(e.message);
      }
    }
    final hashed = await _hasher.hash(newPassword);
    await _db.usersDao.updatePassword(userId, hashed.hash, hashed.salt);
  }

  /// Throws [GoogleSignInCanceledException] when the picker is closed,
  /// [GoogleLinkRequiredException] when a password account uses the email.
  Future<User> signInWithGoogle() async {
    final (credential, result) = await _googleServerSignIn();
    final User user;
    try {
      user = await _adoptGoogle(result.account, credential.googleId);
    } on AppException {
      // Keep no server session for an account that has no local copy.
      await _api!.logout();
      await _google!.signOut();
      rethrow;
    }
    await _session.writeUserId(user.id);
    lastLinkError = null;
    _linked.add(user);
    return user;
  }

  /// Réglages: lets the signed-in account also sign in with Google.
  Future<User> linkGoogle(String userId) async {
    final api = _api;
    final google = _google;
    if (api == null || google == null || !google.isAvailable) {
      throw const GoogleAuthUnavailableException();
    }
    if (!await api.hasSession) {
      throw const ServerLinkException(
        "Connectez d'abord ce compte au serveur (Réglages > Synchronisation)",
      );
    }
    final credential = await google.signIn();
    if (credential == null) throw const GoogleSignInCanceledException();
    try {
      await api.linkGoogle(credential.idToken);
    } on Object catch (e) {
      await google.signOut();
      throw switch (e) {
        ApiException(code: 'google_already_linked') =>
          const ServerLinkException(
            'Ce compte Google est déjà lié à un autre compte',
          ),
        ApiException(code: 'already_exists') => const ServerLinkException(
          'Un autre compte Google est déjà lié à ce compte',
        ),
        _ => _googleError(e),
      };
    }
    await _db.usersDao.setGoogleId(userId, credential.googleId);
    return (await _db.usersDao.findById(userId))!;
  }

  /// Réglages > Synchronisation for a Google account whose server session
  /// expired: no password to ask, Google proves it is the same account.
  Future<User> connectWithGoogle(String userId) async {
    final (credential, result) = await _googleServerSignIn();
    if (result.account.id != userId) {
      await _api!.logout();
      await _google!.signOut();
      throw const ServerLinkException(
        'Ce compte Google ne correspond pas au compte connecté',
      );
    }
    final user = (await _db.usersDao.findById(userId))!;
    if (user.googleId == null) {
      await _db.usersDao.setGoogleId(userId, credential.googleId);
    }
    lastLinkError = null;
    final linked = (await _db.usersDao.findById(userId))!;
    _linked.add(linked);
    return linked;
  }

  Future<void> logout() async {
    try {
      await _api?.logout();
    } on Object catch (e) {
      debugPrint('Server logout failed: $e');
    }
    try {
      // Next Google sign-in shows the account picker again.
      await _google?.signOut();
    } on Object catch (e) {
      debugPrint('Google sign-out failed: $e');
    }
    await _session.clear();
  }

  // --- Google ---

  /// Google account picker, then `POST /auth/google`.
  Future<(GoogleCredential, AuthResult)> _googleServerSignIn() async {
    final api = _api;
    final google = _google;
    if (api == null || google == null || !google.isAvailable) {
      throw const GoogleAuthUnavailableException();
    }
    final credential = await google.signIn();
    if (credential == null) throw const GoogleSignInCanceledException();
    try {
      return (credential, await api.googleSignIn(credential.idToken));
    } on Object catch (e) {
      // Let the user pick another Google account on the next attempt.
      await google.signOut();
      throw _googleError(e);
    }
  }

  /// Readable error for a failed Google call to the server.
  Object _googleError(Object e) => switch (e) {
    ApiException(code: 'google_link_required') =>
      const GoogleLinkRequiredException(),
    ApiException(code: 'google_auth_disabled') =>
      const GoogleAuthUnavailableException(),
    ApiException(code: 'google_email_not_verified') =>
      const ServerLinkException(
        "L'email de ce compte Google n'est pas vérifié",
      ),
    ApiException(:final message) => ServerLinkException(message),
    NetworkException() => const ServerLinkException(
      'Serveur injoignable : la connexion Google demande internet',
    ),
    SessionExpiredException() => const ServerLinkException(
      'Session serveur expirée : reconnectez-vous au serveur',
    ),
    _ => e,
  };

  /// Local copy of the server account a Google sign-in landed on.
  Future<User> _adoptGoogle(RemoteAccount account, String googleId) async {
    final known = await _db.usersDao.findById(account.id);
    if (known != null) {
      if (known.googleId == null) {
        await _db.usersDao.setGoogleId(known.id, googleId);
      }
      return (await _db.usersDao.findById(known.id))!;
    }
    // A local account with this email that the server does not know as
    // this one (created offline): link Google from it instead.
    if (await _db.usersDao.findByEmail(account.email) != null) {
      throw const GoogleLinkRequiredException();
    }
    if (await _db.usersDao.findByUsername(account.username) != null) {
      throw ServerLinkException(
        "Le nom d'utilisateur ${account.username} est déjà utilisé sur ce "
        'téléphone',
      );
    }
    return _db.usersDao.insertUser(
      UsersCompanion.insert(
        id: Value(account.id),
        username: account.username,
        email: account.email.toLowerCase(),
        authProvider: AuthProvider.google,
        googleId: Value(googleId),
        // Already known by the server.
        syncStatus: const Value(SyncStatus.synced),
      ),
    );
  }

  // --- Server link ---

  Future<bool> _checkPassword(User user, String password) async {
    final hash = user.passwordHash;
    final salt = user.passwordSalt;
    return user.authProvider == AuthProvider.password &&
        hash != null &&
        salt != null &&
        await _hasher.verify(password, hash, salt);
  }

  void _linkInBackground(User user, String password) {
    if (_api == null) return;
    unawaited(
      _link(user, password).then(
        (_) => lastLinkError = null,
        onError: (Object e) {
          lastLinkError = switch (e) {
            NetworkException() => 'Serveur injoignable',
            AppException(:final message) => message,
            _ => '$e',
          };
          debugPrint('Server link failed: $e');
        },
      ),
    );
  }

  /// Server login, or registration with the local id when the server does
  /// not know the account.
  Future<User> _link(User user, String password) async {
    final api = _api!;
    AuthResult result;
    try {
      result = await api.login(user.email, password);
    } on ApiException catch (e) {
      if (e.statusCode != 401) throw ServerLinkException(e.message);
      try {
        result = await api.register(
          id: user.id,
          username: user.username,
          email: user.email,
          password: password,
        );
      } on ApiException catch (e) {
        throw ServerLinkException(switch (e.code) {
          'email_taken' =>
            'Un compte serveur utilise déjà cet email avec un autre '
                'mot de passe',
          'username_taken' =>
            "Ce nom d'utilisateur est déjà pris sur le serveur",
          _ => e.message,
        });
      }
    }
    var linked = user;
    if (result.account.id != user.id) {
      linked = await _db.usersDao.rekeyUser(user.id, result.account.id);
      await _session.writeUserId(linked.id);
    }
    _linked.add(linked);
    return linked;
  }

  Future<AuthResult?> _tryServerLogin(
    VergerApi api,
    String identifier,
    String password,
  ) async {
    try {
      return await api.login(identifier, password);
    } on ApiException catch (e) {
      if (e.statusCode == 401) return null;
      rethrow;
    } on NetworkException {
      return null;
    }
  }

  /// Local copy of a server account, with the password hashed locally.
  Future<User> _adopt(RemoteAccount account, String password) async {
    final hashed = await _hasher.hash(password);
    final existing = await _db.usersDao.findByEmail(account.email);
    if (existing != null) {
      await _db.usersDao.updatePassword(existing.id, hashed.hash, hashed.salt);
      if (existing.id != account.id) {
        return _db.usersDao.rekeyUser(existing.id, account.id);
      }
      return (await _db.usersDao.findById(existing.id))!;
    }
    return _db.usersDao.insertUser(
      UsersCompanion.insert(
        id: Value(account.id),
        username: account.username,
        email: account.email.toLowerCase(),
        authProvider: AuthProvider.password,
        passwordHash: Value(hashed.hash),
        passwordSalt: Value(hashed.salt),
        // Already known by the server.
        syncStatus: const Value(SyncStatus.synced),
      ),
    );
  }

  void dispose() => _linked.close();
}
