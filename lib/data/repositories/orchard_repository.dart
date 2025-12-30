import 'package:drift/drift.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/utils.dart';

class OrchardRepository {
  final AppDatabase _db;

  OrchardRepository(this._db);

  Future<List<OrchardData>> getAllOrchards() async {
    return _db.orchardDao.getAllOrchards();
  }

  Future<void> addOrchard(
    String name,
    String location,
    String? illustrationImage,
    String? mapImage,
  ) async {
    String? illustration;
    String? map;

    if (illustrationImage != null && illustrationImage.isNotEmpty) {
      illustration = await saveLocalImage(illustrationImage);
    }

    if (mapImage != null && mapImage.isNotEmpty) {
      map = await saveLocalImage(mapImage);
    }

    await _db.orchardDao.createOrchard(
      OrchardCompanion.insert(
        name: name,
        location: location,
        illustrationPath: Value(illustration),
        mapPath: Value(map),
      ),
    );
  }

  Stream<List<OrchardData>> watchOrchards() => _db.orchardDao.watchOrchards();

  Stream<OrchardData> watchOrchardsById(int id) =>
      _db.orchardDao.watchOrchardById(id);

  Future<void> updateOrchard({
    required OrchardData currentOrchard,
    String? newName,
    String? newLocation,
    String? newIllustrationImage,
    String? newMapImage,
  }) async {
    String? finalImagePath =
        newIllustrationImage ?? currentOrchard.illustrationPath;
    String? finalMapPath = newMapImage ?? currentOrchard.mapPath;

    if (newIllustrationImage != null && newIllustrationImage.isNotEmpty) {
      finalImagePath = await saveLocalImage(newIllustrationImage);
    }

    if (newMapImage != null && newMapImage.isNotEmpty) {
      finalMapPath = await saveLocalImage(newMapImage);
    }

    final updatedOrchard = currentOrchard.copyWith(
      name: newName ?? currentOrchard.name,
      location: newLocation ?? currentOrchard.location,
      illustrationPath: Value(finalImagePath),
      mapPath: Value(finalMapPath),
    );

    await _db.orchardDao.updateOrchard(updatedOrchard);
  }

  Future<void> deleteOrchard(OrchardData data) {
    return _db.orchardDao.deleteOrchard(data.id);
  }
}
