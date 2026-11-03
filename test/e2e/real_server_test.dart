// End-to-end test against a real `verger_back` (with its PostgreSQL).
// Skipped unless VERGER_E2E_URL is set, e.g.:
//   VERGER_E2E_URL=http://localhost:8000 flutter test test/e2e
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:verger/core/month_range.dart';
import 'package:verger/data/api/token_store.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/sync/image_files.dart';

import '../support/test_device.dart';

final _url = Platform.environment['VERGER_E2E_URL'];

/// 1×1 PNG: the server checks image formats from the bytes.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'two phones sync through the real API',
    () async {
      final suffix = DateTime.now().microsecondsSinceEpoch;
      final email = 'e2e$suffix@verger.test';
      const password = 'motdepasse-e2e';

      final phoneA = await TestDevice.create(null, baseUrl: _url!);
      expect(await phoneA.api.isReachable(), isTrue);

      final linked = phoneA.auth.serverLinked.first;
      final user = await phoneA.auth.register(
        RegisterInput(
          username: 'e2e_$suffix',
          email: email,
          password: password,
        ),
      );
      await linked;

      final image = await phoneA.addImage(_png);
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
        OrchardInput(name: 'Moulin', place: 'Lyon', mapPath: image),
      );
      final lineA = await phoneA.orchards.addLine(
        orchard.id,
        const InsertAtEnd(),
      );
      final tree = await phoneA.trees.createTree(
        lineA.id,
        const InsertAtEnd(),
        TreeInput(
          name: 'Pommier',
          fruitId: fruit.id,
          plantedAt: DateTime(2020),
        ),
      );
      await phoneA.trees.addComment(tree.id, 'Taille faite');
      await phoneA.notes.createNote(
        user.id,
        NoteInput(
          title: 'Courses',
          content: 'Engrais',
          date: DateTime(2026),
          body: r'[{"insert":"Courses\n"}]',
        ),
      );

      final reportA = await phoneA.sync.sync(user.id);
      expect(reportA.problems, isEmpty, reason: '${reportA.problems}');
      expect(reportA.pushed, 6);
      expect(reportA.imagesUploaded, 1);

      // New phone: the account only exists on the server.
      final phoneB = await TestDevice.create(null, baseUrl: _url!);
      final userB = await phoneB.auth.login(email, password);
      expect(userB.id, user.id);
      final reportB = await phoneB.sync.sync(userB.id);
      expect(reportB.problems, isEmpty, reason: '${reportB.problems}');
      expect(reportB.pulled, 6);
      expect(reportB.imagesDownloaded, 1);

      final detail = await phoneB.trees.watchTree(tree.id).first;
      expect(detail!.label, 'A-1');
      expect(detail.fruit?.harvestFrom, 9);
      expect(detail.tree.plantedAt, DateTime(2020));
      final orchardB = await phoneB.orchards.getOrchard(orchard.id);
      expect(ImageFiles.idOf(orchardB.mapPath), ImageFiles.idOf(image));
      expect(File(orchardB.mapPath!).readAsBytesSync(), _png);

      // Line insertion shifts codes on the other phone.
      final inserted = await phoneB.orchards.addLine(
        orchard.id,
        InsertBefore(lineA.id),
      );
      final shift = await phoneB.sync.sync(user.id);
      expect(shift.problems, isEmpty, reason: '${shift.problems}');
      final pulled = await phoneA.sync.sync(user.id);
      expect(pulled.problems, isEmpty, reason: '${pulled.problems}');
      expect(
        {
          for (final l in await phoneA.orchards.getLines(orchard.id))
            l.id: l.code,
        },
        {inserted.id: 'A', lineA.id: 'B'},
      );

      // Deletion travels too.
      await phoneA.trees.deleteTree(tree.id);
      await phoneA.sync.sync(user.id);
      await phoneB.sync.sync(user.id);
      expect(await phoneB.trees.watchTree(tree.id).first, isNull);

      // Expired access token: the client refreshes by itself.
      final session = (await phoneB.tokens.read())!;
      await phoneB.tokens.write(
        ServerSession(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          accessExpiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
      );
      expect((await phoneB.api.account()).id, user.id);
    },
    skip: _url == null
        ? 'Set VERGER_E2E_URL to run against a real server'
        : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
