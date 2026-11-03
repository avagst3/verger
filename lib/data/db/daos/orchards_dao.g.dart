// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orchards_dao.dart';

// ignore_for_file: type=lint
mixin _$OrchardsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $OrchardsTable get orchards => attachedDatabase.orchards;
  $LinesTable get lines => attachedDatabase.lines;
  $FruitsTable get fruits => attachedDatabase.fruits;
  $TreesTable get trees => attachedDatabase.trees;
  $CommentsTable get comments => attachedDatabase.comments;
  OrchardsDaoManager get managers => OrchardsDaoManager(this);
}

class OrchardsDaoManager {
  final _$OrchardsDaoMixin _db;
  OrchardsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$OrchardsTableTableManager get orchards =>
      $$OrchardsTableTableManager(_db.attachedDatabase, _db.orchards);
  $$LinesTableTableManager get lines =>
      $$LinesTableTableManager(_db.attachedDatabase, _db.lines);
  $$FruitsTableTableManager get fruits =>
      $$FruitsTableTableManager(_db.attachedDatabase, _db.fruits);
  $$TreesTableTableManager get trees =>
      $$TreesTableTableManager(_db.attachedDatabase, _db.trees);
  $$CommentsTableTableManager get comments =>
      $$CommentsTableTableManager(_db.attachedDatabase, _db.comments);
}
