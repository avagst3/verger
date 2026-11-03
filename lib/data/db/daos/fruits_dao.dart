import 'package:drift/drift.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/db/tables/fruits.dart';
import 'package:verger/data/db/tables/orchards.dart';
import 'package:verger/data/db/tables/sync_columns.dart';

part 'fruits_dao.g.dart';

@DriftAccessor(tables: [Fruits, Orchards, Lines, Trees])
class FruitsDao extends DatabaseAccessor<AppDatabase> with _$FruitsDaoMixin {
  FruitsDao(super.attachedDatabase);

  Stream<List<Fruit>> watchByUser(String userId) =>
      (select(fruits)
            ..where((f) => f.userId.equals(userId) & f.deletedAt.isNull())
            ..orderBy([(f) => OrderingTerm.asc(f.name.lower())]))
          .watch();

  Future<Fruit?> findById(String id) => (select(
    fruits,
  )..where((f) => f.id.equals(id) & f.deletedAt.isNull())).getSingleOrNull();

  Stream<Fruit?> watchById(String id) => (select(
    fruits,
  )..where((f) => f.id.equals(id) & f.deletedAt.isNull())).watchSingleOrNull();

  /// Orchards with at least one alive tree of this fruit, each listed once.
  Stream<List<Orchard>> watchOrchardsUsing(String fruitId) {
    final query =
        selectOnly(orchards, distinct: true).join([
            innerJoin(lines, lines.orchardId.equalsExp(orchards.id)),
            innerJoin(trees, trees.lineId.equalsExp(lines.id)),
          ])
          ..addColumns([orchards.id])
          ..where(
            trees.fruitId.equals(fruitId) &
                trees.deletedAt.isNull() &
                lines.deletedAt.isNull() &
                orchards.deletedAt.isNull(),
          );
    return query.watch().asyncMap((rows) {
      final ids = [for (final row in rows) row.read(orchards.id)!];
      return (select(orchards)
            ..where((o) => o.id.isIn(ids))
            ..orderBy([(o) => OrderingTerm.asc(o.name.lower())]))
          .get();
    });
  }

  Future<Fruit> insertFruit(FruitsCompanion fruit) =>
      into(fruits).insertReturning(fruit);

  Future<void> updateFruit(String id, FruitsCompanion changes) =>
      transaction(() async {
        final current = await (select(
          fruits,
        )..where((f) => f.id.equals(id))).getSingle();
        await (update(fruits)..where((f) => f.id.equals(id))).write(
          changes.copyWith(
            updatedAt: Value(DateTime.now()),
            syncStatus: Value(nextStatusOnUpdate(current.syncStatus)),
          ),
        );
      });

  Future<void> softDelete(String id) {
    final now = DateTime.now();
    return (update(fruits)..where((f) => f.id.equals(id))).write(
      FruitsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pendingDelete),
      ),
    );
  }
}
