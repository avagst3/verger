import 'dart:io';

import 'package:verger/data/models/dao/comment_dao.dart';
import 'package:verger/data/models/dao/orchard_dao.dart';
import 'package:verger/data/models/dao/fruits_dao.dart';
import 'package:verger/data/models/dao/trees_dao.dart';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:verger/data/models/entities/comment.dart';
import 'package:verger/data/models/entities/fruits.dart';
import 'package:verger/data/models/entities/orchard.dart';
import 'package:verger/data/models/entities/trees.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'db_service.g.dart';

@DriftDatabase(
  tables: [Orchard, Fruits, Trees, Comment],
  daos: [OrchardDao, FruitsDao, TreesDao, CommentDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
