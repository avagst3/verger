import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/exceptions.dart';
import 'package:verger/data/models/inputs.dart';
import 'package:verger/state/auth/auth_cubit.dart';

import '../support/fake_verger_server.dart';
import '../support/test_device.dart';

void main() {
  // Two simulated phones = two databases in one process, on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late FakeVergerServer server;

  setUp(() => server = FakeVergerServer());

  Future<User> registerAlice(TestDevice phone) async {
    final linked = phone.auth.serverLinked.first;
    final user = await phone.auth.register(
      const RegisterInput(
        username: 'alice',
        email: 'alice@gmail.com',
        password: 'motdepasse',
      ),
    );
    await linked;
    return user;
  }

  test(
    'first Google sign-in creates the local account from the server one',
    () async {
      final phone = await TestDevice.create(server.client);
      phone.google.pick('g-1', 'jean@gmail.com');

      final user = await phone.auth.signInWithGoogle();

      expect(server.googleLinks, {'g-1': user.id});
      expect(user.authProvider, AuthProvider.google);
      expect(user.googleId, 'g-1');
      expect(user.email, 'jean@gmail.com');
      expect(user.passwordHash, isNull);
      expect(user.syncStatus, SyncStatus.synced);
      expect(await phone.session.readUserId(), user.id);
      expect(await phone.auth.isLinkedToServer, isTrue);
    },
  );

  test('signing in again on the same phone reuses the account', () async {
    final phone = await TestDevice.create(server.client);
    phone.google.pick('g-1', 'jean@gmail.com');
    final first = await phone.auth.signInWithGoogle();

    await phone.auth.logout();
    expect(phone.google.signOuts, 1, reason: 'picker shown again next time');
    expect(await phone.auth.isLinkedToServer, isFalse);

    final again = await phone.auth.signInWithGoogle();
    expect(again.id, first.id);
    expect(await phone.db.select(phone.db.users).get(), hasLength(1));
  });

  test('a new phone gets the account and its data back with Google', () async {
    final phoneA = await TestDevice.create(server.client);
    phoneA.google.pick('g-1', 'jean@gmail.com');
    final user = await phoneA.auth.signInWithGoogle();
    await phoneA.fruits.createFruit(user.id, const FruitInput(name: 'Golden'));
    await phoneA.sync.sync(user.id);

    final phoneB = await TestDevice.create(server.client);
    phoneB.google.pick('g-1', 'jean@gmail.com');
    final userB = await phoneB.auth.signInWithGoogle();
    await phoneB.sync.sync(userB.id);

    expect(userB.id, user.id);
    final fruits = await phoneB.fruits.watchFruits(userB.id).first;
    expect(fruits.map((f) => f.name), ['Golden']);
  });

  test(
    'closing the Google picker goes back to the login form quietly',
    () async {
      final phone = await TestDevice.create(server.client);
      final cubit = AuthCubit(phone.auth);
      addTearDown(cubit.close);
      phone.google.next = null; // user closes the picker

      final states = <AuthState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.signInWithGoogle();
      await Future<void>.delayed(Duration.zero); // let the stream deliver
      await sub.cancel();

      // AuthFailure is an Unauthenticated too: it must not be one.
      expect(cubit.state, isA<Unauthenticated>());
      expect(cubit.state, isNot(isA<AuthFailure>()));
      expect(states.whereType<AuthFailure>(), isEmpty);
      expect(server.calls, isNot(contains('POST /auth/google')));
    },
  );

  test(
    'the email of a password account must be linked, not duplicated',
    () async {
      final phoneA = await TestDevice.create(server.client);
      await registerAlice(phoneA);

      final phoneB = await TestDevice.create(server.client);
      phoneB.google.pick('g-alice', 'alice@gmail.com');
      await expectLater(
        phoneB.auth.signInWithGoogle(),
        throwsA(isA<GoogleLinkRequiredException>()),
      );
      expect(await phoneB.auth.isLinkedToServer, isFalse);
      expect(await phoneB.session.readUserId(), isNull);
      expect(phoneB.google.signOuts, 1, reason: 'can pick another account');
      expect(server.users, hasLength(1));
    },
  );

  test(
    'a password account links Google, then signs in with it elsewhere',
    () async {
      final phoneA = await TestDevice.create(server.client);
      final alice = await registerAlice(phoneA);

      phoneA.google.pick('g-alice', 'alice@gmail.com');
      final linked = await phoneA.auth.linkGoogle(alice.id);
      expect(linked.googleId, 'g-alice');
      expect(linked.authProvider, AuthProvider.password, reason: 'keeps it');
      expect(server.googleLinks, {'g-alice': alice.id});

      final phoneB = await TestDevice.create(server.client);
      phoneB.google.pick('g-alice', 'alice@gmail.com');
      final userB = await phoneB.auth.signInWithGoogle();
      expect(userB.id, alice.id);
      expect(userB.username, 'alice');
    },
  );

  test('a Google account linked to someone else cannot be linked', () async {
    final phoneA = await TestDevice.create(server.client);
    phoneA.google.pick('g-1', 'jean@gmail.com');
    await phoneA.auth.signInWithGoogle();

    final phoneB = await TestDevice.create(server.client);
    final alice = await registerAlice(phoneB);
    phoneB.google.pick('g-1', 'jean@gmail.com');
    await expectLater(
      phoneB.auth.linkGoogle(alice.id),
      throwsA(
        isA<ServerLinkException>().having(
          (e) => e.message,
          'message',
          contains('déjà lié à un autre compte'),
        ),
      ),
    );
    final local = await phoneB.db.usersDao.findById(alice.id);
    expect(local!.googleId, isNull);
  });

  test(
    'an offline account using the email blocks the Google sign-in',
    () async {
      final phone = await TestDevice.create(server.client);
      // Created on this phone only, never sent to the server.
      await phone.db.usersDao.insertUser(
        UsersCompanion.insert(
          username: 'jean',
          email: 'jean@gmail.com',
          authProvider: AuthProvider.password,
          passwordHash: const Value('h'),
          passwordSalt: const Value('s'),
        ),
      );
      phone.google.pick('g-1', 'jean@gmail.com');

      await expectLater(
        phone.auth.signInWithGoogle(),
        throwsA(isA<GoogleLinkRequiredException>()),
      );
      expect(await phone.auth.isLinkedToServer, isFalse);
      expect(await phone.session.readUserId(), isNull);
    },
  );

  test(
    'Google is unavailable without client ids or without server support',
    () async {
      final phone = await TestDevice.create(server.client);
      phone.google.isAvailable = false;
      expect(phone.auth.canUseGoogle, isFalse);
      await expectLater(
        phone.auth.signInWithGoogle(),
        throwsA(isA<GoogleAuthUnavailableException>()),
      );

      phone.google
        ..isAvailable = true
        ..pick('g-1', 'jean@gmail.com');
      server.googleEnabled = false; // server without GOOGLE_CLIENT_IDS
      await expectLater(
        phone.auth.signInWithGoogle(),
        throwsA(isA<GoogleAuthUnavailableException>()),
      );
    },
  );

  test(
    'an expired Google session reconnects with the same Google account',
    () async {
      final phone = await TestDevice.create(server.client);
      phone.google.pick('g-1', 'jean@gmail.com');
      final user = await phone.auth.signInWithGoogle();
      await phone.tokens.clear(); // refresh token expired

      phone.google.pick('g-2', 'other@gmail.com');
      await expectLater(
        phone.auth.connectWithGoogle(user.id),
        throwsA(isA<ServerLinkException>()),
      );
      expect(await phone.auth.isLinkedToServer, isFalse);

      phone.google.pick('g-1', 'jean@gmail.com');
      final reconnected = await phone.auth.connectWithGoogle(user.id);
      expect(reconnected.id, user.id);
      expect(await phone.auth.isLinkedToServer, isTrue);
    },
  );
}
