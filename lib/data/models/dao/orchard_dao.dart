import 'package:drift/drift.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/models/entities/fruits.dart';
import 'package:verger/data/models/entities/orchard.dart';
import 'package:verger/data/models/entities/trees.dart';

part 'orchard_dao.g.dart';

@DriftAccessor(tables: [Orchard, Fruits, Trees])
class OrchardDao extends DatabaseAccessor<AppDatabase> with _$OrchardDaoMixin {
  OrchardDao(super.db);

  Future<List<OrchardData>> getAllOrchards() => select(orchard).get();

  Stream<List<OrchardData>> watchOrchards() => select(orchard).watch();

  Stream<OrchardData> watchOrchardById(int id) {
    return (select(orchard)..where((t) => t.id.equals(id))).watchSingle();
  }

  Future<int> createOrchard(OrchardCompanion entry) =>
      into(orchard).insert(entry);

  Future<void> deleteOrchard(int id) {
    return (delete(orchard)..where((t) => t.id.equals(id))).go();
  }

  Future<bool> updateOrchard(OrchardData entry) {
    return update(orchard).replace(entry);
  }
}
