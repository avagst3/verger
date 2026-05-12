import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:verger/ui/helpers/screen.dart';
import 'package:verger/ui/theme/theme.dart';
import 'package:verger/ui/views/landing/landing.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    Screen().adaptDeviceScreenSize(context);
    return SafeArea(
      child: MaterialApp(
        theme: themeData,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en', 'US'), // English
          Locale('fr', 'FR'), // French
        ],
        // If you want the whole app to default to French:
        locale: const Locale('fr', 'FR'),
        home: Landing(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
