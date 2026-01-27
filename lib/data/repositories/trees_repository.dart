import 'package:verger/data/db_service.dart';
import 'package:verger/data/models/converters/fruited_tree.dart';

class TreesRepository {
  final AppDatabase _db;
  TreesRepository(this._db);

  Future<void> deleteTrees(Tree tree) async {
    await _db.treesDao.deleteTrees(tree.id);
  }

  Future<int> getTreeNumbers(int orchardId) async {
    final treeList = await _db.treesDao.getTreesInOrchard(orchardId);
    return treeList.length;
  }

  Stream<Map<String, List<FruitedTree>>> watchTree(int orchardId) {
    return _db.treesDao.watchGroupedTrees(orchardId);
  }

  Stream<FruitedTree> watchFruitedTree(int treeId) {
    return _db.treesDao.watchFruitedTree(treeId);
  }

  Future<List<Tree>> getTreesForCalculation(int orchardId) {
    return _db.treesDao.getTreesInOrchard(orchardId);
  }

  Stream<List<CommentData>> watchTreeComment(int treeId) =>
      _db.commentDao.watchComment(treeId);

  Stream<List<Tree>> watchTreesFromFruit(int fruitId) =>
      _db.treesDao.watchTrees(fruitId);

  Stream<List<OrchardData>> watchOrchardFromFruit(int fruitId) =>
      _db.treesDao.getOrchardsWithFruit(fruitId);

  Future<void> addComment(int treeId, String data) async {
    await _db.commentDao.createComment(
      CommentCompanion.insert(treeId: treeId, data: data),
    );
  }

  Future<void> deleteComment(int id) => _db.commentDao.deleteComment(id);

  Future<void> addTree(
    String name,
    int orchardId,
    int fruitId,
    String row,
    String column,
    DateTime datePlant,
  ) async {
    await _db.treesDao.createTrees(
      TreesCompanion.insert(
        orchardId: orchardId,
        fruitId: fruitId,
        name: name,
        row: row,
        column: column,
        datePlant: datePlant,
      ),
    );
  }

  Future<void> updateTree(
    Tree currentTree,
    String? name,
    int? orchardId,
    int? fruitId,
    String? row,
    String? column,
    DateTime? datePlant,
  ) async {
    final updatedTrees = currentTree.copyWith(
      orchardId: orchardId ?? currentTree.orchardId,
      fruitId: fruitId ?? currentTree.fruitId,
      name: name ?? currentTree.name,
      row: row ?? currentTree.row,
      column: column ?? currentTree.column,
      datePlant: datePlant ?? currentTree.datePlant,
    );
    await _db.treesDao.updateTrees(updatedTrees);
  }
}
