import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verger/core/line_codes.dart';
import 'package:verger/core/password_hasher.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/fruit_periods.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/session_store.dart';
import 'package:verger/data/repositories/tree_repository.dart';

void main() {
  const hasher = PasswordHasher(iterations: 10);

  group('line codes', () {
    test('index <-> code like spreadsheet columns', () {
      expect(lineCodeFromIndex(0), 'A');
      expect(lineCodeFromIndex(25), 'Z');
      expect(lineCodeFromIndex(26), 'AA');
      expect(lineCodeFromIndex(51), 'AZ');
      expect(lineCodeFromIndex(52), 'BA');
      expect(lineCodeFromIndex(701), 'ZZ');
      expect(lineCodeFromIndex(702), 'AAA');
      for (var i = 0; i < 2000; i++) {
        expect(lineIndexFromCode(lineCodeFromIndex(i)), i);
      }
      expect(nextLineCode('Z'), 'AA');
      expect(nextLineCode('ZZ'), 'AAA');
      expect(compareLineCodes('Z', 'AA'), lessThan(0));
    });
  });

  group('orchard structure', () {
    late AppDatabase db;
    late OrchardRepository orchards;
    late TreeRepository trees;
    late FruitRepository fruits;
    late AuthRepository auth;
    late User user;
    late Orchard orchard;

    setUp(() async {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      orchards = OrchardRepository(db);
      trees = TreeRepository(db);
      fruits = FruitRepository(db);
      auth = AuthRepository(db, MemorySessionStore(), hasher: hasher);
      user = await auth.register(
        const RegisterInput(
          username: 'alice',
          email: 'alice@mail.com',
          password: 'motdepasse',
        ),
      );
      orchard = await orchards.createOrchard(
        user.id,
        const OrchardInput(name: 'Verger', place: 'Lyon'),
      );
    });

    tearDown(() => db.close());

    Future<List<String>> codes() async => [
      for (final l in await orchards.getLines(orchard.id)) l.code,
    ];

    test('lines are added at the end with the next letter, past Z', () async {
      for (var i = 0; i < 28; i++) {
        await orchards.addLine(orchard.id, const InsertAtEnd());
      }
      final all = await codes();
      expect(all.take(3), ['A', 'B', 'C']);
      expect(all.skip(25), ['Z', 'AA', 'AB']);
    });

    test('inserting a line shifts the following codes, trees follow', () async {
      final a = await orchards.addLine(orchard.id, const InsertAtEnd());
      final b = await orchards.addLine(orchard.id, const InsertAtEnd());
      final c = await orchards.addLine(orchard.id, const InsertAtEnd());
      final treeOfB = await trees.createTree(
        b.id,
        const InsertAtEnd(),
        const TreeInput(name: 'Pommier'),
      );

      final inserted = await orchards.addLine(orchard.id, InsertBefore(b.id));

      expect(inserted.code, 'B');
      final lines = await orchards.getLines(orchard.id);
      expect(
        {for (final l in lines) l.id: l.code},
        {a.id: 'A', inserted.id: 'B', b.id: 'C', c.id: 'D'},
      );
      // The tree stays on its line, which is now "C".
      final detail = await trees.watchTree(treeOfB.id).first;
      expect(detail!.label, 'C-1');
      final movedLine = lines.firstWhere((l) => l.id == b.id);
      expect(movedLine.syncStatus, SyncStatus.pendingCreate);
    });

    test('trees: end numbering, insertion shift and delete renumber', () async {
      final line = await orchards.addLine(orchard.id, const InsertAtEnd());
      Future<Tree> add(
        String name, [
        InsertPosition at = const InsertAtEnd(),
      ]) => trees.createTree(line.id, at, TreeInput(name: name));

      final t1 = await add('un');
      final t2 = await add('deux');
      final t3 = await add('trois');
      expect([t1.position, t2.position, t3.position], [1, 2, 3]);

      final inserted = await add('nouveau', InsertBefore(t2.id));
      expect(inserted.position, 2);
      Future<Map<String, int>> positions() async => {
        for (final t in await trees.getTrees(line.id)) t.name: t.position,
      };
      expect(await positions(), {'un': 1, 'nouveau': 2, 'deux': 3, 'trois': 4});

      await trees.deleteTree(inserted.id);
      expect(await positions(), {'un': 1, 'deux': 2, 'trois': 3});
    });

    test('tree detail, comments and orchards using a fruit', () async {
      final fruit = await fruits.createFruit(
        user.id,
        const FruitInput(
          name: 'Golden',
          type: 'Pomme',
          flowering: MonthRange(4, 5),
          harvest: MonthRange(9, 9),
        ),
      );
      final other = await orchards.createOrchard(
        user.id,
        const OrchardInput(name: 'Autre', place: 'Nantes'),
      );
      final lineA = await orchards.addLine(orchard.id, const InsertAtEnd());
      final lineB = await orchards.addLine(orchard.id, const InsertAtEnd());
      final lineOther = await orchards.addLine(other.id, const InsertAtEnd());
      final tree = await trees.createTree(
        lineA.id,
        const InsertAtEnd(),
        TreeInput(name: 'Pommier 1', fruitId: fruit.id),
      );
      // Same fruit twice in the same orchard: listed once.
      await trees.createTree(
        lineB.id,
        const InsertAtEnd(),
        TreeInput(name: 'Pommier 2', fruitId: fruit.id),
      );
      await trees.createTree(
        lineOther.id,
        const InsertAtEnd(),
        TreeInput(name: 'Pommier 3', fruitId: fruit.id),
      );

      final using = await fruits.watchOrchardsUsing(fruit.id).first;
      expect([for (final o in using) o.name], ['Autre', 'Verger']);

      final detail = await trees.watchTree(tree.id).first;
      expect(detail!.fruit?.name, 'Golden');
      expect(detail.orchard.id, orchard.id);
      expect(detail.label, 'A-1');

      await trees.addComment(tree.id, 'Taille faite');
      expect(
        () => trees.addComment(tree.id, '   '),
        throwsA(isA<ValidationException>()),
      );
      expect(
        (await trees.watchComments(tree.id).first).single.content,
        'Taille faite',
      );

      await trees.updateTree(
        tree.id,
        TreeInput(name: 'Pommier renommé', fruitId: fruit.id),
      );
      expect((await trees.getTree(tree.id)).name, 'Pommier renommé');

      // Deleting the other orchard removes it from the fruit's orchards.
      await orchards.deleteOrchard(other.id);
      expect(
        [
          for (final o in await fruits.watchOrchardsUsing(fruit.id).first)
            o.name,
        ],
        ['Verger'],
      );
    });

    test('change password', () async {
      await expectLater(
        auth.changePassword(user.id, 'mauvais', 'nouveaumdp'),
        throwsA(isA<ValidationException>()),
      );
      await auth.changePassword(user.id, 'motdepasse', 'nouveaumdp');
      await expectLater(
        auth.login('alice', 'motdepasse'),
        throwsA(isA<InvalidCredentialsException>()),
      );
      expect((await auth.login('alice', 'nouveaumdp')).id, user.id);
    });
  });

  test('migration v1 -> v3: fruit dates become month periods', () async {
    final dir = await Directory.systemTemp.createTemp('verger_migration');
    final file = File('${dir.path}/db.sqlite');
    addTearDown(() => dir.delete(recursive: true));

    // Build a v1 database: current schema, then the v1 shape of fruits/notes.
    final setup = AppDatabase(NativeDatabase(file));
    final user = await setup.usersDao.insertUser(
      UsersCompanion.insert(
        username: 'bob',
        email: 'bob@mail.com',
        authProvider: AuthProvider.password,
      ),
    );
    await setup.customStatement('DROP TABLE fruits');
    await setup.customStatement(
      'CREATE TABLE fruits ('
      'id TEXT NOT NULL PRIMARY KEY, '
      'created_at INTEGER NOT NULL, '
      'updated_at INTEGER NOT NULL, '
      'deleted_at INTEGER NULL, '
      'sync_status INTEGER NOT NULL DEFAULT 0, '
      'user_id TEXT NOT NULL REFERENCES users (id), '
      'name TEXT NOT NULL, '
      'planting_date INTEGER NULL, '
      'harvest_date INTEGER NULL, '
      'description TEXT NULL, '
      'illustration_path TEXT NULL)',
    );
    int seconds(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
    final now = seconds(DateTime.now());
    await setup.customStatement(
      'INSERT INTO fruits (id, created_at, updated_at, user_id, name, '
      'planting_date, harvest_date) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        'f1',
        now,
        now,
        user.id,
        'Cerise',
        seconds(DateTime(2024, 3, 1)), // local midnight: still March
        seconds(DateTime(2024, 6, 30)),
      ],
    );
    await setup.notesDao.insertNote(
      NotesCompanion.insert(
        userId: user.id,
        date: DateTime(2024),
        title: 'Ancienne note',
        content: 'Texte',
      ),
    );
    await setup.customStatement('ALTER TABLE notes DROP COLUMN body');
    await setup.customStatement('PRAGMA user_version = 1');
    await setup.close();

    final migrated = AppDatabase(NativeDatabase(file));
    addTearDown(migrated.close);
    final fruit = (await migrated.select(migrated.fruits).get()).single;
    expect(fruit.name, 'Cerise');
    expect(fruit.type, isNull);
    expect(fruit.flowering, const MonthRange(3, 3));
    expect(fruit.harvest, const MonthRange(6, 6));
    final note = (await migrated.select(migrated.notes).get()).single;
    expect(note.title, 'Ancienne note');
    expect(note.body, isNull);
  });
}
