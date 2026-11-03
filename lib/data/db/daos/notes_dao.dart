import 'package:drift/drift.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/db/tables/notes.dart';
import 'package:verger/data/db/tables/sync_columns.dart';

part 'notes_dao.g.dart';

@DriftAccessor(tables: [Notes])
class NotesDao extends DatabaseAccessor<AppDatabase> with _$NotesDaoMixin {
  NotesDao(super.attachedDatabase);

  Stream<List<Note>> watchByUser(String userId) =>
      (select(notes)
            ..where((n) => n.userId.equals(userId) & n.deletedAt.isNull())
            // Last edited first, like iPhone Notes.
            ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)]))
          .watch();

  Stream<Note?> watchById(String id) => (select(
    notes,
  )..where((n) => n.id.equals(id) & n.deletedAt.isNull())).watchSingleOrNull();

  Future<Note> insertNote(NotesCompanion note) =>
      into(notes).insertReturning(note);

  Future<void> updateNote(String id, NotesCompanion changes) =>
      transaction(() async {
        final current = await (select(
          notes,
        )..where((n) => n.id.equals(id))).getSingle();
        await (update(notes)..where((n) => n.id.equals(id))).write(
          changes.copyWith(
            updatedAt: Value(DateTime.now()),
            syncStatus: Value(nextStatusOnUpdate(current.syncStatus)),
          ),
        );
      });

  Future<void> softDelete(String id) {
    final now = DateTime.now();
    return (update(notes)..where((n) => n.id.equals(id))).write(
      NotesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value(SyncStatus.pendingDelete),
      ),
    );
  }
}
