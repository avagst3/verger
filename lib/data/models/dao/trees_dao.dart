import 'package:drift/drift.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/models/converters/fruited_tree.dart';
import 'package:verger/data/models/entities/fruits.dart';
import 'package:verger/data/models/entities/orchard.dart';
import 'package:verger/data/models/entities/trees.dart';

part 'trees_dao.g.dart';

@DriftAccessor(tables: [Orchard, Trees, Fruits])
class TreesDao extends DatabaseAccessor<AppDatabase> with _$TreesDaoMixin {
  TreesDao(super.db);

  Future<List<Tree>> getTreesInOrchard(int orchardId) {
    return (select(trees)..where((t) => t.orchardId.equals(orchardId))).get();
  }

  Stream<Map<String, List<FruitedTree>>> watchGroupedTrees(int orchardId) {
    final query = select(trees).join([
      innerJoin(fruits, fruits.id.equalsExp(trees.fruitId)),
    ])..where(trees.orchardId.equals(orchardId));

    return query.watch().map((rows) {
      final fruitedTrees = rows.map((row) {
        return FruitedTree(
          tree: row.readTable(trees),
          fruit: row.readTable(fruits),
        );
      }).toList();

      final groupedMap = <String, List<FruitedTree>>{};

      for (var item in fruitedTrees) {
        final key = (item.tree.column.isNotEmpty)
            ? item.tree.column.toUpperCase()
            : "NO COLUMN";

        groupedMap.putIfAbsent(key, () => []).add(item);
      }
      final sortedMap = <String, List<FruitedTree>>{};
      final sortedKeys = groupedMap.keys.toList()..sort();

      for (var key in sortedKeys) {
        final list = groupedMap[key]!;

        list.sort((a, b) {
          return _naturalCompare(a.tree.row, b.tree.row);
        });

        sortedMap[key] = list;
      }

      return sortedMap;
    });
  }

  Stream<FruitedTree> watchFruitedTree(int treeId) {
    final query = select(trees).join([
      innerJoin(fruits, fruits.id.equalsExp(trees.fruitId)),
    ])..where(trees.id.equals(treeId));

    return query.watchSingle().map((row) {
      return FruitedTree(
        tree: row.readTable(trees),
        fruit: row.readTable(fruits),
      );
    });
  }

  // Inside your AppDatabase or Dao
  Stream<List<OrchardData>> getOrchardsWithFruit(int targetFruitId) {
    final query = select(orchard).join([
      innerJoin(trees, trees.orchardId.equalsExp(orchard.id)),
    ])..where(trees.fruitId.equals(targetFruitId));

    return query.watch().map((orchards) {
      final orch = orchards
          .map((or) {
            return or.readTable(orchard);
          })
          .toSet()
          .toList();
      return orch;
    });
  }

  Stream<List<Tree>> watchTrees(int fruitId) {
    final query = select(trees)..where((tree) => tree.fruitId.equals(fruitId));
    return query.watch();
  }

  int _naturalCompare(String a, String b) {
    final aNum = int.tryParse(a);
    final bNum = int.tryParse(b);
    if (aNum != null && bNum != null) {
      return aNum.compareTo(bNum);
    }
    return a.compareTo(b);
  }

  Future<int> createTrees(TreesCompanion entry) => into(trees).insert(entry);

  Future<void> deleteTrees(int id) {
    return (delete(trees)..where((t) => t.id.equals(id))).go();
  }

  Future<bool> updateTrees(Tree tree) {
    return update(trees).replace(tree);
  }
}
