import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:verger/ui/theme/theme.dart';
import 'package:verger/ui/widgets/button/app_button.dart';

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
        home: Scaffold(
          body: Column(
            spacing: 12,
            children: [
              AppButton(
                label: "Button",
                variant: AppButtonVariant.primary,
                size: AppButtonSize.lg,
              ),
              AppButton(
                label: "Button",
                variant: AppButtonVariant.primary,
                size: AppButtonSize.md,
              ),
              AppButton(
                label: "Button",
                variant: AppButtonVariant.primary,
                size: AppButtonSize.sm,
              ),
              AppButton(
                label: "Button",
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.lg,
              ),
              AppButton(
                label: "Button",
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.md,
              ),
              AppButton(
                label: "Button",
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
              ),
            ],
          ),
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
