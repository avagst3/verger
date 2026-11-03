import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:verger/core/google_auth.dart';
import 'package:verger/core/password_hasher.dart';
import 'package:verger/data/api/token_store.dart';
import 'package:verger/data/api/verger_api.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/session_store.dart';
import 'package:verger/data/repositories/tree_repository.dart';
import 'package:verger/data/sync/image_files.dart';
import 'package:verger/data/sync/sync_service.dart';
import 'package:verger/data/sync/sync_store.dart';

import 'fake_verger_server.dart';

/// Google account picker of a test phone: [next] is the account the user
/// picks, `null` when they close the picker.
class FakeGoogleAuth implements GoogleAuth {
  @override
  bool isAvailable = true;

  ({String sub, String email, String name})? next;
  int signOuts = 0;

  void pick(String sub, String email, [String name = 'Jean Dupont']) =>
      next = (sub: sub, email: email, name: name);

  @override
  Future<GoogleCredential?> signIn() async {
    final account = next;
    if (account == null) return null;
    return GoogleCredential(
      idToken: FakeVergerServer.googleToken(
        account.sub,
        account.email,
        account.name,
      ),
      googleId: account.sub,
      email: account.email,
    );
  }

  @override
  Future<void> signOut() async => signOuts++;
}

/// Few iterations keep tests fast; same algorithm.
const testHasher = PasswordHasher(iterations: 10);

/// One simulated phone: its own database, tokens, sync state and image folder.
class TestDevice {
  final AppDatabase db;
  final MemoryTokenStore tokens;
  final VergerApi api;
  final AuthRepository auth;
  final MemorySessionStore session;
  final MemorySyncStore store;
  final SyncService sync;
  final Directory docs;
  final FakeGoogleAuth google;

  TestDevice._(
    this.db,
    this.tokens,
    this.api,
    this.auth,
    this.session,
    this.store,
    this.sync,
    this.docs,
    this.google,
  );

  /// [client]: fake server client, or `null` for a real HTTP client.
  static Future<TestDevice> create(
    http.Client? client, {
    String baseUrl = 'http://verger.test',
  }) async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final tokens = MemoryTokenStore();
    final api = VergerApi(
      baseUrl: Uri.parse(baseUrl),
      tokens: tokens,
      client: client,
    );
    final session = MemorySessionStore();
    final google = FakeGoogleAuth();
    final auth = AuthRepository(
      db,
      session,
      hasher: testHasher,
      api: api,
      google: google,
    );
    final docs = await Directory.systemTemp.createTemp('verger_device');
    final store = MemorySyncStore();
    final sync = SyncService(
      db: db,
      api: api,
      store: store,
      files: ImageFiles(documents: () async => docs),
    );
    addTearDown(() async {
      await db.close();
      await docs.delete(recursive: true);
    });
    return TestDevice._(
      db,
      tokens,
      api,
      auth,
      session,
      store,
      sync,
      docs,
      google,
    );
  }

  OrchardRepository get orchards => OrchardRepository(db, syncStore: store);
  FruitRepository get fruits => FruitRepository(db, syncStore: store);
  TreeRepository get trees => TreeRepository(db);
  NoteRepository get notes => NoteRepository(db);

  /// A picked picture, named like ImageStorage does (`<uuid>.png`).
  Future<String> addImage(List<int> bytes) async {
    final dir = Directory(p.join(docs.path, 'images'))..createSync();
    final file = File(p.join(dir.path, '${const Uuid().v4()}.png'));
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
