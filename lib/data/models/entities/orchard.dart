import 'package:drift/drift.dart';

class Orchard extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().named("name")();
  TextColumn get location => text().named("location")();
  TextColumn get illustrationPath => text().nullable().named("illustration")();
  TextColumn get mapPath => text().nullable().named("map")();
}
