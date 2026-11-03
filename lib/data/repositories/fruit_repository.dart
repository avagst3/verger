import 'package:drift/drift.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/sync/image_files.dart';
import 'package:verger/data/sync/sync_store.dart';

class FruitRepository {
  final AppDatabase _db;

  final SyncStore? _syncStore;

  FruitRepository(this._db, {SyncStore? syncStore}) : _syncStore = syncStore;

  Stream<List<Fruit>> watchFruits(String userId) =>
      _db.fruitsDao.watchByUser(userId);

  Stream<Fruit?> watchFruit(String id) => _db.fruitsDao.watchById(id);

  /// Orchards containing at least one tree of this fruit (no duplicates).
  Stream<List<Orchard>> watchOrchardsUsing(String fruitId) =>
      _db.fruitsDao.watchOrchardsUsing(fruitId);

  Future<Fruit> getFruit(String id) async {
    final fruit = await _db.fruitsDao.findById(id);
    if (fruit == null) throw const NotFoundException('Fruit introuvable');
    return fruit;
  }

  Future<Fruit> createFruit(String userId, FruitInput input) {
    input.validate();
    return _db.fruitsDao.insertFruit(
      FruitsCompanion.insert(
        userId: userId,
        name: input.name.trim(),
        type: Value(input.type),
        floweringFrom: Value(input.flowering?.from),
        floweringTo: Value(input.flowering?.to),
        harvestFrom: Value(input.harvest?.from),
        harvestTo: Value(input.harvest?.to),
        description: Value(_nullIfBlank(input.description)),
        illustrationPath: Value(input.illustrationPath),
      ),
    );
  }

  Future<void> updateFruit(String id, FruitInput input) async {
    input.validate();
    final before = await _db.fruitsDao.findById(id);
    await _forgetImages([before?.illustrationPath], [input.illustrationPath]);
    return _db.fruitsDao.updateFruit(
      id,
      FruitsCompanion(
        name: Value(input.name.trim()),
        type: Value(input.type),
        floweringFrom: Value(input.flowering?.from),
        floweringTo: Value(input.flowering?.to),
        harvestFrom: Value(input.harvest?.from),
        harvestTo: Value(input.harvest?.to),
        description: Value(_nullIfBlank(input.description)),
        illustrationPath: Value(input.illustrationPath),
      ),
    );
  }

  Future<void> deleteFruit(String id) async {
    final before = await _db.fruitsDao.findById(id);
    await _forgetImages([before?.illustrationPath], const []);
    await _db.fruitsDao.softDelete(id);
  }

  /// Queues server deletion of the pictures [before] used and [after] no
  /// longer uses (README "Images", step 5).
  Future<void> _forgetImages(List<String?> before, List<String?> after) async {
    final store = _syncStore;
    if (store == null) return;
    final kept = {for (final p in after) ImageFiles.idOf(p)};
    for (final path in before) {
      final id = ImageFiles.idOf(path);
      if (id != null && !kept.contains(id)) await store.addImageDeletion(id);
    }
  }
}

String? _nullIfBlank(String? value) =>
    (value == null || value.trim().isEmpty) ? null : value.trim();
