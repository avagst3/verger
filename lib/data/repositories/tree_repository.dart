import 'package:drift/drift.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/db/daos/orchards_dao.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/inputs.dart';

export 'package:verger/data/db/daos/orchards_dao.dart' show TreeDetail;

class TreeRepository {
  final AppDatabase _db;

  TreeRepository(this._db);

  OrchardsDao get _dao => _db.orchardsDao;

  Stream<TreeDetail?> watchTree(String id) => _dao.watchTreeDetail(id);

  Future<Tree> getTree(String id) async {
    final tree = await _dao.findTree(id);
    if (tree == null) throw const NotFoundException('Arbre introuvable');
    return tree;
  }

  Future<List<Tree>> getTrees(String lineId) => _dao.getTrees(lineId);

  /// See [OrchardsDao.insertTreeAt] for how numbers are shifted.
  Future<Tree> createTree(String lineId, InsertPosition at, TreeInput input) {
    input.validate();
    return _dao.insertTreeAt(
      lineId,
      at,
      TreesCompanion.insert(
        lineId: lineId,
        name: input.name.trim(),
        position: 0, // replaced by insertTreeAt
        fruitId: Value(input.fruitId),
        description: Value(_nullIfBlank(input.description)),
        plantedAt: Value(input.plantedAt),
      ),
    );
  }

  Future<void> updateTree(String id, TreeInput input) {
    input.validate();
    return _dao.updateTree(
      id,
      TreesCompanion(
        name: Value(input.name.trim()),
        fruitId: Value(input.fruitId),
        description: Value(_nullIfBlank(input.description)),
        plantedAt: Value(input.plantedAt),
      ),
    );
  }

  Future<void> deleteTree(String id) => _dao.softDeleteTree(id);

  // --- Comments ---

  Stream<List<Comment>> watchComments(String treeId) =>
      _dao.watchComments(treeId);

  Future<Comment> addComment(String treeId, String text, {DateTime? date}) {
    if (text.trim().isEmpty) {
      throw const ValidationException('Le commentaire est vide');
    }
    return _dao.insertComment(
      CommentsCompanion.insert(
        treeId: treeId,
        date: date ?? DateTime.now(),
        content: text.trim(),
      ),
    );
  }
}

String? _nullIfBlank(String? value) =>
    (value == null || value.trim().isEmpty) ? null : value.trim();
