// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fruits_dao.dart';

// ignore_for_file: type=lint
mixin _$FruitsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $FruitsTable get fruits => attachedDatabase.fruits;
  $OrchardsTable get orchards => attachedDatabase.orchards;
  $LinesTable get lines => attachedDatabase.lines;
  $TreesTable get trees => attachedDatabase.trees;
  FruitsDaoManager get managers => FruitsDaoManager(this);
}

class FruitsDaoManager {
  final _$FruitsDaoMixin _db;
  FruitsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$FruitsTableTableManager get fruits =>
      $$FruitsTableTableManager(_db.attachedDatabase, _db.fruits);
  $$OrchardsTableTableManager get orchards =>
      $$OrchardsTableTableManager(_db.attachedDatabase, _db.orchards);
  $$LinesTableTableManager get lines =>
      $$LinesTableTableManager(_db.attachedDatabase, _db.lines);
  $$TreesTableTableManager get trees =>
      $$TreesTableTableManager(_db.attachedDatabase, _db.trees);
}
