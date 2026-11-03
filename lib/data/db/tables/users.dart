import 'package:drift/drift.dart';
import 'package:verger/data/db/tables/sync_columns.dart';

enum AuthProvider { password, google }

@DataClassName('User')
class Users extends Table with SyncColumns {
  TextColumn get username => text().withLength(min: 3, max: 32).unique()();
  TextColumn get email => text().unique()();
  IntColumn get authProvider => intEnum<AuthProvider>()();

  /// Only set for [AuthProvider.password] accounts.
  TextColumn get passwordHash => text().nullable()();
  TextColumn get passwordSalt => text().nullable()();

  /// Only set for [AuthProvider.google] accounts.
  TextColumn get googleId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
