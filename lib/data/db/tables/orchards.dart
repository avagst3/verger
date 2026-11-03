import 'package:drift/drift.dart';
import 'package:verger/data/db/tables/fruits.dart';
import 'package:verger/data/db/tables/sync_columns.dart';
import 'package:verger/data/db/tables/users.dart';

@DataClassName('Orchard')
class Orchards extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get place => text()();
  TextColumn get description => text().nullable()();
  TextColumn get illustrationPath => text().nullable()();
  TextColumn get mapPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A row of trees inside an orchard, identified by a letter code (A, B, AA…).
@DataClassName('Line')
class Lines extends Table with SyncColumns {
  TextColumn get orchardId =>
      text().references(Orchards, #id, onDelete: KeyAction.cascade)();
  TextColumn get code => text().withLength(min: 1, max: 8)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {orchardId, code},
  ];
}

@DataClassName('Tree')
class Trees extends Table with SyncColumns {
  TextColumn get lineId =>
      text().references(Lines, #id, onDelete: KeyAction.cascade)();
  TextColumn get fruitId => text().nullable().references(Fruits, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get plantedAt => dateTime().nullable()();

  /// Position of the tree within its line (1-based).
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Comment')
class Comments extends Table with SyncColumns {
  TextColumn get treeId =>
      text().references(Trees, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();

  /// Comment body (`text` in SQL; `text` is reserved by drift's builder API).
  TextColumn get content => text().named('text')();

  @override
  Set<Column> get primaryKey => {id};
}
