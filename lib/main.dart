import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:verger/data/db_service.dart';
import 'package:verger/data/repositories/fruits_repository.dart';
import 'package:verger/data/repositories/orchard_repository.dart';
import 'package:verger/data/repositories/trees_repository.dart';
import 'package:verger/ui/widgets/app.dart';

void main() async {
  final db = AppDatabase();
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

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
      child: MainApp(),
    ),
  );
}
