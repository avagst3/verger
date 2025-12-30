import 'package:drift/drift.dart';

class Fruits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().named("fruits")();
  TextColumn get description => text().named("description")();
  TextColumn get timeRipe => text().named("ripe")();
  TextColumn get timePlant => text().named("plant")();
  TextColumn get type => text().named("type")();
  TextColumn get illustrationPath => text().nullable().named("illustration")();
}
