import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:verger/state/auth/auth_cubit.dart';
import 'package:verger/ui/views/auth/login_view.dart';
import 'package:verger/ui/views/auth/register_view.dart';
import 'package:verger/ui/views/auth/welcome_view.dart';
import 'package:verger/ui/views/fruits/fruit_detail_view.dart';
import 'package:verger/ui/views/fruits/fruit_form_view.dart';
import 'package:verger/ui/views/fruits/fruits_view.dart';
import 'package:verger/ui/views/home/home_shell.dart';
import 'package:verger/ui/views/notes/note_editor_view.dart';
import 'package:verger/ui/views/notes/notes_view.dart';
import 'package:verger/ui/views/orchards/orchard_detail_view.dart';
import 'package:verger/ui/views/orchards/orchard_form_view.dart';
import 'package:verger/ui/views/orchards/orchard_map_view.dart';
import 'package:verger/ui/views/orchards/orchards_view.dart';
import 'package:verger/ui/views/settings/change_password_view.dart';
import 'package:verger/ui/views/settings/legal_content.dart';
import 'package:verger/ui/views/settings/legal_view.dart';
import 'package:verger/ui/views/settings/settings_view.dart';
import 'package:verger/ui/views/trees/tree_detail_view.dart';
import 'package:verger/ui/views/trees/tree_form_view.dart';

class Routes {
  Routes._();

  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';

  static const orchards = '/orchards';
  static const orchardCreate = '/orchards/new';
  static String orchard(String id) => '/orchards/$id';
  static String orchardEdit(String id) => '/orchards/$id/edit';
  static String orchardMap(String id) => '/orchards/$id/map';
  static String treeCreate(String orchardId, {String? lineId}) =>
      '/orchards/$orchardId/trees/new'
      '${lineId == null ? '' : '?lineId=$lineId'}';

  static String tree(String id) => '/trees/$id';
  static String treeEdit(String id) => '/trees/$id/edit';

  static const fruits = '/fruits';
  static const fruitCreate = '/fruits/new';
  static String fruit(String id) => '/fruits/$id';
  static String fruitEdit(String id) => '/fruits/$id/edit';

  static const notes = '/notes';
  static String note(String id) => '/notes/$id';

  static const settings = '/settings';
  static const changePassword = '/settings/password';

  static const legal = '/legal';
  static const terms = '/terms';

  /// Only for logged-out users (logged-in users are sent home).
  static const _loggedOutOnly = {welcome, login, register};

  /// Readable by everyone (the terms are linked from the register page).
  static const _open = {legal, terms};
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Sub-route on the root navigator: covers the floating navigation bar.
GoRoute _page(
  String path,
  Widget Function(GoRouterState state) builder, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: _rootNavigatorKey,
  builder: (_, state) => builder(state),
  routes: routes,
);

GoRouter createRouter(AuthCubit auth) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.orchards,
    refreshListenable: _StreamListenable(auth.stream),
    redirect: (context, state) {
      final loggedIn = auth.state is Authenticated;
      final location = state.matchedLocation;
      if (Routes._open.contains(location)) return null;
      final loggedOutOnly = Routes._loggedOutOnly.contains(location);
      if (!loggedIn && !loggedOutOnly) return Routes.welcome;
      if (loggedIn && loggedOutOnly) return Routes.orchards;
      return null;
    },
    routes: [
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeView()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginView()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterView()),
      GoRoute(
        path: Routes.legal,
        builder: (_, _) => const LegalView(document: legalNotice),
      ),
      GoRoute(
        path: Routes.terms,
        builder: (_, _) => const LegalView(document: termsOfUse),
      ),
      GoRoute(
        path: '/trees/:treeId',
        builder: (_, state) =>
            TreeDetailView(treeId: state.pathParameters['treeId']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) =>
                TreeFormView(treeId: state.pathParameters['treeId']),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.orchards,
                builder: (_, _) => const OrchardsView(),
                routes: [
                  // 'new' is declared before ':orchardId' so it wins.
                  _page('new', (_) => const OrchardFormView()),
                  _page(
                    ':orchardId',
                    (s) => OrchardDetailView(
                      orchardId: s.pathParameters['orchardId']!,
                    ),
                    routes: [
                      _page(
                        'edit',
                        (s) => OrchardFormView(
                          orchardId: s.pathParameters['orchardId'],
                        ),
                      ),
                      _page(
                        'map',
                        (s) => OrchardMapView(
                          orchardId: s.pathParameters['orchardId']!,
                        ),
                      ),
                      _page(
                        'trees/new',
                        (s) => TreeFormView(
                          orchardId: s.pathParameters['orchardId'],
                          lineId: s.uri.queryParameters['lineId'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.fruits,
                builder: (_, _) => const FruitsView(),
                routes: [
                  _page('new', (_) => const FruitFormView()),
                  _page(
                    ':fruitId',
                    (s) =>
                        FruitDetailView(fruitId: s.pathParameters['fruitId']!),
                    routes: [
                      _page(
                        'edit',
                        (s) =>
                            FruitFormView(fruitId: s.pathParameters['fruitId']),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.notes,
                builder: (_, _) => const NotesView(),
                routes: [
                  _page(
                    ':noteId',
                    (s) => NoteEditorView(noteId: s.pathParameters['noteId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (_, _) => const SettingsView(),
                routes: [_page('password', (_) => const ChangePasswordView())],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Re-runs the router redirect whenever the auth state changes.
class _StreamListenable extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
