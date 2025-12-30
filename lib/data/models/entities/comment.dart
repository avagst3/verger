import 'package:drift/drift.dart';
import 'package:verger/data/models/entities/trees.dart';

class Comment extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get treeId =>
      integer().references(Trees, #id, onDelete: KeyAction.cascade)();
  TextColumn get data => text().named("data")();
}
