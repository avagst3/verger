import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:verger/core/app_config.dart';
import 'package:verger/core/google_auth.dart';
import 'package:verger/core/image_storage.dart';
import 'package:verger/data/api/token_store.dart';
import 'package:verger/data/api/verger_api.dart';
import 'package:verger/data/db/app_database.dart';
import 'package:verger/data/migration/legacy_migration_service.dart';
import 'package:verger/data/repositories/auth_repository.dart';
import 'package:verger/data/repositories/fruit_repository.dart';
import 'package:verger/data/repositories/note_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/session_store.dart';
import 'package:verger/data/repositories/tree_repository.dart';
import 'package:verger/data/seed/mock_seed.dart';
import 'package:verger/data/sync/sync_service.dart';
import 'package:verger/data/sync/sync_store.dart';
import 'package:verger/data/update/app_update_service.dart';
import 'package:verger/state/auth/auth_cubit.dart';
import 'package:verger/state/sync/sync_cubit.dart';
import 'package:verger/ui/routes.dart';
import 'package:verger/ui/widgets/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initializeDateFormatting('fr_FR');

  final config = await AppConfig.load();

  // Single DB instance shared by every repository.
  final db = AppDatabase();
  if (kDebugMode) await MockSeed.runIfEmpty(db);

  // Verger API (URL in assets/config/app_config.yaml).
  final syncStore = PrefsSyncStore();
  final api = config.syncEnabled
      ? VergerApi(
          baseUrl: config.apiBaseUrl,
          timeout: config.requestTimeout,
          tokens: SecureTokenStore(),
        )
      : null;

  final authRepository = AuthRepository(
    db,
    PrefsSessionStore(),
    api: api,
    // Ids from config/google.json (--dart-define-from-file); without them
    // the Google button is hidden.
    google: PlatformGoogleAuth(config),
  );
  final authCubit = AuthCubit(authRepository);
  await authCubit.restoreSession();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: config),
        RepositoryProvider.value(value: db),
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider(
          create: (_) => OrchardRepository(db, syncStore: syncStore),
        ),
        RepositoryProvider(
          create: (_) => FruitRepository(db, syncStore: syncStore),
        ),
        RepositoryProvider(create: (_) => NoteRepository(db)),
        RepositoryProvider(create: (_) => TreeRepository(db)),
        RepositoryProvider(create: (_) => ImageStorage()),
        RepositoryProvider(create: (_) => LegacyMigrationService(db)),
        if (config.updatesEnabled && (config.githubRepo?.isNotEmpty ?? false))
          RepositoryProvider(
            create: (_) => AppUpdateService(githubRepo: config.githubRepo!),
          ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          if (api != null)
            BlocProvider(
              lazy: false,
              create: (_) => SyncCubit(
                service: SyncService(db: db, api: api, store: syncStore),
                auth: authRepository,
                authCubit: authCubit,
                db: db,
                config: config,
              ),
            ),
        ],
        child: MainApp(router: createRouter(authCubit)),
      ),
    ),
  );
}
