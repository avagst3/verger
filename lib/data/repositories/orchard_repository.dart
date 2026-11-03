import 'package:drift/drift.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/db/daos/orchards_dao.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/sync/image_files.dart';
import 'package:verger/data/sync/sync_store.dart';

export 'package:verger/data/db/daos/orchards_dao.dart'
    show OrchardSummary, LineWithTrees;

class OrchardRepository {
  final AppDatabase _db;

  final SyncStore? _syncStore;

  OrchardRepository(this._db, {SyncStore? syncStore}) : _syncStore = syncStore;

  Stream<List<OrchardSummary>> watchOrchards(String userId) =>
      _db.orchardsDao.watchSummariesByUser(userId);

  Stream<Orchard?> watchOrchard(String id) => _db.orchardsDao.watchOrchard(id);

  Future<Orchard> getOrchard(String id) async {
    final orchard = await _db.orchardsDao.findOrchard(id);
    if (orchard == null) throw const NotFoundException('Verger introuvable');
    return orchard;
  }

  Future<Orchard> createOrchard(String userId, OrchardInput input) {
    input.validate();
    return _db.orchardsDao.insertOrchard(
      OrchardsCompanion.insert(
        userId: userId,
        name: input.name.trim(),
        place: input.place.trim(),
        description: Value(_nullIfBlank(input.description)),
        illustrationPath: Value(input.illustrationPath),
        mapPath: Value(input.mapPath),
      ),
    );
  }

  Future<void> updateOrchard(String id, OrchardInput input) async {
    input.validate();
    final before = await _db.orchardsDao.findOrchard(id);
    await _forgetImages(
      [before?.illustrationPath, before?.mapPath],
      [input.illustrationPath, input.mapPath],
    );
    return _db.orchardsDao.updateOrchard(
      id,
      OrchardsCompanion(
        name: Value(input.name.trim()),
        place: Value(input.place.trim()),
        description: Value(_nullIfBlank(input.description)),
        illustrationPath: Value(input.illustrationPath),
        mapPath: Value(input.mapPath),
      ),
    );
  }

  Future<void> deleteOrchard(String id) async {
    final before = await _db.orchardsDao.findOrchard(id);
    await _forgetImages([before?.illustrationPath, before?.mapPath], const []);
    await _db.orchardsDao.softDeleteOrchard(id);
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

  // --- Lines ---

  Stream<List<LineWithTrees>> watchLines(String orchardId) =>
      _db.orchardsDao.watchLinesWithTrees(orchardId);

  Future<List<Line>> getLines(String orchardId) =>
      _db.orchardsDao.getLines(orchardId);

  /// See [OrchardsDao.insertLineAt] for how codes are shifted.
  Future<Line> addLine(String orchardId, InsertPosition at) =>
      _db.orchardsDao.insertLineAt(orchardId, at);
}

String? _nullIfBlank(String? value) =>
    (value == null || value.trim().isEmpty) ? null : value.trim();
