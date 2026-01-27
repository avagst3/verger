import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:verger/blocs/authentication/authentication_bloc.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/authentication_repository.dart';
import 'package:verger/data/repositories/fruits_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/trees_repository.dart';
import 'package:verger/ui/widgets/app.dart';

void main() async {
  final db = AppDatabase();
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final getIt = GetIt.instance;
  getIt.registerSingleton<AuthenticationRepository>(AuthenticationRepository());

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),

        ProxyProvider<AppDatabase, OrchardRepository>(
          update: (context, value, previous) => OrchardRepository(db),
        ),
        ProxyProvider<AppDatabase, TreesRepository>(
          update: (context, value, previous) => TreesRepository(db),
        ),
        ProxyProvider<AppDatabase, FruitsRepository>(
          update: (context, value, previous) => FruitsRepository(db),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthenticationBloc>(
            create: (context) =>
                AuthenticationBloc(getIt.get<AuthenticationRepository>())
                  ..add(AuthenticationCheckEvent()),
          ),
        ],
        child: MainApp(),
      ),
    ),
  );
}
