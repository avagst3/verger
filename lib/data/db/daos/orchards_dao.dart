import 'package:drift/drift.dart';
import 'package:verger/core/line_codes.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/db/tables/fruits.dart';
import 'package:verger/data/db/tables/orchards.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/db/tables/sync_columns.dart';

part 'orchards_dao.g.dart';

/// An orchard with the number of (alive) trees it contains.
class OrchardSummary {
  final Orchard orchard;
  final int treeCount;

  const OrchardSummary(this.orchard, this.treeCount);
}

/// A line with its (alive) trees sorted by position.
class LineWithTrees {
  final Line line;
  final List<Tree> trees;

  const LineWithTrees(this.line, this.trees);
}

/// Everything the tree page shows about one tree.
class TreeDetail {
  final Tree tree;
  final Line line;
  final Orchard orchard;
  final Fruit? fruit;

  const TreeDetail({
    required this.tree,
    required this.line,
    required this.orchard,
    this.fruit,
  });

  /// e.g. "B-3": line code + position.
  String get label => '${line.code}-${tree.position}';
}

@DriftAccessor(tables: [Orchards, Lines, Trees, Comments, Fruits])
class OrchardsDao extends DatabaseAccessor<AppDatabase>
    with _$OrchardsDaoMixin {
  OrchardsDao(super.attachedDatabase);

  // --- Orchards ---

  Stream<List<OrchardSummary>> watchSummariesByUser(String userId) {
    final treeCount = trees.id.count();
    final query =
        select(orchards).join([
            leftOuterJoin(
              lines,
              lines.orchardId.equalsExp(orchards.id) & lines.deletedAt.isNull(),
            ),
            leftOuterJoin(
              trees,
              trees.lineId.equalsExp(lines.id) & trees.deletedAt.isNull(),
            ),
          ])
          ..where(orchards.userId.equals(userId) & orchards.deletedAt.isNull())
          ..groupBy([orchards.id])
          ..orderBy([OrderingTerm.desc(orchards.createdAt)])
          ..addColumns([treeCount]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          OrchardSummary(row.readTable(orchards), row.read(treeCount) ?? 0),
      ],
    );
  }

  Future<Orchard?> findOrchard(String id) => (select(
    orchards,
  )..where((o) => o.id.equals(id) & o.deletedAt.isNull())).getSingleOrNull();

  Future<Orchard> insertOrchard(OrchardsCompanion orchard) =>
      into(orchards).insertReturning(orchard);

  Future<void> updateOrchard(String id, OrchardsCompanion changes) =>
      transaction(() async {
        final current = await (select(
          orchards,
        )..where((o) => o.id.equals(id))).getSingle();
        await (update(orchards)..where((o) => o.id.equals(id))).write(
          changes.copyWith(
            updatedAt: Value(DateTime.now()),
            syncStatus: Value(nextStatusOnUpdate(current.syncStatus)),
          ),
        );
      });

  /// Soft deletes the orchard only: its lines/trees are reached through it,
  /// so they disappear from every query without being rewritten.
  Future<void> softDeleteOrchard(String id) {
    final now = DateTime.now();
    return (update(orchards)..where((o) => o.id.equals(id))).write(
      OrchardsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pendingDelete),
      ),
    );
  }

  Stream<Orchard?> watchOrchard(String id) => (select(
    orchards,
  )..where((o) => o.id.equals(id) & o.deletedAt.isNull())).watchSingleOrNull();

  // --- Lines ---

  /// Alive lines of an orchard in code order (A, B… Z, AA…).
  Future<List<Line>> getLines(String orchardId) async {
    final rows =
        await (select(lines)..where(
              (l) => l.orchardId.equals(orchardId) & l.deletedAt.isNull(),
            ))
            .get();
    return rows..sort((a, b) => compareLineCodes(a.code, b.code));
  }

  Stream<List<LineWithTrees>> watchLinesWithTrees(String orchardId) {
    final query = select(lines).join([
      leftOuterJoin(
        trees,
        trees.lineId.equalsExp(lines.id) & trees.deletedAt.isNull(),
      ),
    ])..where(lines.orchardId.equals(orchardId) & lines.deletedAt.isNull());

    return query.watch().map((rows) {
      final byLine = <String, (Line, List<Tree>)>{};
      for (final row in rows) {
        final line = row.readTable(lines);
        final entry = byLine.putIfAbsent(line.id, () => (line, <Tree>[]));
        final tree = row.readTableOrNull(trees);
        if (tree != null) entry.$2.add(tree);
      }
      return [
        for (final (line, lineTrees) in byLine.values)
          LineWithTrees(
            line,
            lineTrees..sort((a, b) => a.position.compareTo(b.position)),
          ),
      ]..sort((a, b) => compareLineCodes(a.line.code, b.line.code));
    });
  }

  Future<Line> insertLine(LinesCompanion line) =>
      into(lines).insertReturning(line);

  /// Adds a line at the end (next letter) or before an existing line. In the
  /// latter case that line and every following one take the next code; their
  /// trees stay attached since they reference the line id.
  Future<Line> insertLineAt(String orchardId, InsertPosition at) =>
      transaction(() async {
        final existing = await getLines(orchardId);
        switch (at) {
          case InsertAtEnd():
            final code = existing.isEmpty
                ? lineCodeFromIndex(0)
                : nextLineCode(existing.last.code);
            return insertLine(
              LinesCompanion.insert(orchardId: orchardId, code: code),
            );
          case InsertBefore(:final id):
            final index = existing.indexWhere((l) => l.id == id);
            if (index < 0) throw StateError('Line $id not in orchard');
            final code = existing[index].code;
            // From the last line backwards so (orchard, code) stays unique.
            final now = DateTime.now();
            for (final line in existing.sublist(index).reversed) {
              await (update(lines)..where((l) => l.id.equals(line.id))).write(
                LinesCompanion(
                  code: Value(nextLineCode(line.code)),
                  updatedAt: Value(now),
                  syncStatus: Value(nextStatusOnUpdate(line.syncStatus)),
                ),
              );
            }
            return insertLine(
              LinesCompanion.insert(orchardId: orchardId, code: code),
            );
        }
      });

  // --- Trees ---

  Future<List<Tree>> getTrees(String lineId) =>
      (select(trees)
            ..where((t) => t.lineId.equals(lineId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();

  Future<Tree> insertTree(TreesCompanion tree) =>
      into(trees).insertReturning(tree);

  /// Adds a tree at the end of the line (last number + 1) or before an
  /// existing tree, whose number and the following ones are shifted by one.
  Future<Tree> insertTreeAt(
    String lineId,
    InsertPosition at,
    TreesCompanion tree,
  ) => transaction(() async {
    final existing = await getTrees(lineId);
    final int position;
    switch (at) {
      case InsertAtEnd():
        position = existing.isEmpty ? 1 : existing.last.position + 1;
      case InsertBefore(:final id):
        final target = existing.where((t) => t.id == id).firstOrNull;
        if (target == null) throw StateError('Tree $id not in line');
        position = target.position;
        await _shiftTrees(existing.where((t) => t.position >= position), by: 1);
    }
    return insertTree(
      tree.copyWith(lineId: Value(lineId), position: Value(position)),
    );
  });

  Future<void> _shiftTrees(Iterable<Tree> toShift, {required int by}) async {
    final now = DateTime.now();
    for (final t in toShift) {
      await (update(trees)..where((x) => x.id.equals(t.id))).write(
        TreesCompanion(
          position: Value(t.position + by),
          updatedAt: Value(now),
          syncStatus: Value(nextStatusOnUpdate(t.syncStatus)),
        ),
      );
    }
  }

  Future<Tree?> findTree(String id) => (select(
    trees,
  )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();

  Stream<TreeDetail?> watchTreeDetail(String treeId) {
    final query =
        select(trees).join([
          innerJoin(lines, lines.id.equalsExp(trees.lineId)),
          innerJoin(orchards, orchards.id.equalsExp(lines.orchardId)),
          leftOuterJoin(
            fruits,
            fruits.id.equalsExp(trees.fruitId) & fruits.deletedAt.isNull(),
          ),
        ])..where(
          trees.id.equals(treeId) &
              trees.deletedAt.isNull() &
              lines.deletedAt.isNull() &
              orchards.deletedAt.isNull(),
        );
    return query.watchSingleOrNull().map(
      (row) => row == null
          ? null
          : TreeDetail(
              tree: row.readTable(trees),
              line: row.readTable(lines),
              orchard: row.readTable(orchards),
              fruit: row.readTableOrNull(fruits),
            ),
    );
  }

  Future<void> updateTree(String id, TreesCompanion changes) =>
      transaction(() async {
        final current = await (select(
          trees,
        )..where((t) => t.id.equals(id))).getSingle();
        await (update(trees)..where((t) => t.id.equals(id))).write(
          changes.copyWith(
            updatedAt: Value(DateTime.now()),
            syncStatus: Value(nextStatusOnUpdate(current.syncStatus)),
          ),
        );
      });

  /// Soft deletes a tree and renumbers the following trees of its line.
  Future<void> softDeleteTree(String id) => transaction(() async {
    final tree = await findTree(id);
    if (tree == null) return;
    final now = DateTime.now();
    await (update(trees)..where((t) => t.id.equals(id))).write(
      TreesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pendingDelete),
      ),
    );
    final following = (await getTrees(
      tree.lineId,
    )).where((t) => t.position > tree.position);
    await _shiftTrees(following, by: -1);
  });

  // --- Comments ---

  Stream<List<Comment>> watchComments(String treeId) =>
      (select(comments)
            ..where((c) => c.treeId.equals(treeId) & c.deletedAt.isNull())
            ..orderBy([(c) => OrderingTerm.desc(c.date)]))
          .watch();

  Future<Comment> insertComment(CommentsCompanion comment) =>
      into(comments).insertReturning(comment);
}
