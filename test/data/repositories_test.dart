import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verger/core/password_hasher.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/fruit_periods.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/session_store.dart';
import 'package:verger/data/seed/mock_seed.dart';

void main() {
  // Few iterations keep the tests fast; the algorithm is the same.
  const hasher = PasswordHasher(iterations: 10);

  late AppDatabase db;
  late MemorySessionStore session;
  late AuthRepository auth;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    session = MemorySessionStore();
    auth = AuthRepository(db, session, hasher: hasher);
  });

  tearDown(() => db.close());

  const alice = RegisterInput(
    username: 'alice',
    email: 'Alice@Mail.com',
    password: 'motdepasse',
  );

  group('AuthRepository', () {
    test('register then login with email or username', () async {
      final user = await auth.register(alice);
      expect(user.email, 'alice@mail.com');
      expect(user.authProvider, AuthProvider.password);
      expect(user.passwordHash, isNot(contains('motdepasse')));
      expect(user.syncStatus, SyncStatus.pendingCreate);
      expect(await session.readUserId(), user.id);

      await auth.logout();
      expect(await session.readUserId(), isNull);

      expect((await auth.login('ALICE@mail.com', 'motdepasse')).id, user.id);
      expect((await auth.login('alice', 'motdepasse')).id, user.id);
      expect((await auth.restoreSession())?.id, user.id);
    });

    test('wrong password and unknown user are refused', () async {
      await auth.register(alice);
      expect(
        () => auth.login('alice', 'mauvais'),
        throwsA(isA<InvalidCredentialsException>()),
      );
      expect(
        () => auth.login('bob', 'motdepasse'),
        throwsA(isA<InvalidCredentialsException>()),
      );
    });

    test('duplicate email or username is refused', () async {
      await auth.register(alice);
      expect(
        () => auth.register(
          const RegisterInput(
            username: 'other',
            email: 'alice@mail.com',
            password: 'motdepasse',
          ),
        ),
        throwsA(isA<EmailAlreadyUsedException>()),
      );
      expect(
        () => auth.register(
          const RegisterInput(
            username: 'Alice',
            email: 'other@mail.com',
            password: 'motdepasse',
          ),
        ),
        throwsA(isA<UsernameAlreadyUsedException>()),
      );
    });

    test('google sign-in is refused', () {
      expect(
        auth.signInWithGoogle,
        throwsA(isA<GoogleAuthUnavailableException>()),
      );
    });
  });

  group('FruitRepository', () {
    test('createFruit inserts and soft delete hides it', () async {
      final user = await auth.register(alice);
      final fruits = FruitRepository(db);

      final fruit = await fruits.createFruit(
        user.id,
        const FruitInput(
          name: '  Pomme  ',
          description: 'Pommier',
          flowering: MonthRange(4, 5),
          harvest: MonthRange(9, 10),
        ),
      );
      expect(fruit.name, 'Pomme');
      expect(fruit.flowering, const MonthRange(4, 5));
      expect(fruit.harvest?.label, 'Septembre – octobre');
      expect((await fruits.watchFruits(user.id).first).single.id, fruit.id);

      await fruits.updateFruit(fruit.id, const FruitInput(name: 'Golden'));
      final updated = await fruits.getFruit(fruit.id);
      expect(updated.name, 'Golden');
      // Never synced, so it stays a pending creation.
      expect(updated.syncStatus, SyncStatus.pendingCreate);

      await fruits.deleteFruit(fruit.id);
      expect(await fruits.watchFruits(user.id).first, isEmpty);
      final row = await (db.select(
        db.fruits,
      )..where((f) => f.id.equals(fruit.id))).getSingle();
      expect(row.deletedAt, isNotNull);
      expect(row.syncStatus, SyncStatus.pendingDelete);
    });

    test('createFruit validates its input', () async {
      final user = await auth.register(alice);
      final fruits = FruitRepository(db);
      expect(
        () => fruits.createFruit(user.id, const FruitInput(name: ' ')),
        throwsA(isA<ValidationException>()),
      );
      // A period may span the new year (e.g. kiwis: November -> January).
      final kiwi = await fruits.createFruit(
        user.id,
        const FruitInput(name: 'Kiwi', harvest: MonthRange(11, 1)),
      );
      expect(kiwi.harvest?.contains(12), isTrue);
    });
  });

  test('orchards and notes are listed per user', () async {
    final user = await auth.register(alice);
    final orchards = OrchardRepository(db);
    final notes = NoteRepository(db);

    final orchard = await orchards.createOrchard(
      user.id,
      const OrchardInput(name: 'Verger', place: 'Lyon'),
    );
    final line = await db.orchardsDao.insertLine(
      LinesCompanion.insert(orchardId: orchard.id, code: 'A'),
    );
    await db.orchardsDao.insertTree(
      TreesCompanion.insert(lineId: line.id, name: 'A1', position: 1),
    );
    final summaries = await orchards.watchOrchards(user.id).first;
    expect(summaries.single.treeCount, 1);
    expect(await orchards.watchOrchards('someone-else').first, isEmpty);

    await notes.createNote(
      user.id,
      NoteInput(title: 'Taille', content: 'Avant mars', date: DateTime(2026)),
    );
    expect((await notes.watchNotes(user.id).first).single.title, 'Taille');
  });

  test('mock seed creates a demo account that can log in', () async {
    await MockSeed.runIfEmpty(db, hasher: hasher);
    final user = await auth.login(MockSeed.demoUsername, MockSeed.demoPassword);
    expect(
      await OrchardRepository(db).watchOrchards(user.id).first,
      hasLength(3),
    );
    expect(await FruitRepository(db).watchFruits(user.id).first, hasLength(6));
    expect(await NoteRepository(db).watchNotes(user.id).first, hasLength(6));

    // Second run is a no-op.
    await MockSeed.runIfEmpty(db, hasher: hasher);
    expect(await FruitRepository(db).watchFruits(user.id).first, hasLength(6));
  });

  test('password hasher verifies only the right password', () async {
    final hashed = await hasher.hash('secret123');
    expect(await hasher.verify('secret123', hashed.hash, hashed.salt), isTrue);
    expect(await hasher.verify('secret124', hashed.hash, hashed.salt), isFalse);
  });
}
