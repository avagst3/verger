import 'package:drift/drift.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/db/tables/sync_columns.dart';
import 'package:verger/data/db/tables/users.dart';

part 'users_dao.g.dart';

@DriftAccessor(tables: [Users])
class UsersDao extends DatabaseAccessor<AppDatabase> with _$UsersDaoMixin {
  UsersDao(super.attachedDatabase);

  SimpleSelectStatement<$UsersTable, User> _alive() =>
      select(users)..where((u) => u.deletedAt.isNull());

  Future<User?> findById(String id) =>
      (_alive()..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<User?> findByEmail(String email) =>
      (_alive()..where((u) => u.email.lower().equals(email.toLowerCase())))
          .getSingleOrNull();

  Future<User?> findByUsername(String username) =>
      (_alive()
            ..where((u) => u.username.lower().equals(username.toLowerCase())))
          .getSingleOrNull();

  /// Looks a user up by email or username (case insensitive).
  Future<User?> findByIdentifier(String identifier) async =>
      await findByEmail(identifier) ?? await findByUsername(identifier);

  Future<bool> hasAnyUser() async {
    final count = users.id.count();
    final row = await (selectOnly(users)..addColumns([count])).getSingle();
    return (row.read(count) ?? 0) > 0;
  }

  Future<User> insertUser(UsersCompanion user) =>
      into(users).insertReturning(user);

  /// Moves a local user (and everything it owns) to the id the server
  /// knows it by, e.g. an account created offline on two devices.
  Future<User> rekeyUser(String oldId, String newId) => transaction(() async {
    final old = await (select(
      users,
    )..where((u) => u.id.equals(oldId))).getSingle();
    // Free the unique username / email for the copy.
    await customUpdate(
      "UPDATE users SET username = '~' || id, email = '~' || id WHERE id = ?",
      variables: [Variable.withString(oldId)],
      updates: {users},
    );
    final moved = await into(
      users,
    ).insertReturning(old.toCompanion(true).copyWith(id: Value(newId)));
    final db = attachedDatabase;
    for (final table in <TableInfo>[db.fruits, db.orchards, db.notes]) {
      await customUpdate(
        'UPDATE ${table.actualTableName} SET user_id = ? WHERE user_id = ?',
        variables: [Variable.withString(newId), Variable.withString(oldId)],
        updates: {table},
      );
    }
    await (delete(users)..where((u) => u.id.equals(oldId))).go();
    return moved;
  });

  Future<void> setGoogleId(String id, String googleId) => transaction(() async {
    final current = await (select(
      users,
    )..where((u) => u.id.equals(id))).getSingle();
    await (update(users)..where((u) => u.id.equals(id))).write(
      UsersCompanion(
        googleId: Value(googleId),
        updatedAt: Value(DateTime.now()),
        syncStatus: Value(nextStatusOnUpdate(current.syncStatus)),
      ),
    );
  });

  Future<void> updatePassword(String id, String hash, String salt) =>
      transaction(() async {
        final current = await (select(
          users,
        )..where((u) => u.id.equals(id))).getSingle();
        await (update(users)..where((u) => u.id.equals(id))).write(
          UsersCompanion(
            passwordHash: Value(hash),
            passwordSalt: Value(salt),
            updatedAt: Value(DateTime.now()),
            syncStatus: Value(nextStatusOnUpdate(current.syncStatus)),
          ),
        );
      });
}
