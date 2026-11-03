import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verger/core/month_range.dart';
import 'package:verger/core/note_text.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/repositories/note_repository.dart';

void main() {
  group('MonthRange', () {
    test('labels, contains and wrap-around', () {
      expect(const MonthRange(5, 6).label, 'Mai – juin');
      expect(const MonthRange.single(8).label, 'Août');
      expect(const MonthRange(5, 6).contains(5), isTrue);
      expect(const MonthRange(5, 6).contains(7), isFalse);
      const winter = MonthRange(11, 2);
      expect(
        [
          for (var m = 1; m <= 12; m++)
            if (winter.contains(m)) m,
        ],
        [1, 2, 11, 12],
      );
      expect(winter.length, 4);
      expect(MonthRange.tryOf(3, null), isNull);
    });
  });

  group('splitNoteText', () {
    test('first non-empty line is the title', () {
      final text = splitNoteText('\n  Taille  \nLigne A\n\nLigne B\n');
      expect(text.title, 'Taille');
      expect(text.content, 'Ligne A\n\nLigne B');
      expect(text.isEmpty, isFalse);
    });

    test('blank note', () {
      final text = splitNoteText(' \n\n');
      expect(text.isEmpty, isTrue);
      expect(text.title, kUntitledNote);
    });
  });

  test('empty note then autosave updates title, content and body', () async {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    final user = await db.usersDao.insertUser(
      UsersCompanion.insert(
        username: 'bob',
        email: 'bob@mail.com',
        authProvider: AuthProvider.password,
      ),
    );
    final notes = NoteRepository(db);

    final note = await notes.createEmptyNote(user.id);
    expect(note.title, kUntitledNote);
    expect(jsonDecode(note.body!), [
      {
        'insert': '\n',
        'attributes': {'header': 1},
      },
    ]);

    const body =
        r'[{"insert":"Courses"},{"insert":"\n","attributes":{"header":1}}]';
    await notes.saveNote(note.id, body: body, plainText: 'Courses\nEngrais\n');
    final saved = (await notes.watchNote(note.id).first)!;
    expect(saved.title, 'Courses');
    expect(saved.content, 'Engrais');
    expect(saved.body, body);
  });
}
