import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:verger/core/image_storage.dart';
import 'package:verger/core/password_hasher.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/session_store.dart';
import 'package:verger/data/repositories/tree_repository.dart';
import 'package:verger/data/seed/mock_seed.dart';
import 'package:verger/state/auth/auth_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/widgets/app.dart';
import 'package:verger/ui/widgets/cards/fruit_card.dart';
import 'package:verger/ui/widgets/cards/note_card.dart';
import 'package:verger/ui/widgets/cards/orchard_card.dart';

/// Drives the real router and views on an in-memory database.
void main() {
  const hasher = PasswordHasher(iterations: 10);
  late AppDatabase db;
  late AuthCubit authCubit;

  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
    // Real fonts so text widths match the device (the default test font is
    // much wider and makes rows overflow artificially).
    for (final (family, file) in [
      ('Roboto mono', 'assets/fonts/Roboto_Mono/static/RobotoMono-Regular.ttf'),
      (
        'Rubik mono one',
        'assets/fonts/Rubik_Mono_One/RubikMonoOne-Regular.ttf',
      ),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(file))).load();
    }
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await MockSeed.runIfEmpty(db, hasher: hasher);
    });
    final authRepository = AuthRepository(
      db,
      MemorySessionStore(),
      hasher: hasher,
    );
    authCubit = AuthCubit(authRepository);
    await tester.runAsync(authCubit.restoreSession);

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: db),
          RepositoryProvider.value(value: authRepository),
          RepositoryProvider(create: (_) => OrchardRepository(db)),
          RepositoryProvider(create: (_) => FruitRepository(db)),
          RepositoryProvider(create: (_) => NoteRepository(db)),
          RepositoryProvider(create: (_) => TreeRepository(db)),
          RepositoryProvider(create: (_) => ImageStorage()),
        ],
        child: BlocProvider.value(
          value: authCubit,
          child: MainApp(router: createRouter(authCubit)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// pumpAndSettle that tolerates endless animations (the note editor's
  /// blinking cursor, loading spinners): gives up after 2 s of frames.
  Future<void> pumpFrames(WidgetTester tester) async {
    try {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 2),
      );
    } on FlutterError catch (e) {
      if (!e.message.contains('pumpAndSettle timed out')) rethrow;
    }
  }

  /// Lets real async work (drift, hashing isolate) run, then settles frames.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await pumpFrames(tester);
    }
  }

  /// Snackbars cover the bottom of the page: wait until they are gone.
  Future<void> dismissSnackBars(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, int index, String text) async {
    await tester.enterText(find.byType(TextFormField).at(index), text);
  }

  tearDown(() async {
    await authCubit.close();
    await db.close();
  });

  testWidgets('no Google button unconfigured, demo login, lists and notes', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(
      find.text("L'inventaire de vos arbres et parcelles\nà portée de main."),
      findsOneWidget,
    );

    await tapText(tester, 'Se connecter');
    // No Google ids at build time: the button is not offered.
    expect(find.text('Se connecter avec Google'), findsNothing);

    await enter(tester, 0, MockSeed.demoUsername);
    await enter(tester, 1, MockSeed.demoPassword);
    await tester.tap(find.text('Se connecter').last);
    await settle(tester);

    expect(authCubit.state, isA<Authenticated>());
    expect(find.byType(OrchardCard), findsNWidgets(3));
    expect(find.text('Verger du Moulin'), findsOneWidget);
    expect(find.text('12 arbres'), findsOneWidget);

    // Orchard creation.
    await tester.tap(find.bySemanticsLabel('Nouveau verger'));
    await tester.pumpAndSettle();
    await enter(tester, 0, 'Verger test');
    await enter(tester, 1, 'Nantes');
    await tapText(tester, 'Créer le verger');
    await settle(tester);
    expect(find.byType(OrchardCard), findsNWidgets(4));
    expect(find.text('Verger test'), findsOneWidget);
    await dismissSnackBars(tester);

    // Fruits tab.
    await tester.tap(find.bySemanticsLabel('Fiches'));
    await settle(tester);
    expect(find.byType(FruitCard), findsWidgets);
    expect(find.text('Abricot Bergeron'), findsOneWidget);

    // Notes tab + creation.
    await tester.tap(find.bySemanticsLabel('Notes'));
    await settle(tester);
    expect(find.byType(NoteCard), findsNWidgets(6));
    // "+" opens a blank note; leaving it empty discards it.
    await tester.tap(find.bySemanticsLabel('Nouvelle note'));
    await settle(tester);
    expect(find.byType(QuillEditor), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Retour aux notes'));
    await settle(tester);
    expect(find.byType(NoteCard), findsNWidgets(6));

    // Write a note: first line = title, then a bullet list.
    await tester.tap(find.bySemanticsLabel('Nouvelle note'));
    await settle(tester);
    final controller = tester
        .widget<QuillEditor>(find.byType(QuillEditor))
        .controller;
    // Type like a user: title, Enter, then the body line.
    void type(String text) {
      final at = controller.selection.baseOffset;
      controller.replaceText(
        at,
        0,
        text,
        TextSelection.collapsed(offset: at + text.length),
      );
    }

    type('Greffe');
    type('\n');
    type('Greffer le poirier en avril.');
    await pumpFrames(tester);
    await tester.ensureVisible(find.bySemanticsLabel('Liste à puces'));
    await pumpFrames(tester);
    await tester.tap(find.bySemanticsLabel('Liste à puces'));
    await pumpFrames(tester);
    expect(
      controller.getSelectionStyle().attributes[Attribute.list.key],
      Attribute.ul,
    );
    // The first line keeps the title style.
    expect(
      controller.document.root.first!.style.attributes[Attribute.header.key],
      Attribute.h1,
    );
    await tester.tap(find.bySemanticsLabel('Retour aux notes'));
    await settle(tester);
    expect(find.byType(NoteCard), findsNWidgets(7));
    expect(find.text('Greffe'), findsOneWidget);

    // Reopening shows the saved rich text.
    await tester.tap(find.text('Greffe'));
    await settle(tester);
    final reopened = tester
        .widget<QuillEditor>(find.byType(QuillEditor))
        .controller;
    expect(
      reopened.document.toPlainText(),
      'Greffe\nGreffer le poirier en avril.\n',
    );
    expect(
      reopened.document.root.last.style.attributes[Attribute.list.key],
      Attribute.ul,
    );
    await tester.tap(find.bySemanticsLabel('Retour aux notes'));
    await settle(tester);

    // Search filters locally.
    await tester.enterText(find.byType(TextField).first, 'greffe');
    await tester.pumpAndSettle();
    // "Greffe" + the seeded "porte-greffes" note.
    expect(find.byType(NoteCard), findsNWidgets(2));

    // Logout goes back to the welcome page.
    await tester.tap(find.bySemanticsLabel('Réglages'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Se déconnecter');
    // Confirmation popup.
    await tapText(tester, 'Se déconnecter');
    await settle(tester);
    expect(find.text('Créer un compte'), findsOneWidget);
  });

  Future<void> loginDemo(WidgetTester tester) async {
    await tapText(tester, 'Se connecter');
    await enter(tester, 0, MockSeed.demoUsername);
    await enter(tester, 1, MockSeed.demoPassword);
    await tester.tap(find.text('Se connecter').last);
    await settle(tester);
    expect(authCubit.state, isA<Authenticated>());
  }

  Finder richText(String text) => find.textContaining(text, findRichText: true);

  testWidgets('orchard page: lines, trees, comments and fruit sheet', (
    tester,
  ) async {
    await pumpApp(tester);
    await loginDemo(tester);

    // Open "Verger du Moulin" (lines A, B, C with 4 trees each).
    final card = find.ancestor(
      of: find.text('Verger du Moulin'),
      matching: find.byType(OrchardCard),
    );
    await tester.tap(find.descendant(of: card, matching: find.text('Ouvrir')));
    await settle(tester);
    expect(richText('Verger du Moulin'), findsWidgets);
    expect(find.text('RANGÉE C'), findsOneWidget);
    expect(find.text('RANGÉE D'), findsNothing);

    // Insert a line before A: A, B, C become B, C, D.
    await tapText(tester, 'Ajouter une rangée');
    await tapText(tester, 'Entre deux rangées');
    await tapText(tester, 'Ajouter');
    await settle(tester);
    expect(find.text('RANGÉE D'), findsOneWidget);
    expect(find.text('RANGÉE A'), findsOneWidget);
    expect(find.text('0 arbre'), findsOneWidget); // the new line A
    await dismissSnackBars(tester);

    // Add a tree at the end of the first line (new "A").
    await tapText(tester, 'Ajouter un arbre');
    await settle(tester);
    await enter(tester, 0, 'Jeune pommier');
    await tapText(tester, "Ajouter l'arbre");
    await settle(tester);
    expect(find.text('1 arbre'), findsOneWidget);
    await dismissSnackBars(tester);

    // Unfold line B (the former A) and open its first tree.
    await tapText(tester, 'RANGÉE B');
    expect(find.text('B-1'), findsOneWidget);
    await tester.tap(find.text('Voir la fiche').first); // tree B-1
    await settle(tester);
    expect(find.text('Taille effectuée, bonne reprise.'), findsOneWidget);
    expect(find.textContaining('B-1'), findsOneWidget);

    // Add a comment through the popup.
    await tester.tap(find.text('Ajouter').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Fleurs ouvertes');
    await tapText(tester, 'Ajouter');
    await settle(tester);
    expect(find.text('Taille effectuée, bonne reprise.'), findsOneWidget);
    expect(find.text('Fleurs ouvertes'), findsOneWidget);

    // Open the fruit sheet: it lists the orchards growing this fruit.
    await tapText(tester, 'Voir la fiche');
    await settle(tester);
    expect(find.text('Période de floraison'), findsOneWidget);
    expect(find.text('Vergers avec ce fruit'), findsOneWidget);
  });

  testWidgets('fruit filters and settings pages', (tester) async {
    await pumpApp(tester);
    await loginDemo(tester);

    await tester.tap(find.bySemanticsLabel('Fiches'));
    await settle(tester);
    expect(find.byType(FruitCard), findsNWidgets(6));

    await tester.tap(find.bySemanticsLabel('Filtrer'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Tous les types');
    // The dropdown list is lazy: narrow it with its search field first.
    await tester.enterText(find.byType(TextField).last, 'pom');
    await tester.pumpAndSettle();
    await tapText(tester, 'Pomme');
    await settle(tester);
    expect(find.byType(FruitCard), findsOneWidget);
    expect(find.text('Pomme Golden'), findsOneWidget);

    await tapText(tester, 'Tous les mois');
    await tapText(tester, 'Mars');
    await settle(tester);
    expect(find.text('Aucun résultat'), findsOneWidget);

    await tapText(tester, 'Effacer les filtres');
    await settle(tester);
    // Close the filter panel so every card fits on screen.
    await tester.tap(find.bySemanticsLabel('Filtrer'));
    await tester.pumpAndSettle();
    expect(find.byType(FruitCard), findsNWidgets(6));

    // Settings: legal pages and password change.
    await tester.tap(find.bySemanticsLabel('Réglages'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Mentions légales'));
    await tester.pumpAndSettle();
    expect(find.textContaining('croustylab.org'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Retour'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Changer le mot de passe'));
    await tester.pumpAndSettle();
    await enter(tester, 0, MockSeed.demoPassword);
    await enter(tester, 1, 'nouveau-mdp');
    await enter(tester, 2, 'nouveau-mdp');
    await tapText(tester, 'Changer le mot de passe');
    await settle(tester);
    expect(find.text('Mot de passe modifié'), findsOneWidget);
  });

  testWidgets('register a new account', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Créer un compte');

    await enter(tester, 0, 'nouveau@mail.com');
    await enter(tester, 1, 'nouveau');
    await enter(tester, 2, 'motdepasse');
    await enter(tester, 3, 'motdepasse');

    // Terms must be accepted.
    await tapText(tester, 'Créer mon compte');
    await settle(tester);
    expect(authCubit.state, isNot(isA<Authenticated>()));
    expect(find.textContaining("conditions d'utilisation"), findsWidgets);
    await dismissSnackBars(tester);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tapText(tester, 'Créer mon compte');
    await settle(tester);

    final state = authCubit.state;
    expect(state, isA<Authenticated>());
    expect((state as Authenticated).user.username, 'nouveau');
    expect(
      find.text(
        'Aucun verger pour le moment.\nAppuyez sur + pour en créer un.',
      ),
      findsOneWidget,
    );
  });
}
