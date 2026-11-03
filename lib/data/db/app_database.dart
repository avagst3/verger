import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;
import 'package:uuid/uuid.dart';
import 'package:verger/data/db/daos/fruits_dao.dart';
import 'package:verger/data/db/daos/notes_dao.dart';
import 'package:verger/data/db/daos/orchards_dao.dart';
import 'package:verger/data/db/daos/users_dao.dart';
import 'package:verger/data/db/tables/fruits.dart';
import 'package:verger/data/db/tables/notes.dart';
import 'package:verger/data/db/tables/orchards.dart';
import 'package:verger/data/db/tables/sync_columns.dart';
import 'package:verger/data/db/tables/users.dart';

export 'package:verger/data/db/tables/sync_columns.dart' show SyncStatus;
export 'package:verger/data/db/tables/users.dart' show AuthProvider;

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Users, Orchards, Lines, Trees, Comments, Fruits, Notes],
  daos: [UsersDao, OrchardsDao, FruitsDao, NotesDao],
)
class AppDatabase extends _$AppDatabase {
  /// Pass an [executor] (e.g. `NativeDatabase.memory()`) in tests.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // v2: fruits get a type, and planting date becomes flowering date.
        // Raw SQL: these Dart columns were replaced again in v3.
        await customStatement('ALTER TABLE fruits ADD COLUMN type TEXT');
        await customStatement(
          'ALTER TABLE fruits RENAME COLUMN planting_date TO flowering_date',
        );
      }
      if (from < 3) {
        // v3: fruit dates become month periods (a date gives "May – May").
        await m.alterTable(
          TableMigration(
            fruits,
            columnTransformer: {
              fruits.floweringFrom: _monthOf('flowering_date'),
              fruits.floweringTo: _monthOf('flowering_date'),
              fruits.harvestFrom: _monthOf('harvest_date'),
              fruits.harvestTo: _monthOf('harvest_date'),
            },
            newColumns: [
              fruits.floweringFrom,
              fruits.floweringTo,
              fruits.harvestFrom,
              fruits.harvestTo,
            ],
          ),
        );
        // v3: notes get a rich text body.
        await m.alterTable(TableMigration(notes, newColumns: [notes.body]));
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Local month (1-12) of a drift DateTime column stored as unix seconds.
Expression<int> _monthOf(String column) => CustomExpression<int>(
  "CAST(strftime('%m', $column, 'unixepoch', 'localtime') AS INTEGER)",
);

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // sqlite3 3.x bundles the native library through its build hook.
    // Android/iOS restrict the default temp dir sqlite would use.
    sqlite3.tempDirectory = (await getTemporaryDirectory()).path;

    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'verger.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
