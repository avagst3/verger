import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sq;
import 'package:verger/core/image_storage.dart';
import 'package:verger/core/month_range.dart';
import 'package:verger/core/password_hasher.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/migration/legacy_migration_service.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/session_store.dart';
import 'package:verger/data/repositories/tree_repository.dart';
import 'package:verger/data/sync/image_files.dart';
import 'package:verger/state/auth/auth_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/widgets/app.dart';
import 'package:verger/ui/widgets/cards/orchard_card.dart';

import '../support/fake_verger_server.dart';
import '../support/test_device.dart';

/// Builds a v1 SQLite database matching `master` branch schema.
File createLegacyDb(
  Directory docsDir, {
  required void Function(sq.Database db) seed,
}) {
  final file = File(p.join(docsDir.path, 'db.sqlite'));
  final db = sq.sqlite3.open(file.path);
  try {
    db.execute('''
      CREATE TABLE orchard (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        illustration TEXT NULL,
        map TEXT NULL
      );
      CREATE TABLE fruits (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        fruits TEXT NOT NULL,
        description TEXT NOT NULL,
        ripe TEXT NOT NULL,
        plant TEXT NOT NULL,
        type TEXT NOT NULL,
        illustration TEXT NULL
      );
      CREATE TABLE trees (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        orchard_id INTEGER NOT NULL REFERENCES orchard (id) ON DELETE CASCADE,
        fruit_id INTEGER NOT NULL REFERENCES fruits (id),
        name TEXT NOT NULL,
        row TEXT NOT NULL,
        "column" TEXT NOT NULL,
        date INTEGER NOT NULL
      );
      CREATE TABLE comment (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        tree_id INTEGER NOT NULL REFERENCES trees (id) ON DELETE CASCADE,
        data TEXT NOT NULL
      );
    ''');
    seed(db);
  } finally {
    db.close();
  }
  return file;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('LegacyMigrationService helpers', () {
    test('maps v1 fruit types to v2 kFruitTypes', () {
      expect(LegacyMigrationService.mapLegacyFruitType('Pommier'), ('Pomme', null));
      expect(
        LegacyMigrationService.mapLegacyFruitType('Plaqueminier'),
        ('Kaki', null),
      );
      expect(LegacyMigrationService.mapLegacyFruitType('Vigne'), ('Raisin', null));
      expect(
        LegacyMigrationService.mapLegacyFruitType('Sans variété'),
        (null, null),
      );
      expect(
        LegacyMigrationService.mapLegacyFruitType('Feijoa'),
        ('Autre', 'Ancienne variété : Feijoa'),
      );
    });

    test('parses French month ranges and single months', () {
      expect(
        LegacyMigrationService.parseMonthRange('Avril - Mai'),
        const MonthRange(4, 5),
      );
      expect(
        LegacyMigrationService.parseMonthRange('février / mars'),
        const MonthRange(2, 3),
      );
      expect(
        LegacyMigrationService.parseMonthRange('Septembre'),
        const MonthRange(9, 9),
      );
      expect(
        LegacyMigrationService.parseMonthRange('nov. à janv.'),
        const MonthRange(11, 1),
      );
      expect(
        LegacyMigrationService.parseMonthRange('9 - 10'),
        const MonthRange(9, 10),
      );
      expect(LegacyMigrationService.parseMonthRange('printemps'), isNull);
    });

    test('compares legacy row labels naturally', () {
      final rows = ['10', '2a', '2', '1'];
      rows.sort(LegacyMigrationService.compareLegacyRows);
      expect(rows, ['1', '2', '2a', '10']);
    });
  });

  group('LegacyMigrationService end-to-end', () {
    late Directory extDir;
    late Directory cacheImagesDir;

    setUp(() async {
      extDir = await Directory.systemTemp.createTemp('verger_ext');
      cacheImagesDir = await Directory.systemTemp.createTemp('verger_cache');
      addTearDown(() async {
        if (extDir.existsSync()) await extDir.delete(recursive: true);
        if (cacheImagesDir.existsSync()) {
          await cacheImagesDir.delete(recursive: true);
        }
      });
    });

    test(
      'detects, backs up to db.old, migrates v1 data + images, and syncs',
      () async {
        final server = FakeVergerServer();
        final phone = await TestDevice.create(server.client);
        final linked = phone.auth.serverLinked.first;
        final user = await phone.auth.register(
          const RegisterInput(
            username: 'alice',
            email: 'alice@mail.com',
            password: 'motdepasse',
          ),
        );
        await linked;

        final orchardImg = File(p.join(cacheImagesDir.path, 'orchard.png'))
          ..writeAsBytesSync([10, 20, 30]);
        final fruitImg = File(p.join(cacheImagesDir.path, 'fruit.jpg'))
          ..writeAsBytesSync([40, 50, 60]);

        createLegacyDb(
          phone.docs,
          seed: (db) {
            db.execute(
              'INSERT INTO fruits (fruits, description, ripe, plant, type, illustration) '
              'VALUES (?, ?, ?, ?, ?, ?)',
              [
                'Golden',
                'Croquante',
                'Septembre - Octobre',
                'Printemps tardif',
                'Pommier',
                fruitImg.path,
              ],
            );
            db.execute(
              'INSERT INTO fruits (fruits, description, ripe, plant, type, illustration) '
              'VALUES (?, ?, ?, ?, ?, ?)',
              ['Exotique', '', 'oct', 'mai', 'Feijoa', '/non/existent/img.png'],
            );
            db.execute(
              'INSERT INTO orchard (name, location, illustration, map) '
              'VALUES (?, ?, ?, ?)',
              ['Grand Verger', 'Lyon', orchardImg.path, null],
            );
            // Orchard 1: valid column 'A' (rows 10, 2, 2a) + non-letter column 'Rangée 1'.
            final planted = DateTime(2021, 3, 15).millisecondsSinceEpoch ~/ 1000;
            db.execute(
              'INSERT INTO trees (orchard_id, fruit_id, name, row, "column", date) '
              'VALUES (?, ?, ?, ?, ?, ?)',
              [1, 1, 'Pommier 10', '10', 'a', planted],
            );
            db.execute(
              'INSERT INTO trees (orchard_id, fruit_id, name, row, "column", date) '
              'VALUES (?, ?, ?, ?, ?, ?)',
              [1, 1, 'Pommier 2a', '2a', 'A', planted],
            );
            db.execute(
              'INSERT INTO trees (orchard_id, fruit_id, name, row, "column", date) '
              'VALUES (?, ?, ?, ?, ?, ?)',
              [1, 1, 'Pommier 2', '2', 'A', planted],
            );
            db.execute(
              'INSERT INTO trees (orchard_id, fruit_id, name, row, "column", date) '
              'VALUES (?, ?, ?, ?, ?, ?)',
              [1, 2, 'Feijoa Nord', '1', 'Rangée 1', planted],
            );
            db.execute(
              'INSERT INTO comment (tree_id, data) VALUES (?, ?)',
              [3, 'Taille effectuée'],
            );
          },
        );

        final service = LegacyMigrationService(
          phone.db,
          documentsDir: () async => phone.docs,
          externalBackupDir: () async => extDir,
        );

        final summary = await service.detectLegacyDatabase();
        expect(summary, isNotNull);
        expect(summary!.orchards, 1);
        expect(summary.fruits, 2);
        expect(summary.trees, 4);
        expect(summary.comments, 1);

        final report = await service.migrate(user.id);
        expect(report.orchards, 1);
        expect(report.fruits, 2);
        expect(report.lines, 2);
        expect(report.trees, 4);
        expect(report.comments, 1);
        expect(report.imagesCopied, 2);
        expect(report.imagesMissing, 1);

        // `db.sqlite` removed, `db.old` kept in both docs and external backup dir.
        expect(File(p.join(phone.docs.path, 'db.sqlite')).existsSync(), isFalse);
        expect(File(p.join(phone.docs.path, 'db.old')).existsSync(), isTrue);
        expect(File(p.join(extDir.path, 'db.old')).existsSync(), isTrue);
        expect(await service.detectLegacyDatabase(), isNull);

        // Verify migrated fruits.
        final fruits = await phone.fruits.watchFruits(user.id).first;
        final golden = fruits.firstWhere((f) => f.name == 'Golden');
        expect(golden.type, 'Pomme');
        expect(golden.harvestFrom, 9);
        expect(golden.harvestTo, 10);
        expect(golden.floweringFrom, isNull);
        expect(golden.description, contains('Floraison : Printemps tardif'));
        expect(ImageFiles.idOf(golden.illustrationPath), isNotNull);
        expect(
          File(golden.illustrationPath!).readAsBytesSync(),
          [40, 50, 60],
        );

        final exotique = fruits.firstWhere((f) => f.name == 'Exotique');
        expect(exotique.type, 'Autre');
        expect(exotique.description, contains('Ancienne variété : Feijoa'));
        expect(exotique.illustrationPath, isNull);

        // Verify migrated orchard, lines, trees, and comments.
        final orchards = await phone.orchards.watchOrchards(user.id).first;
        expect(orchards.single.orchard.name, 'Grand Verger');
        expect(orchards.single.treeCount, 4);
        expect(
          File(orchards.single.orchard.illustrationPath!).readAsBytesSync(),
          [10, 20, 30],
        );

        final lines = await phone.orchards
            .watchLines(orchards.single.orchard.id)
            .first;
        expect([for (final l in lines) l.line.code], ['A', 'B']);
        expect(
          [for (final t in lines[0].trees) '${t.position}:${t.name}'],
          ['1:Pommier 2', '2:Pommier 2a', '3:Pommier 10'],
        );
        expect(lines[0].trees[1].description, contains('Ancienne position : 2a'));
        expect(lines[1].trees.single.name, 'Feijoa Nord');
        expect(
          lines[1].trees.single.description,
          contains('Ancienne rangée : RANGÉE 1'),
        );

        final comments = await phone.trees
            .watchComments(lines[0].trees[0].id)
            .first;
        expect(comments.single.content, 'Taille effectuée');

        // Everything syncs to the server as pendingCreate.
        final syncReport = await phone.sync.sync(user.id);
        expect(syncReport.problems, isEmpty);
        expect(syncReport.pushed, 1 + 2 + 2 + 4 + 1); // orchard+fruits+lines+trees+comment
        expect(syncReport.imagesUploaded, 2);
      },
    );

    test('preserves db.old and db.sqlite if migration fails', () async {
      final phone = await TestDevice.create(null);
      final badFile = File(p.join(phone.docs.path, 'db.sqlite'))
        ..writeAsStringSync('not a valid sqlite file');

      final service = LegacyMigrationService(
        phone.db,
        documentsDir: () async => phone.docs,
        externalBackupDir: () async => extDir,
      );

      expect(await service.detectLegacyDatabase(), isNull);
      await expectLater(service.migrate('u1'), throwsA(anything));
      expect(File(p.join(phone.docs.path, 'db.old')).existsSync(), isTrue);
      expect(File(p.join(extDir.path, 'db.old')).existsSync(), isTrue);
      expect(badFile.existsSync(), isTrue);
    });
  });

  group('LegacyMigrationService UI prompt', () {
    setUpAll(() async {
      await initializeDateFormatting('fr_FR');
      for (final (family, file) in [
        ('Roboto mono', 'assets/fonts/Roboto_Mono/static/RobotoMono-Regular.ttf'),
        (
          'Rubik mono one',
          'assets/fonts/Rubik_Mono_One/RubikMonoOne-Regular.ttf',
        ),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(file))).load();
      }
    });

    testWidgets(
      'prompts to migrate after creating an account when db.sqlite exists',
      (tester) async {

      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final docs = Directory.systemTemp.createTempSync('verger_widget_mig');
      addTearDown(() => docs.deleteSync(recursive: true));

      createLegacyDb(
        docs,
        seed: (db) {
          db.execute(
            'INSERT INTO orchard (name, location) VALUES (?, ?)',
            ['Verger Hérité', 'Bordeaux'],
          );
        },
      );

      late AppDatabase db;
      await tester.runAsync(() async {
        db = AppDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        );
      });
      addTearDown(() => tester.runAsync(db.close));

      const hasher = PasswordHasher(iterations: 10);
      final authRepository = AuthRepository(
        db,
        MemorySessionStore(),
        hasher: hasher,
      );
      final authCubit = AuthCubit(authRepository);
      addTearDown(() => tester.runAsync(authCubit.close));
      await tester.runAsync(authCubit.restoreSession);

      final migrationService = LegacyMigrationService(
        db,
        documentsDir: () async => docs,
        externalBackupDir: () async => null,
      );

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider.value(value: db),
            RepositoryProvider.value(value: authRepository),
            RepositoryProvider(create: (_) => OrchardRepository(db)),
            RepositoryProvider(create: (_) => FruitRepository(db)),
            RepositoryProvider(create: (_) => NoteRepository(db)),
            RepositoryProvider(create: (_) => TreeRepository(db)),
            RepositoryProvider(create: (_) => ImageStorage()),
            RepositoryProvider.value(value: migrationService),
          ],
          child: BlocProvider.value(
            value: authCubit,
            child: MainApp(router: createRouter(authCubit)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> pumpFrames() async {
        try {
          await tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 2),
          );
        } on FlutterError catch (e) {
          if (!e.message.contains('pumpAndSettle timed out')) rethrow;
        }
      }

      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await pumpFrames();
        }
      }

      // Step 1: Create a new account on Welcome -> Register.
      await tester.tap(find.text('Créer un compte'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'jean@mail.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'jean',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'motdepasse',
      );
      await tester.enterText(
        find.byType(TextFormField).at(3),
        'motdepasse',
      );
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Créer mon compte'));
      await tester.tap(find.text('Créer mon compte'));
      await settle();

      // Step 2: HomeShell detects db.sqlite and asks whether to migrate.
      expect(find.text('Anciennes données détectées'), findsOneWidget);
      expect(find.text('Migrer'), findsOneWidget);

      await tester.tap(find.text('Migrer'));
      await tester.pump();
      await tester.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (File(p.join(docs.path, 'db.sqlite')).existsSync() &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await settle();

      // Step 3: Data is migrated, db.old exists, db.sqlite removed, orchard visible.
      expect(File(p.join(docs.path, 'db.old')).existsSync(), isTrue);
      expect(File(p.join(docs.path, 'db.sqlite')).existsSync(), isFalse);
      expect(
        find.descendant(
          of: find.byType(OrchardCard),
          matching: find.text('Verger Hérité'),
        ),
        findsOneWidget,
      );
      },
    );
  });
}
