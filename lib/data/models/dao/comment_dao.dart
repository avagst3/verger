import 'package:drift/drift.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/models/entities/comment.dart';
import 'package:verger/data/models/entities/fruits.dart';
import 'package:verger/data/models/entities/orchard.dart';
import 'package:verger/data/models/entities/trees.dart';

part 'comment_dao.g.dart';

@DriftAccessor(tables: [Orchard, Trees, Fruits, Comment])
class CommentDao extends DatabaseAccessor<AppDatabase> with _$CommentDaoMixin {
  CommentDao(super.db);

  Future<int> createComment(CommentCompanion entry) =>
      into(comment).insert(entry);

  Stream<List<CommentData>> watchComment(int treeId) {
    return (select(comment)..where((u) => u.treeId.equals(treeId))).watch();
  }

  Future<void> deleteComment(int id) {
    return (delete(comment)..where((t) => t.id.equals(id))).go();
  }
}
