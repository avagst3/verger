import 'package:drift/drift.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/utils.dart';

class FruitsRepository {
  final AppDatabase _db;

  FruitsRepository(this._db);

  Future<List<Fruit>> getAllFruits() {
    return _db.fruitsDao.getAllFruits();
  }

  Stream<List<Fruit>> watchFruit() => _db.fruitsDao.watchFruit();

  Stream<Fruit> watchFruitById(int id) => _db.fruitsDao.watchFruitById(id);

  Future<void> deleteFruits(Fruit fruit) async {
    await _db.fruitsDao.deleteFruits(fruit.id);
  }

  Future<int> addFruit(
    String name,
    String description,
    String timeRipe,
    String timePlant,
    String type,
    String? illustrationImage,
  ) async {
    String? illustration;
    if (illustrationImage != null && illustrationImage.isNotEmpty) {
      illustration = await saveLocalImage(illustrationImage);
    }
    return _db.fruitsDao.createFruits(
      FruitsCompanion.insert(
        name: name,
        description: description,
        timeRipe: timeRipe,
        timePlant: timePlant,
        type: type,
        illustrationPath: Value(illustration),
      ),
    );
  }

  Future<void> updateFruit(
    Fruit currentFruit,
    String? newName,
    String? newDescription,
    String? newTimeRipe,
    String? newTimePlant,
    String? newIllustrationImage,
    String? newType,
  ) async {
    String? finalImagePath =
        newIllustrationImage ?? currentFruit.illustrationPath;
    if (newIllustrationImage != null && newIllustrationImage.isNotEmpty) {
      finalImagePath = await saveLocalImage(newIllustrationImage);
    }

    final updatedFruit = currentFruit.copyWith(
      name: newName ?? currentFruit.name,
      description: newDescription ?? currentFruit.description,
      timePlant: newTimePlant ?? currentFruit.timePlant,
      timeRipe: newTimeRipe ?? currentFruit.timeRipe,
      illustrationPath: Value(finalImagePath),
      type: newType ?? currentFruit.type,
    );
    await _db.fruitsDao.updateFruit(updatedFruit);
  }
}
