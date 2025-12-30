import 'package:drift/drift.dart';
import 'package:verger/data/models/entities/fruits.dart';
import 'package:verger/data/models/entities/orchard.dart';

class Trees extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orchardId =>
      integer().references(Orchard, #id, onDelete: KeyAction.cascade)();
  IntColumn get fruitId => integer().references(Fruits, #id)();
  TextColumn get name => text().named("name")();
  TextColumn get row => text().named("row")();
  TextColumn get column => text().named("column")();
  DateTimeColumn get datePlant => dateTime().named("date")();
}
