import 'package:drift/drift.dart';
import 'package:verger/data/db/tables/sync_columns.dart';
import 'package:verger/data/db/tables/users.dart';

@DataClassName('Fruit')
class Fruits extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get name => text().withLength(min: 1, max: 64)();

  /// One of `kFruitTypes` (e.g. "Pomme").
  TextColumn get type => text().nullable()();

  /// Approximate flowering period, months 1-12 (see `MonthRange`).
  /// Replaces the `flowering_date` column of schema v2.
  IntColumn get floweringFrom => integer().nullable()();
  IntColumn get floweringTo => integer().nullable()();

  /// Approximate harvest period, months 1-12.
  /// Replaces the `harvest_date` column of schema v2.
  IntColumn get harvestFrom => integer().nullable()();
  IntColumn get harvestTo => integer().nullable()();

  TextColumn get description => text().nullable()();
  TextColumn get illustrationPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
