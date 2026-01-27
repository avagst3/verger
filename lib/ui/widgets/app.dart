import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:verger/blocs/authentication/authentication_bloc.dart';
import 'package:verger/ui/theme/theme.dart';
import 'package:verger/ui/views/authentication/authentication_page.dart';
import 'package:verger/ui/views/home/home.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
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
        home: BlocConsumer<AuthenticationBloc, AuthenticationState>(
          listener: (context, state) {
            if (state is AuthenticationSuccessState ||
                state is AuthenticationUnauthenticatedState ||
                state is AuthenticationFailureState) {
              FlutterNativeSplash.remove();
            }
          },
          builder: (context, state) {
            if (state is AuthenticationSuccessState) {
              return Home();
            } else if (state is AuthenticationUnauthenticatedState) {
              return const AuthenticationPage();
            }
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          },
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
