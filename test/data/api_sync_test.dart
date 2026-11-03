import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:verger/core/app_config.dart';
import 'package:verger/core/month_range.dart';
import 'package:verger/data/api/token_store.dart';
import 'package:verger/data/api/verger_api.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/sync/image_files.dart';
import 'package:verger/data/sync/sync_service.dart';

import '../support/fake_verger_server.dart';
import '../support/test_device.dart';

const _hasher = testHasher;

void main() {
  // Two simulated phones = two databases in one process, on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('AppConfig', () {
    test('reads the YAML file and normalises the URL', () {
      final config = AppConfig.fromYaml('''
api:
  base_url: https://api.verger.test/
  timeout_seconds: 5
sync:
  enabled: false
  interval_minutes: 30
''');
      expect(config.apiBaseUrl.toString(), 'https://api.verger.test');
      expect(config.requestTimeout, const Duration(seconds: 5));
      expect(config.syncEnabled, isFalse);
      expect(config.syncInterval, const Duration(minutes: 30));
      expect(config.syncDebounce, const Duration(seconds: 5)); // default
    });

    test('the bundled config file is valid', () {
      final config = AppConfig.fromYaml(
        File(AppConfig.assetPath).readAsStringSync(),
      );
      expect(config.apiBaseUrl.host, isNotEmpty);
      expect(config.syncEnabled, isTrue);
    });
  });

  group('VergerApi', () {
    late FakeVergerServer server;
    late VergerApi api;
    late MemoryTokenStore tokens;

    setUp(() {
      server = FakeVergerServer()
        ..addUser('u1', 'alice', 'alice@mail.com', 'motdepasse');
      tokens = MemoryTokenStore();
      api = VergerApi(
        baseUrl: Uri.parse('http://verger.test'),
        tokens: tokens,
        client: server.client,
      );
    });

    test('errors carry the API code', () async {
      await expectLater(
        api.login('alice', 'mauvais'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'status', 401)
              .having((e) => e.code, 'code', 'invalid_credentials'),
        ),
      );
    });

    test('an expired access token is refreshed once, then retried', () async {
      await api.login('alice', 'motdepasse');
      server.expireAccessTokens();
      final account = await api.account();
      expect(account.id, 'u1');
      expect(
        server.calls.where((c) => c == 'POST /auth/refresh'),
        hasLength(1),
      );
    });

    test('a refused refresh token ends the session', () async {
      await api.login('alice', 'motdepasse');
      server.expireAccessTokens();
      await tokens.write(
        ServerSession(
          accessToken: 'expired',
          refreshToken: 'revoked',
          accessExpiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
      await expectLater(api.account(), throwsA(isA<SessionExpiredException>()));
      expect(await tokens.read(), isNull);
    });
  });

  group('auth + sync between two phones', () {
    late FakeVergerServer server;

    setUp(() => server = FakeVergerServer());

    test(
      'register offline-first account, sync, then log in on a new phone',
      () async {
        final phoneA = await TestDevice.create(server.client);

        // Phone A: local account, linked to the server with the same id.
        final linked = phoneA.auth.serverLinked.first;
        final user = await phoneA.auth.register(
          const RegisterInput(
            username: 'alice',
            email: 'alice@mail.com',
            password: 'motdepasse',
          ),
        );
        await linked;
        expect(server.users.keys, [user.id]);

        final image = await phoneA.addImage([1, 2, 3, 4]);
        final fruit = await phoneA.fruits.createFruit(
          user.id,
          const FruitInput(
            name: 'Golden',
            type: 'Pomme',
            flowering: MonthRange(4, 5),
            harvest: MonthRange(9, 10),
          ),
        );
        final orchard = await phoneA.orchards.createOrchard(
          user.id,
          OrchardInput(name: 'Moulin', place: 'Lyon', illustrationPath: image),
        );
        final lineA = await phoneA.orchards.addLine(
          orchard.id,
          const InsertAtEnd(),
        );
        final lineB = await phoneA.orchards.addLine(
          orchard.id,
          const InsertAtEnd(),
        );
        final tree = await phoneA.trees.createTree(
          lineB.id,
          const InsertAtEnd(),
          TreeInput(name: 'Pommier', fruitId: fruit.id),
        );
        await phoneA.trees.addComment(tree.id, 'Taille faite');
        await phoneA.notes.createNote(
          user.id,
          NoteInput(title: 'Courses', content: 'Engrais', date: DateTime(2026)),
        );
        expect(await phoneA.sync.pendingCount(user.id), 7);

        final reportA = await phoneA.sync.sync(user.id);
        expect(reportA.pushed, 7);
        expect(reportA.problems, isEmpty);
        expect(reportA.imagesUploaded, 1);
        expect(await phoneA.sync.pendingCount(user.id), 0);
        expect(server.images.values.single, Uint8List.fromList([1, 2, 3, 4]));
        // Server shape: image id instead of the device path, no userId.
        final serverOrchard = server.rows['orchards']![orchard.id]!;
        expect(serverOrchard['illustrationImageId'], ImageFiles.idOf(image));
        expect(serverOrchard.containsKey('illustrationPath'), isFalse);
        expect(serverOrchard.containsKey('userId'), isFalse);
        expect(serverOrchard['updatedAt'], endsWith('Z'));

        // Phone B: never used, the account only exists on the server.
        final phoneB = await TestDevice.create(server.client);
        final userB = await phoneB.auth.login('alice@mail.com', 'motdepasse');
        expect(userB.id, user.id);

        final reportB = await phoneB.sync.sync(userB.id);
        expect(reportB.problems, isEmpty);
        expect(reportB.pulled, 7);
        expect(reportB.imagesDownloaded, 1);

        final pulledFruit = await phoneB.fruits.getFruit(fruit.id);
        expect(pulledFruit.floweringFrom, 4);
        expect(pulledFruit.harvestTo, 10);
        expect(pulledFruit.syncStatus, SyncStatus.synced);
        final detail = await phoneB.trees.watchTree(tree.id).first;
        expect(detail!.label, 'B-1');
        expect(detail.fruit?.name, 'Golden');
        expect(
          (await phoneB.trees.watchComments(tree.id).first).single.content,
          'Taille faite',
        );
        expect(
          (await phoneB.notes.watchNotes(user.id).first).single.title,
          'Courses',
        );
        final orchardB = await phoneB.orchards.getOrchard(orchard.id);
        expect(
          ImageFiles.idOf(orchardB.illustrationPath),
          ImageFiles.idOf(image),
        );
        expect(File(orchardB.illustrationPath!).readAsBytesSync(), [
          1,
          2,
          3,
          4,
        ]);
        expect(await phoneB.sync.pendingCount(user.id), 0);

        // Phone A inserts a line before A: codes shift on phone B too.
        final inserted = await phoneA.orchards.addLine(
          orchard.id,
          InsertBefore(lineA.id),
        );
        await phoneA.sync.sync(user.id);
        final reportShift = await phoneB.sync.sync(user.id);
        expect(reportShift.problems, isEmpty);
        expect(
          {
            for (final l in await phoneB.orchards.getLines(orchard.id))
              l.id: l.code,
          },
          {inserted.id: 'A', lineA.id: 'B', lineB.id: 'C'},
        );

        // Phone B deletes the tree: gone on phone A after its sync.
        await phoneB.trees.deleteTree(tree.id);
        await phoneB.sync.sync(user.id);
        await phoneA.sync.sync(user.id);
        expect(await phoneA.trees.watchTree(tree.id).first, isNull);
      },
    );

    test('a newer server copy replaces a stale local edit', () async {
      final phone = await TestDevice.create(server.client);
      final linked = phone.auth.serverLinked.first;
      final user = await phone.auth.register(
        const RegisterInput(
          username: 'bob',
          email: 'bob@mail.com',
          password: 'motdepasse',
        ),
      );
      await linked;
      final note = await phone.notes.createNote(
        user.id,
        NoteInput(title: 'Local', content: '', date: DateTime(2026)),
      );
      await phone.sync.sync(user.id);

      // Edited locally (pending)…
      await phone.notes.saveNote(note.id, body: '[]', plainText: 'Local 2\n');
      // …but another phone pushed a later version meanwhile.
      final server0 = Map<String, dynamic>.of(server.rows['notes']![note.id]!)
        ..['title'] = 'Autre téléphone'
        ..['updatedAt'] = DateTime.now()
            .add(const Duration(hours: 1))
            .toUtc()
            .toIso8601String();
      server.put('notes', server0, user.id);

      final report = await phone.sync.sync(user.id);
      expect(report.problems, isEmpty);
      final local = (await phone.notes.watchNote(note.id).first)!;
      expect(local.title, 'Autre téléphone');
      expect(local.syncStatus, SyncStatus.synced);
    });

    test(
      'an account created offline takes the server id when linked',
      () async {
        server.addUser('srv-carol', 'carol', 'carol@mail.com', 'motdepasse');
        final phone = await TestDevice.create(server.client);

        // Created while the server was not configured.
        final offline = AuthRepository(
          phone.db,
          phone.session,
          hasher: _hasher,
        );
        final local = await offline.register(
          const RegisterInput(
            username: 'carol',
            email: 'carol@mail.com',
            password: 'motdepasse',
          ),
        );
        await phone.notes.createNote(
          local.id,
          NoteInput(title: 'Avant', content: '', date: DateTime(2026)),
        );

        final linked = phone.auth.serverLinked.first;
        await phone.auth.login('carol', 'motdepasse');
        final user = await linked;
        expect(user.id, 'srv-carol');
        expect(await phone.session.readUserId(), 'srv-carol');
        expect(
          (await phone.notes.watchNotes('srv-carol').first).single.title,
          'Avant',
        );
        expect(await phone.db.usersDao.findById(local.id), isNull);
      },
    );

    test('replaced pictures are deleted on the server', () async {
      final phone = await TestDevice.create(server.client);
      final linked = phone.auth.serverLinked.first;
      final user = await phone.auth.register(
        const RegisterInput(
          username: 'dan',
          email: 'dan@mail.com',
          password: 'motdepasse',
        ),
      );
      await linked;
      final first = await phone.addImage([1]);
      final fruit = await phone.fruits.createFruit(
        user.id,
        FruitInput(name: 'Kiwi', illustrationPath: first),
      );
      await phone.sync.sync(user.id);
      expect(server.images.keys, [ImageFiles.idOf(first)]);

      final second = await phone.addImage([2]);
      await phone.fruits.updateFruit(
        fruit.id,
        FruitInput(name: 'Kiwi', illustrationPath: second),
      );
      await phone.sync.sync(user.id);
      expect(server.images.keys, [ImageFiles.idOf(second)]);
      expect(await phone.store.pendingImageDeletions(), isEmpty);
    });

    test('offline: the sync fails with NetworkException, data stays', () async {
      final phone = await TestDevice.create(server.client);
      final offlineApi = VergerApi(
        // Nothing listens on this port.
        baseUrl: Uri.parse('http://127.0.0.1:1'),
        tokens: MemoryTokenStore(
          ServerSession(
            accessToken: 'a',
            refreshToken: 'r',
            accessExpiresAt: DateTime.now().add(const Duration(hours: 1)),
          ),
        ),
        timeout: const Duration(seconds: 2),
      );
      final sync = SyncService(
        db: phone.db,
        api: offlineApi,
        store: phone.store,
        files: ImageFiles(documents: () async => phone.docs),
      );
      final user =
          await AuthRepository(
            phone.db,
            phone.session,
            hasher: _hasher,
          ).register(
            const RegisterInput(
              username: 'eve',
              email: 'eve@mail.com',
              password: 'motdepasse',
            ),
          );
      await phone.notes.createNote(
        user.id,
        NoteInput(title: 'Hors ligne', content: '', date: DateTime(2026)),
      );
      await expectLater(sync.sync(user.id), throwsA(isA<NetworkException>()));
      expect(await sync.pendingCount(user.id), 1);
    });
  });
}
