import 'package:drift/drift.dart';
import 'package:verger/core/note_text.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/models/inputs.dart';

/// An empty document whose first line is styled as a title.
const kEmptyNoteBody = r'[{"insert":"\n","attributes":{"header":1}}]';

class NoteRepository {
  final AppDatabase _db;

  NoteRepository(this._db);

  Stream<List<Note>> watchNotes(String userId) =>
      _db.notesDao.watchByUser(userId);

  Stream<Note?> watchNote(String id) => _db.notesDao.watchById(id);

  Future<Note> createNote(String userId, NoteInput input) {
    input.validate();
    return _db.notesDao.insertNote(
      NotesCompanion.insert(
        userId: userId,
        date: input.date,
        title: input.title.trim(),
        content: input.content.trim(),
        body: Value(input.body),
      ),
    );
  }

  /// A blank note opened right away in the editor (iPhone Notes style).
  Future<Note> createEmptyNote(String userId) => _db.notesDao.insertNote(
    NotesCompanion.insert(
      userId: userId,
      date: DateTime.now(),
      title: kUntitledNote,
      content: '',
      body: Value(kEmptyNoteBody),
    ),
  );

  /// Saves the editor state: [body] is the Delta JSON, [plainText] its text.
  Future<void> saveNote(
    String id, {
    required String body,
    required String plainText,
  }) {
    final text = splitNoteText(plainText);
    return _db.notesDao.updateNote(
      id,
      NotesCompanion(
        title: Value(text.title),
        content: Value(text.content),
        body: Value(body),
      ),
    );
  }

  Future<void> deleteNote(String id) => _db.notesDao.softDelete(id);
}
