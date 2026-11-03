import 'package:drift/drift.dart';
import 'package:verger/data/db/tables/sync_columns.dart';
import 'package:verger/data/db/tables/users.dart';

@DataClassName('Note')
class Notes extends Table with SyncColumns {
  TextColumn get userId => text().references(Users, #id)();
  DateTimeColumn get date => dateTime()();

  /// First line of the note (iPhone Notes style).
  TextColumn get title => text().withLength(min: 1, max: 120)();

  /// Plain text of the rest of the note, for search and card previews.
  TextColumn get content => text()();

  /// Rich text document (Quill Delta JSON). `null` for notes created before
  /// schema v3: they are rebuilt from [title] and [content].
  TextColumn get body => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
