import 'package:drift/drift.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/models/entities/fruits.dart';
import 'package:verger/data/models/entities/orchard.dart';
import 'package:verger/data/models/entities/trees.dart';

part 'fruits_dao.g.dart';

@DriftAccessor(tables: [Orchard, Trees, Fruits])
class FruitsDao extends DatabaseAccessor<AppDatabase> with _$FruitsDaoMixin {
  FruitsDao(super.db);

  Future<int> createFruits(FruitsCompanion entry) => into(fruits).insert(entry);

  Stream<List<Fruit>> watchFruit() => select(fruits).watch();

  Stream<Fruit> watchFruitById(int id) {
    return (select(fruits)..where((t) => t.id.equals(id))).watchSingle();
  }

  Future<List<Fruit>> getAllFruits() => select(fruits).get();

  Future<void> deleteFruits(int id) {
    return (delete(fruits)..where((t) => t.id.equals(id))).go();
  }

  Future<bool> updateFruit(Fruit fruit) {
    return update(fruits).replace(fruit);
  }
}
